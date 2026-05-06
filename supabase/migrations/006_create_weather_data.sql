-- Create weather_data table
CREATE TABLE IF NOT EXISTS public.weather_data (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    county TEXT NOT NULL,
    temp_c NUMERIC,
    condition TEXT,
    forecast_json JSONB,
    recorded_at TIMESTAMPTZ DEFAULT now()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_weather_data_county ON public.weather_data (county);
CREATE INDEX IF NOT EXISTS idx_weather_data_recorded_at ON public.weather_data (recorded_at DESC);
