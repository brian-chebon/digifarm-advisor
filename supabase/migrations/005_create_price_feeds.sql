-- Create price_feeds table for crop market prices
CREATE TABLE IF NOT EXISTS public.price_feeds (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    crop_type TEXT NOT NULL,
    price NUMERIC NOT NULL CHECK (price > 0),
    source TEXT DEFAULT '',
    county TEXT DEFAULT '',
    recorded_at TIMESTAMPTZ DEFAULT now()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_price_feeds_crop_type ON public.price_feeds (crop_type);
CREATE INDEX IF NOT EXISTS idx_price_feeds_county ON public.price_feeds (county);
CREATE INDEX IF NOT EXISTS idx_price_feeds_recorded_at ON public.price_feeds (recorded_at DESC);
