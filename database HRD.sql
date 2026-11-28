CREATE TABLE IF NOT EXISTS public.office_settings (
    id BIGINT PRIMARY KEY DEFAULT 1,
    name TEXT NOT NULL DEFAULT 'Kantor Pusat Solo Baru',
    lat DOUBLE PRECISION NOT NULL DEFAULT -7.6012,
    lng DOUBLE PRECISION NOT NULL DEFAULT 110.8185,
    radius INTEGER NOT NULL DEFAULT 200,
    admin_pin TEXT NOT NULL DEFAULT '1234',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO public.office_settings (id, name, lat, lng, radius, admin_pin)
VALUES (1, 'Kantor Pusat Solo Baru', -7.6012, 110.8185, 200, '1234')
ON CONFLICT (id) DO NOTHING;

CREATE TABLE IF NOT EXISTS public.attendances (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    attendance_code TEXT NOT NULL,
    emp_id TEXT NOT NULL,
    emp_name TEXT NOT NULL,
    emp_role TEXT NOT NULL DEFAULT 'Karyawan',
    type TEXT NOT NULL,
    work_mode TEXT NOT NULL,
    lat DOUBLE PRECISION NOT NULL,
    lng DOUBLE PRECISION NOT NULL,
    distance INTEGER NOT NULL DEFAULT 0,
    is_inside BOOLEAN NOT NULL DEFAULT FALSE,
    address TEXT,
    note TEXT DEFAULT '-',
    photo_url TEXT NOT NULL,
    attended_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.live_locations (
    emp_id TEXT PRIMARY KEY,
    emp_name TEXT NOT NULL,
    emp_role TEXT NOT NULL DEFAULT 'Karyawan',
    work_mode TEXT NOT NULL DEFAULT 'WFO',
    lat DOUBLE PRECISION NOT NULL,
    lng DOUBLE PRECISION NOT NULL,
    accuracy INTEGER NOT NULL DEFAULT 0,
    distance INTEGER NOT NULL DEFAULT 0,
    is_inside BOOLEAN NOT NULL DEFAULT FALSE,
    address TEXT,
    is_tracking BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.employees (
    emp_id TEXT PRIMARY KEY,
    emp_name TEXT NOT NULL,
    emp_role TEXT NOT NULL DEFAULT 'Staff Operasional',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.office_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendances ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.live_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employees ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "allow_all_office" ON public.office_settings;
CREATE POLICY "allow_all_office" ON public.office_settings FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "allow_all_attendances" ON public.attendances;
CREATE POLICY "allow_all_attendances" ON public.attendances FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "allow_all_live" ON public.live_locations;
CREATE POLICY "allow_all_live" ON public.live_locations FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "allow_all_employees" ON public.employees;
CREATE POLICY "allow_all_employees" ON public.employees FOR ALL USING (true) WITH CHECK (true);

INSERT INTO storage.buckets (id, name, public)
VALUES ('hadirku-selfies', 'hadirku-selfies', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "allow_all_selfies" ON storage.objects;
CREATE POLICY "allow_all_selfies" ON storage.objects FOR ALL USING (bucket_id = 'hadirku-selfies') WITH CHECK (bucket_id = 'hadirku-selfies');

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'attendances'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.attendances;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'live_locations'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.live_locations;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'employees'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.employees;
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON TABLE public.office_settings TO anon, authenticated;
GRANT ALL ON TABLE public.attendances TO anon, authenticated;
GRANT ALL ON TABLE public.live_locations TO anon, authenticated;
GRANT ALL ON TABLE public.employees TO anon, authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;