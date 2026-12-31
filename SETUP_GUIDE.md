# Setup ArungMasa

## 1. Persiapan Environment

Buat file `.env.local` berdasarkan `.env.example`.

Isi konfigurasi Supabase:
- `VITE_SUPABASE_URL`: URL project Supabase.
- `VITE_SUPABASE_PUBLISHABLE_KEY`: Publishable key Supabase.

Pastikan URL tidak diakhiri `/rest/v1`.

## 2. Persiapan Database Supabase

1. Buka Supabase Dashboard.
2. Masuk ke SQL Editor.
3. Jalankan `supabase/migrations/001_setup.sql`.

Catatan: Data bab dan subbab harus sudah tersedia. Jika belum, jalankan `supabase/bab_subbab.sql` terlebih dahulu.

## 3. Menjalankan Secara Lokal

Jalankan perintah:

```bash
npm install
npm run dev
```

Untuk memeriksa hasil build:

```bash
npm run build
```

## 4. GitHub

Simpan perubahan proyek ke repository GitHub.

Pastikan file `.env.local` tidak ikut diunggah karena berisi konfigurasi pribadi.

## 5. Catatan Keamanan

- Jangan pernah mengunggah Supabase service role key.
- Publishable key boleh digunakan pada aplikasi frontend dengan konfigurasi Row Level Security yang benar.
- Skor kuis saat ini dihitung di browser. Untuk penggunaan produksi, validasi perhitungan skor sebaiknya dilakukan di server.
