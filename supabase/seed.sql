-- Seed data for development and testing
-- Run with: supabase db seed

-- Sample users
INSERT INTO public.users (id, firebase_uid, name, phone, village, county, crops, kyc_status) VALUES
    ('a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'firebase_uid_1', 'John Kamau', '+254712345001', 'Subukia', 'Nakuru', ARRAY['Maize', 'Beans', 'Potatoes'], 'verified'),
    ('b2c3d4e5-f6a7-8901-bcde-f12345678901', 'firebase_uid_2', 'Mary Wanjiku', '+254712345002', 'Njoro', 'Nakuru', ARRAY['Wheat', 'Maize'], 'verified'),
    ('c3d4e5f6-a7b8-9012-cdef-123456789012', 'firebase_uid_3', 'Peter Ochieng', '+254712345003', 'Ahero', 'Kisumu', ARRAY['Rice', 'Tomatoes'], 'none'),
    ('d4e5f6a7-b8c9-0123-defa-234567890123', 'firebase_uid_4', 'Grace Njeri', '+254712345004', 'Limuru', 'Kiambu', ARRAY['Cabbage', 'Sukuma Wiki', 'Tomatoes'], 'pending'),
    ('e5f6a7b8-c9d0-1234-efab-345678901234', 'firebase_uid_5', 'James Kipchoge', '+254712345005', 'Eldoret', 'Uasin Gishu', ARRAY['Wheat', 'Maize'], 'verified')
ON CONFLICT DO NOTHING;

-- Sample listings
INSERT INTO public.listings (user_id, category, crop_type, qty, price, unit, status, latitude, longitude) VALUES
    ('a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'produce', 'Maize', 500, 5200, 'kg', 'active', -0.2833, 36.0667),
    ('a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'produce', 'Beans', 200, 9500, 'kg', 'active', -0.2833, 36.0667),
    ('b2c3d4e5-f6a7-8901-bcde-f12345678901', 'produce', 'Wheat', 1000, 4800, 'kg', 'active', -0.3500, 35.9500),
    ('c3d4e5f6-a7b8-9012-cdef-123456789012', 'produce', 'Rice', 300, 11000, 'kg', 'active', -0.1000, 34.7500),
    ('c3d4e5f6-a7b8-9012-cdef-123456789012', 'produce', 'Tomatoes', 50, 6000, 'crates', 'active', -0.1000, 34.7500),
    ('d4e5f6a7-b8c9-0123-defa-234567890123', 'produce', 'Cabbage', 100, 2500, 'pieces', 'active', -1.1000, 36.6500),
    ('d4e5f6a7-b8c9-0123-defa-234567890123', 'input', 'Fertilizer DAP', 20, 3500, 'bags (50kg)', 'active', -1.1000, 36.6500),
    ('e5f6a7b8-c9d0-1234-efab-345678901234', 'produce', 'Maize', 2000, 4900, 'kg', 'active', 0.5143, 35.2698),
    ('e5f6a7b8-c9d0-1234-efab-345678901234', 'input', 'Maize Seeds (H614)', 50, 450, 'kg', 'active', 0.5143, 35.2698)
ON CONFLICT DO NOTHING;

-- Sample price feeds (latest market prices)
INSERT INTO public.price_feeds (crop_type, price, source, county, recorded_at) VALUES
    ('Maize', 5200, 'Market Survey', 'Nakuru', NOW()),
    ('Beans', 9500, 'Market Survey', 'Nakuru', NOW()),
    ('Potatoes', 3800, 'Market Survey', 'Nakuru', NOW()),
    ('Wheat', 4800, 'Market Survey', 'Uasin Gishu', NOW()),
    ('Rice', 11000, 'Market Survey', 'Kisumu', NOW()),
    ('Tomatoes', 6000, 'Market Survey', 'Kiambu', NOW()),
    ('Onions', 4500, 'Market Survey', 'Kajiado', NOW()),
    ('Cabbage', 2500, 'Market Survey', 'Kiambu', NOW()),
    ('Tea', 35000, 'KTDA', 'Kericho', NOW()),
    ('Coffee', 48000, 'NCE', 'Nyeri', NOW()),
    ('Milk', 55, 'KDB', 'Nyandarua', NOW()),
    ('Sukuma Wiki', 1500, 'Market Survey', 'Nairobi', NOW()),
    ('Avocado', 8000, 'Market Survey', 'Murang''a', NOW()),
    ('Banana', 2000, 'Market Survey', 'Meru', NOW()),
    ('Mango', 5000, 'Market Survey', 'Machakos', NOW())
ON CONFLICT DO NOTHING;

-- Sample weather data
INSERT INTO public.weather_data (county, temp_c, condition, forecast_json, recorded_at) VALUES
    ('Nakuru', 22.5, 'partly cloudy', '{"main": {"temp": 22.5, "humidity": 65}}', NOW()),
    ('Kiambu', 20.0, 'overcast clouds', '{"main": {"temp": 20.0, "humidity": 78}}', NOW()),
    ('Uasin Gishu', 18.5, 'light rain', '{"main": {"temp": 18.5, "humidity": 82}}', NOW()),
    ('Kisumu', 28.0, 'clear sky', '{"main": {"temp": 28.0, "humidity": 55}}', NOW()),
    ('Nyeri', 19.0, 'scattered clouds', '{"main": {"temp": 19.0, "humidity": 70}}', NOW())
ON CONFLICT DO NOTHING;
