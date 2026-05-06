-- Enable Row Level Security on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.listings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.price_feeds ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.weather_data ENABLE ROW LEVEL SECURITY;

-- USERS: Users can read all profiles, but only update their own
CREATE POLICY "Users can view all profiles"
    ON public.users FOR SELECT
    USING (true);

CREATE POLICY "Users can update own profile"
    ON public.users FOR UPDATE
    USING (auth.uid()::text = firebase_uid);

CREATE POLICY "Users can insert own profile"
    ON public.users FOR INSERT
    WITH CHECK (true);

-- LISTINGS: Anyone can view active listings; owners can manage their own
CREATE POLICY "Anyone can view active listings"
    ON public.listings FOR SELECT
    USING (status = 'active' OR user_id IN (
        SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text
    ));

CREATE POLICY "Users can create listings"
    ON public.listings FOR INSERT
    WITH CHECK (user_id IN (
        SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text
    ));

CREATE POLICY "Users can update own listings"
    ON public.listings FOR UPDATE
    USING (user_id IN (
        SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text
    ));

CREATE POLICY "Users can delete own listings"
    ON public.listings FOR DELETE
    USING (user_id IN (
        SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text
    ));

-- MESSAGES: Participants can view/send messages
CREATE POLICY "Users can view messages for their listings or sent by them"
    ON public.messages FOR SELECT
    USING (
        sender_id IN (SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text)
        OR listing_id IN (
            SELECT id FROM public.listings WHERE user_id IN (
                SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text
            )
        )
    );

CREATE POLICY "Users can send messages"
    ON public.messages FOR INSERT
    WITH CHECK (sender_id IN (
        SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text
    ));

-- ORDERS: Buyers and sellers can view their orders
CREATE POLICY "Users can view own orders"
    ON public.orders FOR SELECT
    USING (
        buyer_id IN (SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text)
        OR listing_id IN (
            SELECT id FROM public.listings WHERE user_id IN (
                SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text
            )
        )
    );

CREATE POLICY "Users can create orders"
    ON public.orders FOR INSERT
    WITH CHECK (buyer_id IN (
        SELECT id FROM public.users WHERE firebase_uid = auth.uid()::text
    ));

-- PRICE_FEEDS: Public read, server-only write (via service key)
CREATE POLICY "Anyone can read prices"
    ON public.price_feeds FOR SELECT
    USING (true);

-- WEATHER_DATA: Public read, server-only write
CREATE POLICY "Anyone can read weather"
    ON public.weather_data FOR SELECT
    USING (true);

-- Function to get user conversations (used by chat inbox)
CREATE OR REPLACE FUNCTION get_user_conversations(p_user_id UUID)
RETURNS TABLE (
    listing_id UUID,
    crop_type TEXT,
    other_user_id UUID,
    other_user_name TEXT,
    last_message TEXT,
    last_message_at TIMESTAMPTZ
) AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT ON (m.listing_id)
        m.listing_id,
        l.crop_type,
        CASE WHEN m.sender_id = p_user_id THEN l.user_id ELSE m.sender_id END as other_user_id,
        u.name as other_user_name,
        m.body as last_message,
        m.created_at as last_message_at
    FROM public.messages m
    JOIN public.listings l ON l.id = m.listing_id
    JOIN public.users u ON u.id = CASE WHEN m.sender_id = p_user_id THEN l.user_id ELSE m.sender_id END
    WHERE m.sender_id = p_user_id
        OR l.user_id = p_user_id
    ORDER BY m.listing_id, m.created_at DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
