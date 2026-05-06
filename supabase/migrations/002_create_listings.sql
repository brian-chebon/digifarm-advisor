-- Enable PostGIS for geolocation support
CREATE EXTENSION IF NOT EXISTS postgis;

-- Create listings table
CREATE TABLE IF NOT EXISTS public.listings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    category TEXT NOT NULL CHECK (category IN ('produce', 'input')),
    crop_type TEXT NOT NULL,
    qty NUMERIC NOT NULL CHECK (qty > 0),
    price NUMERIC NOT NULL CHECK (price > 0),
    unit TEXT DEFAULT 'kg',
    photo_url TEXT,
    status TEXT DEFAULT 'active' CHECK (status IN ('active', 'sold', 'expired')),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    location GEOGRAPHY(Point, 4326),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_listings_user_id ON public.listings (user_id);
CREATE INDEX IF NOT EXISTS idx_listings_status ON public.listings (status);
CREATE INDEX IF NOT EXISTS idx_listings_category ON public.listings (category);
CREATE INDEX IF NOT EXISTS idx_listings_crop_type ON public.listings (crop_type);
CREATE INDEX IF NOT EXISTS idx_listings_created_at ON public.listings (created_at DESC);

-- Spatial index for location-based queries
CREATE INDEX IF NOT EXISTS idx_listings_location ON public.listings USING GIST (location);

-- Trigger to auto-populate location from lat/lng
CREATE OR REPLACE FUNCTION set_listing_location()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.latitude IS NOT NULL AND NEW.longitude IS NOT NULL THEN
        NEW.location := ST_SetSRID(ST_MakePoint(NEW.longitude, NEW.latitude), 4326)::geography;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_set_listing_location
    BEFORE INSERT OR UPDATE ON public.listings
    FOR EACH ROW
    EXECUTE FUNCTION set_listing_location();
