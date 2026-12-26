
-- =====================================================
-- 1. MEMBUAT TABEL PORTFOLIO PROFILE
-- =====================================================

CREATE TABLE IF NOT EXISTS public.portfolio_profile (
  id integer PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  full_name text NOT NULL DEFAULT '',
  headline text NOT NULL DEFAULT '',
  about text NOT NULL DEFAULT '',
  location text NOT NULL DEFAULT '',
  email text NOT NULL DEFAULT '',
  phone text NOT NULL DEFAULT '',
  linkedin text NOT NULL DEFAULT '',
  github text NOT NULL DEFAULT '',
  photo_url text NOT NULL DEFAULT '',
  updated_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO public.portfolio_profile (id)
VALUES (1)
ON CONFLICT (id) DO NOTHING;


-- =====================================================
-- 2. MEMBUAT TABEL PORTFOLIO ITEMS
-- =====================================================

CREATE TABLE IF NOT EXISTS public.portfolio_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category text NOT NULL CHECK (
    category IN (
      'project',
      'experience',
      'education',
      'skill',
      'certificate'
    )
  ),
  title text NOT NULL,
  subtitle text NOT NULL DEFAULT '',
  description text NOT NULL DEFAULT '',
  date_label text NOT NULL DEFAULT '',
  url text NOT NULL DEFAULT '',
  image_url text NOT NULL DEFAULT '',
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);


-- =====================================================
-- 3. MEMBERIKAN AKSES SCHEMA DAN TABEL
-- =====================================================

GRANT USAGE ON SCHEMA public TO anon, authenticated;

-- Profil: publik hanya membaca, admin dapat mengubah.
GRANT SELECT ON TABLE public.portfolio_profile
TO anon, authenticated;

GRANT UPDATE ON TABLE public.portfolio_profile
TO authenticated;

-- Portfolio items: publik membaca, admin mengelola.
GRANT SELECT ON TABLE public.portfolio_items
TO anon, authenticated;

GRANT INSERT, UPDATE, DELETE
ON TABLE public.portfolio_items
TO authenticated;


-- =====================================================
-- 4. MENGAKTIFKAN ROW LEVEL SECURITY
-- =====================================================

ALTER TABLE public.portfolio_profile
ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.portfolio_items
ENABLE ROW LEVEL SECURITY;


-- =====================================================
-- 5. POLICY PORTFOLIO PROFILE
-- =====================================================

-- Hapus policy yang digunakan pada konfigurasi sebelumnya.
DROP POLICY IF EXISTS "Public can read profile"
ON public.portfolio_profile;

DROP POLICY IF EXISTS "Public read profile"
ON public.portfolio_profile;

DROP POLICY IF EXISTS "Authenticated update profile"
ON public.portfolio_profile;

DROP POLICY IF EXISTS "Authenticated admins can update profile"
ON public.portfolio_profile;


-- Pengunjung boleh membaca profil.
CREATE POLICY "Public can read profile"
ON public.portfolio_profile
FOR SELECT
TO anon, authenticated
USING (true);


-- Admin yang sudah login boleh mengubah profil.
CREATE POLICY "Authenticated admins can update profile"
ON public.portfolio_profile
FOR UPDATE
TO authenticated
USING (auth.role() = 'authenticated')
WITH CHECK (auth.role() = 'authenticated');


-- =====================================================
-- 6. POLICY PORTFOLIO ITEMS
-- =====================================================

DROP POLICY IF EXISTS "Public can read portfolio items"
ON public.portfolio_items;

DROP POLICY IF EXISTS "Public read portfolio items"
ON public.portfolio_items;

DROP POLICY IF EXISTS "Authenticated insert portfolio items"
ON public.portfolio_items;

DROP POLICY IF EXISTS "Authenticated update portfolio items"
ON public.portfolio_items;

DROP POLICY IF EXISTS "Authenticated delete portfolio items"
ON public.portfolio_items;

DROP POLICY IF EXISTS "Authenticated admins can insert portfolio items"
ON public.portfolio_items;

DROP POLICY IF EXISTS "Authenticated admins can update portfolio items"
ON public.portfolio_items;

DROP POLICY IF EXISTS "Authenticated admins can delete portfolio items"
ON public.portfolio_items;


-- Pengunjung boleh membaca daftar portofolio.
CREATE POLICY "Public can read portfolio items"
ON public.portfolio_items
FOR SELECT
TO anon, authenticated
USING (true);


-- Admin boleh menambahkan data.
CREATE POLICY "Authenticated admins can insert portfolio items"
ON public.portfolio_items
FOR INSERT
TO authenticated
WITH CHECK (auth.role() = 'authenticated');


-- Admin boleh mengubah data.
CREATE POLICY "Authenticated admins can update portfolio items"
ON public.portfolio_items
FOR UPDATE
TO authenticated
USING (auth.role() = 'authenticated')
WITH CHECK (auth.role() = 'authenticated');


-- Admin boleh menghapus data.
CREATE POLICY "Authenticated admins can delete portfolio items"
ON public.portfolio_items
FOR DELETE
TO authenticated
USING (auth.role() = 'authenticated');


-- =====================================================
-- 7. PENGATURAN STORAGE BUCKET
-- =====================================================

-- Pastikan bucket tersedia dan dapat dibaca publik.
INSERT INTO storage.buckets (id, name, public)
VALUES ('portofolios_images', 'portofolios_images', true)
ON CONFLICT (id)
DO UPDATE SET public = true;


-- =====================================================
-- 8. STORAGE ACCESS POLICY
-- =====================================================

DROP POLICY IF EXISTS "Public read portfolio images"
ON storage.objects;

DROP POLICY IF EXISTS "Authenticated upload portfolio images"
ON storage.objects;

DROP POLICY IF EXISTS "Authenticated update portfolio images"
ON storage.objects;

DROP POLICY IF EXISTS "Authenticated delete portfolio images"
ON storage.objects;

DROP POLICY IF EXISTS "Public can read portfolio images"
ON storage.objects;

DROP POLICY IF EXISTS "Authenticated admins can upload portfolio images"
ON storage.objects;

DROP POLICY IF EXISTS "Authenticated admins can update portfolio images"
ON storage.objects;

DROP POLICY IF EXISTS "Authenticated admins can delete portfolio images"
ON storage.objects;


-- Semua pengunjung dapat melihat gambar.
CREATE POLICY "Public can read portfolio images"
ON storage.objects
FOR SELECT
TO anon, authenticated
USING (bucket_id = 'portofolios_images');


-- Admin dapat mengunggah gambar.
CREATE POLICY "Authenticated admins can upload portfolio images"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'portofolios_images');


-- Admin dapat memperbarui gambar.
CREATE POLICY "Authenticated admins can update portfolio images"
ON storage.objects
FOR UPDATE
TO authenticated
USING (bucket_id = 'portofolios_images')
WITH CHECK (bucket_id = 'portofolios_images');


-- Admin dapat menghapus gambar.
CREATE POLICY "Authenticated admins can delete portfolio images"
ON storage.objects
FOR DELETE
TO authenticated
USING (bucket_id = 'portofolios_images');

ALTER TABLE portfolio_profile
ADD COLUMN instagram TEXT DEFAULT '',
ADD COLUMN facebook TEXT DEFAULT '',
ADD COLUMN tiktok TEXT DEFAULT '',
ADD COLUMN twitter TEXT DEFAULT '';
-- =====================================================
-- SELESAI
-- =====================================================
