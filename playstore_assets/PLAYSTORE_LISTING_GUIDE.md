# Panduan Siap Salin — Upload Washora ke Google Play Console

Gunakan dokumen ini saat mengisi formulir di **Google Play Console**. Seluruh aset grafis ada di folder `playstore_assets/`, dan halaman web publik ada di folder `docs/`.

---

## 1. Aktifkan GitHub Pages (Agar Link Privacy Policy & Hapus Akun Online)

1. Buka repositori GitHub: `https://github.com/RafiDzo/laundry_apk`
2. Masuk ke **Settings** → **Pages** (di menu sebelah kiri).
3. Pada **Build and deployment → Source**, pilih **Deploy from a branch**.
4. Pada **Branch**, pilih `main` dan folder `/docs`, lalu klik **Save**.
5. Tunggu 1–2 menit hingga tautan berikut aktif:
   - **Website / Landing:** `https://rafidzo.github.io/laundry_apk/`
   - **Privacy Policy URL:** `https://rafidzo.github.io/laundry_apk/privacy-policy.html`
   - **Account Deletion URL:** `https://rafidzo.github.io/laundry_apk/delete-account.html`

---

## 2. Main Store Listing (Siap Copy-Paste)

- **App name (maks. 30 karakter):**
  `Washora`

- **Short description (74 / 80 karakter):**
  `Pesan laundry antar-jemput, lacak cucian real-time, & kelola outlet Mitra.`

- **Full description:**
```text
Washora adalah aplikasi layanan laundry modern yang menghubungkan pelanggan dengan outlet laundry tepercaya di sekitar Anda—praktis, transparan, dan mudah digunakan.

UNTUK PENGGUNA (PELANGGAN):
• Temukan Outlet Terdekat: Lihat daftar outlet laundry beserta estimasi jarak, rating, tarif per kilogram, dan status antrian secara langsung.
• Beragam Pilihan Layanan: Pilih cuci kiloan, cuci kilat express, cuci satuan, hingga setrika saja sesuai kebutuhan.
• Antar-Jemput & Drop-off: Atur alamat penjemputan lewat peta atau antarkan langsung ke outlet pilihan.
• Lacak Progres Real-time: Terima notifikasi otomatis setiap status cucian berubah (diterima, dicuci, dikeringkan, selesai, hingga diantar).
• Chat Langsung & Ulasan: Hubungi pihak outlet langsung di dalam aplikasi dan berikan rating setelah layanan selesai.
• Struk Digital & Perlindungan Klaim: Simpan bukti pesanan digital dan ajukan klaim apabila terjadi kendala pada cucian.

UNTUK MITRA LAUNDRY (PEMILIK OUTLET):
• Kelola Pesanan Lebih Rapi: Terima pesanan masuk, perbarui status cucian, dan pantau transaksi harian dalam satu dashboard.
• Atur Layanan, Harga & Promo: Sesuaikan daftar layanan, tarif, jam operasional, ongkir antar-jemput, dan promo outlet kapan saja.
• Cetak Struk & Laporan Omzet: Cetak atau bagikan nota pesanan serta pantau laporan pendapatan dan kas kecil outlet.

Washora — Bersih & Wangi Sekali Sentuh.
```

- **App Category:** `Lifestyle` (atau `House & Home`)
- **Contact Email:** `lenonparama@gmail.com`
- **Aset Visual Siap Upload:**
  - **App Icon (512×512):** `playstore_assets/app_icon_512x512.png`
  - **Feature Graphic (1024×500):** `playstore_assets/feature_graphic_1024x500.png`
  - **Phone Screenshots (min. 2, ideal 4–6):** Ambil tangkapan layar langsung dari HP/Chrome (`Role Selection`, `Beranda`, `Detail Outlet`, `Tracking Pesanan`, `Dashboard Mitra`).

---

## 3. App Content & Formulir Kebijakan

1. **Privacy Policy:**
   Isi dengan: `https://rafidzo.github.io/laundry_apk/privacy-policy.html`
2. **App Access (WAJIB karena aplikasi memerlukan login):**
   - Pilih: **All or some functionality in my app is restricted**
   - Klik **Add instructions** → masukkan:
     - Name: `Akun Demo Pengguna`
     - Email & Password: *(isi 1 akun Pengguna aktif yang Anda siapkan khusus untuk reviewer Google)*
     - Instructions: `Pilih peran "Pengguna", tekan "Lanjutkan sebagai Pengguna", lalu masuk menggunakan email dan password di atas untuk melihat daftar outlet, detail layanan, dan alur pemesanan.`
3. **Ads:**
   - Pilih: **No, my app does not contain ads**
4. **Content Rating (IARC):**
   - Isi kuesioner secara jujur (tidak ada kekerasan, perjudian, atau konten dewasa; ada fitur chat antar pengguna & mitra). Hasil umum: **3+ / Semua Umur**.
5. **Target Audience:**
   - Centang **13–15, 16–17, 18 and over** (jangan centang usia di bawah 13 tahun agar tidak masuk aturan khusus *Families Policy*).

---

## 4. Panduan Pengisian Data Safety

- **Does your app collect or share any of the required user data types?** → **Yes**
- **Is all of the user data collected by your app encrypted in transit?** → **Yes**
- **Do you provide a way for users to request that their data is deleted?** → **Yes**
- **Delete account URL:** `https://rafidzo.github.io/laundry_apk/delete-account.html`
- **Daftar tipe data yang dicentang (Collected, NOT sold/shared for ads):**
  1. **Personal info → Name** (*Collected*, *App functionality*, *Account management*)
  2. **Personal info → Email address** (*Collected*, *App functionality*, *Account management*)
  3. **Personal info → Address** (*Collected*, *App functionality*)
  4. **Location → Approximate / Precise location** (*Collected*, *Optional*, *App functionality* — untuk peta/jarak outlet)
  5. **Photos and videos → Photos** (*Collected*, *Optional*, *App functionality* — foto profil, foto outlet, bukti klaim)
  6. **Messages → Other in-app messages** (*Collected*, *App functionality* — chat Pengguna & Mitra)
  7. **Device or other IDs** (*Collected*, *App functionality* — token FCM untuk notifikasi pesanan)

---

## 5. Release Notes (Rilis Perdana `1.0.0`)

```text
Rilis perdana Washora!
• Pesan layanan laundry antar-jemput maupun drop-off dengan mudah.
• Lacak status cucian secara real-time lengkap dengan notifikasi dan chat outlet.
• Dashboard khusus Mitra Laundry untuk mengelola order, layanan, struk, dan laporan omzet.
```

---

## 6. Pengingat Akhir Sebelum `flutter build appbundle --release`

1. Jalankan `supabase_hapus_akun.sql` di **Supabase Dashboard → SQL Editor → Run**.
2. Daftarkan package `com.washora.app` + SHA-1 Release (`4A:5F:9E:FB:5F:4F:1B:5A:5F:D5:95:DC:42:6A:EA:C2:AB:87:09:46`) di **Firebase Console (`washora-laundry`)**, lalu timpa `android/app/google-services.json`.
3. Backup aman file `android/app/upload-keystore.jks` dan `android/key.properties` di Google Drive pribadi (jangan pernah di-push ke GitHub).
4. Jalankan build rilis:
   ```powershell
   flutter clean
   flutter pub get
   flutter build appbundle --release
   ```
   Upload file hasil build di: `build/app/outputs/bundle/release/app-release.aab`.
