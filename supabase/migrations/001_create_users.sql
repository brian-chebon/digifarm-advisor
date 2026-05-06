-- Create users table
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    firebase_uid TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL DEFAULT '',
    phone TEXT NOT NULL,
    village TEXT DEFAULT '',
    county TEXT DEFAULT '',
    crops TEXT[] DEFAULT '{}',
    kyc_status TEXT DEFAULT 'none' CHECK (kyc_status IN ('none', 'pending', 'verified')),
    photo_url TEXT,
    fcm_token TEXT,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Index for Firebase UID lookups
CREATE INDEX IF NOT EXISTS idx_users_firebase_uid ON public.users (firebase_uid);

-- Index for phone lookups
CREATE INDEX IF NOT EXISTS idx_users_phone ON public.users (phone);
