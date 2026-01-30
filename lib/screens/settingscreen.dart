import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zwiftdataviewer/providers/config_provider.dart';
import 'package:zwiftdataviewer/services/refresh_operations_service.dart';
import 'package:zwiftdataviewer/utils/theme.dart';
import 'package:zwiftdataviewer/widgets/common/settings_card.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isMetric = true;
  int _ftp = 0;
  late TextEditingController _ftpController;

  @override
  void initState() {
    super.initState();
    _ftpController = TextEditingController();
    _loadSettings();
  }

  @override
  void dispose() {
    _ftpController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    // Load settings from config provider
    final config = ref.read(configProvider);

    setState(() {
      _isMetric = config.isMetric ?? true;
      _ftp = (config.ftp ?? 0).round();
      _ftpController.text = _ftp.toString();
    });
  }

  Future<void> _saveSettings() async {
    // Save both FTP and isMetric to config provider
    final currentConfig = ref.read(configProvider);
    final updatedConfig = currentConfig.copyWith(
      ftp: _ftp.toDouble(),
      isMetric: _isMetric,
    );
    ref.read(configProvider.notifier).setConfig(updatedConfig);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      alignment: Alignment.center,
      child: Column(
        children: [
          SettingsCard(
            label: 'FTP',
            control: Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(0, 0, 16, 0),
                child: TextField(
                  controller: _ftpController,
                  textAlign: TextAlign.right,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                  ),
                  onSubmitted: (value) {
                    setState(() {
                      _ftp = int.tryParse(value) ?? _ftp;
                    });
                    _saveSettings();
                    FocusScope.of(context).unfocus();
                  },
                  onChanged: (value) {
                    final newFtp = int.tryParse(value);
                    if (newFtp != null && newFtp != _ftp) {
                      setState(() {
                        _ftp = newFtp;
                      });
                      _saveSettings();
                    }
                  },
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly
                  ],
                ),
              ),
            ),
          ),
          SettingsCard(
            label: 'Metric',
            control: Switch(
              value: _isMetric,
              onChanged: (value) {
                setState(() {
                  _isMetric = value;
                });
                _saveSettings();
              },
              activeTrackColor: zdvmLgtBlue,
              activeThumbColor: zdvmMidBlue[100],
            ),
          ),
          // createCard(
          //   'Use Supabase',
          //   Column(
          //     crossAxisAlignment: CrossAxisAlignment.end,
          //     children: [
          //       Switch(
          //         value: _isSupabaseEnabled,
          //         onChanged: (value) async {
          //           final hybridRepo = HybridActivitiesRepository();
          //           await hybridRepo.setSupabaseEnabled(value);
          //
          //           setState(() {
          //             _isSupabaseEnabled = value;
          //           });
          //           _saveSettings();
          //
          //           if (value) {
          //             // If enabling Supabase, check if we need to perform initial migration
          //             final authService = SupabaseAuthService();
          //             final isAuthenticated = await authService.isAuthenticated();
          //             if (isAuthenticated) {
          //               // Show migration dialog
          //               // ignore: use_build_context_synchronously
          //               showDialog(
          //                 context: context,
          //                 builder: (context) => AlertDialog(
          //                   title: const Text('Migrate Data to Supabase?'),
          //                   content: const Text(
          //                     'Would you like to migrate your existing data to Supabase? '
          //                     'This will allow you to access your data from multiple devices.'
          //                   ),
          //                   actions: [
          //                     TextButton(
          //                       onPressed: () {
          //                         Navigator.of(context).pop();
          //                       },
          //                       child: const Text('Skip'),
          //                     ),
          //                     TextButton(
          //                       onPressed: () async {
          //                         Navigator.of(context).pop();
          //                         await _performInitialMigration();
          //                       },
          //                       child: const Text('Migrate'),
          //                     ),
          //                   ],
          //                 ),
          //               );
          //             }
          //           }
          //         },
          //         activeTrackColor: zdvmLgtBlue,
          //         activeColor: zdvmMidBlue[100],
          //       ),
          //       if (_isSyncing)
          //         Padding(
          //           padding: const EdgeInsets.only(right: 16.0),
          //           child: Column(
          //             crossAxisAlignment: CrossAxisAlignment.end,
          //             children: [
          //               const SizedBox(height: 4),
          //               Text(_getSyncStateText(), style: const TextStyle(fontSize: 12)),
          //               const SizedBox(height: 4),
          //               const LinearProgressIndicator(),
          //             ],
          //           ),
          //         ),
          //     ],
          //   ),
          // ),
          // if (_isSupabaseEnabled)
          //   createCard(
          //     'Sync Data',
          //     Row(
          //       mainAxisSize: MainAxisSize.min,
          //       children: [
          //         IconButton(
          //           tooltip: 'Sync to Supabase',
          //           icon: const Icon(Icons.cloud_upload),
          //           color: zdvmMidBlue[100],
          //           onPressed: _isSyncing ? null : () => _syncToSupabase(),
          //         ),
          //         IconButton(
          //           tooltip: 'Sync from Supabase',
          //           icon: const Icon(Icons.cloud_download),
          //           color: zdvmMidBlue[100],
          //           onPressed: _isSyncing ? null : () => _syncFromSupabase(),
          //         ),
          //       ],
          //     ),
          //   ),
          SettingsCard(
            label: 'Refresh Route Data',
            control: IconButton(
              tooltip: 'refresh',
              icon: const Icon(Icons.refresh),
              color: zdvmMidBlue[100],
              onPressed: () =>
                  RefreshOperationsService.refreshRouteData(context),
            ),
          ),
          SettingsCard(
            label: 'Refresh Calendars Data',
            control: IconButton(
              tooltip: 'refresh',
              icon: const Icon(Icons.refresh),
              color: zdvmMidBlue[100],
              onPressed: () =>
                  RefreshOperationsService.refreshCalendarData(context),
            ),
          ),
          // createCard(
          //   'Database Status',
          //   TextButton(
          //     child: const Text('Check Status', style: TextStyle(color: zdvOrange)),
          //     onPressed: () => checkDatabaseStatus(context),
          //   ),
          // ),
          // createCard(
          //   'Reset Database',
          //   TextButton(
          //     child: const Text('Reset', style: TextStyle(color: Colors.red)),
          //     onPressed: () => showResetDatabaseDialog(context),
          //   ),
          // ),
        ],
      ),
    );
  }
}
