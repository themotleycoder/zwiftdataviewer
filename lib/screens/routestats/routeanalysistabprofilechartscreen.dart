import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_strava_api/flutter_strava_api.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:zwiftdataviewer/appkeys.dart';
import 'package:zwiftdataviewer/compatibility/streams_compat.dart';
import 'package:zwiftdataviewer/models/combined_streams.dart';
import 'package:zwiftdataviewer/providers/activity_select_provider.dart';
import 'package:zwiftdataviewer/providers/combinedstream_select_provider.dart';
import 'package:zwiftdataviewer/providers/streams_provider.dart';
import 'package:zwiftdataviewer/screens/layouts/routeanalysistablayout.dart';
import 'package:zwiftdataviewer/utils/conversions.dart';
import 'package:zwiftdataviewer/utils/theme.dart';
import 'package:zwiftdataviewer/utils/ui_helpers.dart';
import 'package:zwiftdataviewer/widgets/iconitemwidgets.dart';

// A screen that displays the elevation profile chart for a route.
//
// This screen shows a chart with elevation, heart rate, and power data
// plotted against distance.
class RouteAnalysisProfileChartScreen extends RouteAnalysisTabLayout {
  // Creates a RouteAnalysisProfileChartScreen instance.
  //
  // @param key An optional key for this widget
  const RouteAnalysisProfileChartScreen({super.key});

  @override
  ConsumerWidget buildChart() {
    return const DisplayChart();
  }

  @override
  buildChartDataView() {
    return const ProfileDataView();
  }
}

// A widget that displays a chart with elevation, heart rate, and power data.
//
// This widget fetches stream data for the selected activity and displays
// it in a chart with multiple series.
class DisplayChart extends ConsumerWidget {
  // Creates a DisplayChart instance.
  //
  // @param key An optional key for this widget
  const DisplayChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Map<String, String> units = Conversions.units(ref);
    final activityId = ref.watch(selectedActivityProvider).id;

    // Trigger loading of streams data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(streamsProvider(activityId));
    });

    final AsyncValue<StreamsDetailCollection> streamsData =
        ref.watch(streamsProvider(activityId));

    return Expanded(
      child: SizedBox(
        height: 300, // Ensure the chart has a fixed height
        child: streamsData.when(
          data: (streams) {
            if (streams.streams == null || streams.streams!.isEmpty) {
              return Center(
                child: UIHelpers.buildEmptyStateWidget(
                  'No stream data available for this activity',
                  icon: Icons.show_chart,
                ),
              );
            }

            // Convert streams map to list of CombinedStreams
            final combinedStreamsList = _convertToCombinedStreams(streams);

            return SfCartesianChart(
              tooltipBehavior: null,
              plotAreaBorderWidth: 0,
              // Optimize legend rendering
              legend: const Legend(
                isVisible: true,
                overflowMode: LegendItemOverflowMode.wrap,
                position: LegendPosition.top,
              ),
              primaryXAxis: NumericAxis(
                title: AxisTitle(text: 'Distance (${units['distance']!})'),
                majorGridLines: const MajorGridLines(width: 0),
                minimum: 0,
                // Reduce the number of labels to improve performance
                interval: 5,
              ),
              primaryYAxis: const NumericAxis(
                labelFormat: ' ',
                axisLine: AxisLine(width: 0),
                majorTickLines: MajorTickLines(color: Colors.transparent),
              ),
              // Optimize trackball behavior
              trackballBehavior: TrackballBehavior(
                enable: true,
                tooltipSettings: const InteractiveTooltip(enable: false),
                markerSettings: const TrackballMarkerSettings(
                  markerVisibility: TrackballVisibilityMode.visible,
                  height: 8, // Reduced from 10
                  width: 8, // Reduced from 10
                  borderWidth: 1,
                ),
                // Reduce hide delay to improve performance
                hideDelay: 1000, // Reduced from 3000
                activationMode: ActivationMode.singleTap,
                // Don't always show trackball to reduce rendering overhead
                shouldAlwaysShow: false, // Changed from true
              ),
              series: _createDataSet(ref, combinedStreamsList),
              onTrackballPositionChanging: (TrackballArgs args) {
                final dataPointIndex = args.chartPointInfo.dataPointIndex ?? 0;
                if (combinedStreamsList.isNotEmpty && dataPointIndex >= 0) {
                  // Calculate the actual index in the original data based on the sample rate
                  final int length = combinedStreamsList.length;
                  final int sampleRate =
                      length > 500 ? 3 : (length > 200 ? 2 : 1);

                  // Multiply by sample rate to get the corresponding index in the original data
                  final int originalDataIndex = dataPointIndex * sampleRate;

                  // Ensure we don't go out of bounds
                  if (originalDataIndex < combinedStreamsList.length) {
                    var combinedStreams =
                        combinedStreamsList[originalDataIndex];
                    ref
                        .read(combinedStreamSelectNotifier.notifier)
                        .selectStream(combinedStreams);
                  }
                }
              },
            );
          },
          error: (Object error, StackTrace stackTrace) {
            debugPrint('Error loading streams data: $error');
            return UIHelpers.buildErrorWidget(
              'Failed to load activity stream data',
              () => ref.refresh(streamsProvider(activityId)),
            );
          },
          loading: () {
            return UIHelpers.buildLoadingIndicator(
              key: AppKeys.activitiesLoading,
            );
          },
        ),
      ),
    );
  }

  /// Converts StreamsDetailCollection to a list of CombinedStreams
  List<CombinedStreams> _convertToCombinedStreams(
      StreamsDetailCollection streams) {
    if (streams.streams == null || streams.streams!.isEmpty) {
      return [];
    }

    final List<CombinedStreams> result = [];

    // Get the length from the first available stream
    final int length = streams.streams!.values.first.data.length;

    // Helper to safely get value at index
    double getValue(StreamData? stream, int index) {
      if (stream == null ||
          stream.data.isEmpty ||
          index >= stream.data.length) {
        return 0.0;
      }
      final value = stream.data[index];
      return value is num ? value.toDouble() : 0.0;
    }

    // Iterate through each data point
    for (int i = 0; i < length; i++) {
      result.add(CombinedStreams(
        getValue(streams.distance, i),
        getValue(streams.time, i),
        getValue(streams.altitude, i),
        getValue(streams.heartrate, i),
        getValue(streams.cadence, i),
        getValue(streams.watts, i),
        getValue(streams.gradeSmooth, i),
      ));
    }

    return result;
  }

  List<XyDataSeries<DistanceValue, num>> _createDataSet(
      WidgetRef ref, List<CombinedStreams> streams) {
    // Optimize data processing by sampling data points
    // This reduces the number of points to render while maintaining visual quality
    final int length = streams.length;
    final int sampleRate = length > 500 ? 3 : (length > 200 ? 2 : 1);

    final List<DistanceValue> elevationData = [];
    final List<DistanceValue> heartrateData = [];
    final List<DistanceValue> wattsData = [];

    double distance = 0.0;
    CombinedStreams? col;

    for (int x = 0; x < length; x += sampleRate) {
      col = streams[x];
      distance = Conversions.metersToDistance(ref, col.distance);
      var h = Conversions.metersToHeight(ref, col.altitude);
      elevationData.add(DistanceValue(distance, h.toDouble()));
      heartrateData.add(DistanceValue(distance, col.heartrate.toDouble()));
      wattsData.add(DistanceValue(distance, col.watts.toDouble()));
    }

    return <XyDataSeries<DistanceValue, num>>[
      SplineAreaSeries<DistanceValue, num>(
          // Reduce animation duration to improve performance
          animationDuration: 300, // Reduced from 1500
          dataSource: elevationData,
          color: zdvMidGreen,
          opacity: 0.8, // Reduced from 1
          name: 'Elevation',
          xValueMapper: (DistanceValue elevation, _) => elevation.distance,
          yValueMapper: (DistanceValue elevation, _) => elevation.value,
          dataLabelSettings: const DataLabelSettings(isVisible: false),
          enableTooltip: false,
          markerSettings: const MarkerSettings(isVisible: false)),
      SplineSeries<DistanceValue, num>(
          // Reduce animation duration to improve performance
          animationDuration: 300, // Reduced from 1500
          dataSource: wattsData,
          xValueMapper: (DistanceValue watts, _) => watts.distance,
          yValueMapper: (DistanceValue watts, _) => watts.value / 10,
          width: 1,
          opacity: 0.7, // Reduced from 0.8
          color: zdvMidBlue,
          name: 'Watts',
          dataLabelSettings: const DataLabelSettings(isVisible: false),
          enableTooltip: false,
          markerSettings: const MarkerSettings(isVisible: false)),
      SplineSeries<DistanceValue, num>(
          // Reduce animation duration to improve performance
          animationDuration: 300, // Reduced from 1500
          dataSource: heartrateData,
          width: 1,
          opacity: 0.7, // Reduced from 0.8
          color: zdvRed,
          name: 'Heart Rate',
          xValueMapper: (DistanceValue heartrate, _) => heartrate.distance,
          yValueMapper: (DistanceValue heartrate, _) => heartrate.value * 5,
          dataLabelSettings: const DataLabelSettings(isVisible: false),
          enableTooltip: false,
          markerSettings: const MarkerSettings(isVisible: false)),
    ];
  }
}

// A widget that displays detailed metrics for the selected point on the chart.
//
// This widget shows distance, elevation, heart rate, power, cadence, and grade
// data for the point selected on the chart.
class ProfileDataView extends ConsumerWidget {
  // Creates a ProfileDataView instance.
  //
  // @param key An optional key for this widget
  const ProfileDataView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var selectedSeries = ref.watch(combinedStreamSelectNotifier);

    Map<String, String> units = Conversions.units(ref);
    return Expanded(
        flex: 1,
        child: Container(
            // top: 100,
            margin: const EdgeInsets.fromLTRB(0, 16, 0, 0),
            child: ListView(
                // padding: const EdgeInsets.all(8.0),
                children: <Widget>[
                  iconHeaderDataRow([
                    IconDataObject(
                        'Distance',
                        Conversions.metersToDistance(
                                ref, selectedSeries.distance)
                            .toStringAsFixed(1),
                        Icons.route,
                        units: units['distance']),
                    IconDataObject(
                        'Elevation',
                        Conversions.metersToHeight(ref, selectedSeries.altitude)
                            .toStringAsFixed(0),
                        Icons.filter_hdr,
                        units: units['height'])
                  ]),
                  iconHeaderDataRow([
                    IconDataObject('Heartrate',
                        (selectedSeries.heartrate).toString(), Icons.favorite,
                        units: 'bpm'),
                    IconDataObject('Power', (selectedSeries.watts).toString(),
                        Icons.electric_bolt,
                        units: 'w')
                  ]),
                  iconHeaderDataRow([
                    IconDataObject('Cadence',
                        (selectedSeries.cadence).toString(), Icons.autorenew,
                        units: 'rpm'),
                    IconDataObject(
                        'Grade',
                        (selectedSeries.gradeSmooth).toString(),
                        Icons.network_cell,
                        units: '%')
                  ]),
                ])));
    // });
  }
}

class DistanceValue {
  final double distance;
  final double value;

  DistanceValue(this.distance, this.value);
}
