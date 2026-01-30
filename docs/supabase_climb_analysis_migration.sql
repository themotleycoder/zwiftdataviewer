-- Supabase Migration for Climb Analysis Feature
-- This creates the zw_climb_analysis table with RLS policies

-- Create the climb_analysis table
CREATE TABLE IF NOT EXISTS zw_climb_analysis (
    id BIGSERIAL PRIMARY KEY,
    activity_id BIGINT NOT NULL,
    strava_athlete_id BIGINT NOT NULL,
    total_climbs INTEGER NOT NULL,
    total_elevation_gain REAL NOT NULL,
    analyzed_at TIMESTAMP WITH TIME ZONE NOT NULL,
    json_data JSONB NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    -- Ensure one analysis per activity per athlete
    UNIQUE(activity_id, strava_athlete_id)
);

-- Create indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_zw_climb_analysis_activity_id
    ON zw_climb_analysis(activity_id);

CREATE INDEX IF NOT EXISTS idx_zw_climb_analysis_athlete_id
    ON zw_climb_analysis(strava_athlete_id);

CREATE INDEX IF NOT EXISTS idx_zw_climb_analysis_analyzed_at
    ON zw_climb_analysis(analyzed_at DESC);

-- Create index on JSONB data for querying climb details
CREATE INDEX IF NOT EXISTS idx_zw_climb_analysis_json_data
    ON zw_climb_analysis USING GIN (json_data);

-- Enable Row Level Security
ALTER TABLE zw_climb_analysis ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view their own climb analyses" ON zw_climb_analysis;
DROP POLICY IF EXISTS "Users can insert their own climb analyses" ON zw_climb_analysis;
DROP POLICY IF EXISTS "Users can update their own climb analyses" ON zw_climb_analysis;
DROP POLICY IF EXISTS "Users can delete their own climb analyses" ON zw_climb_analysis;

-- Create RLS policies
-- Policy for SELECT: Users can only view their own climb analyses
CREATE POLICY "Users can view their own climb analyses"
    ON zw_climb_analysis
    FOR SELECT
    USING (strava_athlete_id = auth.uid()::BIGINT);

-- Policy for INSERT: Users can only insert their own climb analyses
CREATE POLICY "Users can insert their own climb analyses"
    ON zw_climb_analysis
    FOR INSERT
    WITH CHECK (strava_athlete_id = auth.uid()::BIGINT);

-- Policy for UPDATE: Users can only update their own climb analyses
CREATE POLICY "Users can update their own climb analyses"
    ON zw_climb_analysis
    FOR UPDATE
    USING (strava_athlete_id = auth.uid()::BIGINT)
    WITH CHECK (strava_athlete_id = auth.uid()::BIGINT);

-- Policy for DELETE: Users can only delete their own climb analyses
CREATE POLICY "Users can delete their own climb analyses"
    ON zw_climb_analysis
    FOR DELETE
    USING (strava_athlete_id = auth.uid()::BIGINT);

-- Create a function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_zw_climb_analysis_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to call the function
DROP TRIGGER IF EXISTS update_zw_climb_analysis_updated_at_trigger ON zw_climb_analysis;

CREATE TRIGGER update_zw_climb_analysis_updated_at_trigger
    BEFORE UPDATE ON zw_climb_analysis
    FOR EACH ROW
    EXECUTE FUNCTION update_zw_climb_analysis_updated_at();

-- Grant necessary permissions
GRANT SELECT, INSERT, UPDATE, DELETE ON zw_climb_analysis TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE zw_climb_analysis_id_seq TO authenticated;

-- Add helpful comments
COMMENT ON TABLE zw_climb_analysis IS 'Stores analyzed climb data from Strava activities with matched segments';
COMMENT ON COLUMN zw_climb_analysis.activity_id IS 'Strava activity ID';
COMMENT ON COLUMN zw_climb_analysis.strava_athlete_id IS 'Strava athlete ID (for RLS)';
COMMENT ON COLUMN zw_climb_analysis.total_climbs IS 'Total number of climbs detected in the activity';
COMMENT ON COLUMN zw_climb_analysis.total_elevation_gain IS 'Total elevation gain from all climbs (meters)';
COMMENT ON COLUMN zw_climb_analysis.analyzed_at IS 'Timestamp when the analysis was performed';
COMMENT ON COLUMN zw_climb_analysis.json_data IS 'Full climb analysis data including detected climbs and matched segments (JSONB)';

-- Example query to retrieve climb analyses for the current user:
-- SELECT * FROM zw_climb_analysis
-- WHERE strava_athlete_id = auth.uid()::BIGINT
-- ORDER BY analyzed_at DESC;

-- Example query to get analyses with specific climb counts:
-- SELECT activity_id, total_climbs, total_elevation_gain
-- FROM zw_climb_analysis
-- WHERE strava_athlete_id = auth.uid()::BIGINT
-- AND total_climbs >= 3
-- ORDER BY total_elevation_gain DESC;

-- Example query using JSONB data:
-- SELECT activity_id,
--        json_data->>'activity_id' as activity,
--        json_data->'climbs' as climbs_detail
-- FROM zw_climb_analysis
-- WHERE strava_athlete_id = auth.uid()::BIGINT;
