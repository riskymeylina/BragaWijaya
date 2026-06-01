# Cerebrum

> OpenWolf's learning memory. Updated automatically as the AI learns from interactions.
> Do not edit manually unless correcting an error.
> Last updated: 2026-04-21

## User Preferences

- Gunakan URL/path backend yang dinamis untuk asset properti; jangan hardcode host seperti `10.0.2.2` di data seed atau payload persisten.
- Saat UI properti diubah, user ingin backend + migrasi + seeder ikut disinkronkan, dan UI harus membaca data aktual dari backend (bukan hardcoded lokal).
- Saat detail properti menampilkan gallery, user ingin gambar ruang dipetakan ke asset Flutter lokal yang sesuai ruangnya (ruang tamu, kamar tidur 1/2, kamar mandi, dapur, ruang keluarga) sambil tetap memakai data backend untuk title/subtitle/details.
- Saat detail properti menampilkan gallery, mapping asset harus deterministik per slot ruang; jangan bergantung ke label backend yang generik karena bisa membuat kamar tidur 1/2, ruang tamu, ruang keluarga, dapur, atau kamar mandi tertukar.
- Saat viewer gambar galeri dibuka fullscreen, user ingin tombol kembali berbentuk panah kiri bulat di kiri atas overlay.
- Saat user minta perbaikan tampilan transaksi, fokusnya hanya UI/presentasi; jangan ubah alur bisnis atau algoritma pemesanan.
- Saat mengganti dataset properti, user ingin status bisnis `Tersedia`, `Booking`, dan `Terjual` dipakai konsisten; properti `Terjual` tidak boleh bisa dipesan.
- Saat mengganti dataset properti, bila ada relasi pemesanan/pembayaran yang masih bergantung ke properti lama, lebih aman mengarsipkan row lama daripada hard delete.
- Untuk properti jual, copy dan harga harus bernuansa penjualan properti; hindari label sewa, staycation, atau harga nightly.
- Saat user meminta gambar properti pakai gambar yang tersedia, utamakan asset backend-served splash.jpg jika itu file yang benar-benar ada di uploads.
- Untuk semua input kata sandi di auth flow, user ingin toggle tampilkan/sembunyikan password tersedia di tiap field.
- Untuk auth UI, primary CTA mengikuti krem onboarding (`#FDD096`) dan tombol sosial harus memakai asset lokal jika ikon gambar tersedia.
- Border input auth juga harus mengikuti krem CTA yang sama, bukan abu-abu default tema.
- Border input auth saat idle harus tetap terlihat abu-abu; krem hanya untuk state aktif/focus.
- Halaman konsultasi sebaiknya bernuansa premium cream/brown dengan hero card kuat, decorative background, dan kartu section yang rapi tanpa mengubah layar lain.
- Halaman notifikasi sebaiknya tetap menjadi layar utama yang rapi dengan banner izin inline; jangan munculkan modal push permission otomatis di atas daftar notifikasi.
- Tab konsultasi di Home sekarang memakai panel modular terpisah; route konsultasi penuh tetap di halaman lain agar tidak membingungkan.
- Alur konsultasi buyer sekarang harus langsung membuka route konsultasi utama; jangan tampilkan halaman perantara atau kartu konsultasi di Home.
- Topik konsultasi buyer harus fokus ke kebutuhan calon pembeli; topik survei wajib mengarah ke halaman jadwal survei buyer yang sudah ada.
- Untuk setiap shell command, cek dulu apakah `rtk` mendukung command tersebut; jika bisa, selalu pakai prefix `rtk` untuk hemat token dan konsistensi workflow.
- Purchase flow harus integrasi end-to-end dari property detail "Book Now" hingga payment upload: form penawaran → status tracking → upload bukti.

## Key Learnings

- **Project:** puimey
- **Description:** A new Flutter project.
- Detail properti kini membutuhkan payload `gallery` terstruktur dari backend agar modal preview dan keterangan gambar konsisten dengan data server.
- Detail properti kini bisa memetakan payload `gallery` terstruktur ke asset lokal Flutter per ruang, sehingga thumbnail/preview tetap konsisten walau backend hanya mengirim metadata ruang.
- Tooling migration backend mengikuti best practice dengan memusatkan parsing env DB di `backend/src/config/db.js` dan helper migration filesystem/status di `backend/src/utils/migration.js`, sementara migration SQL historis tetap immutable.
- Auth OTP di project ini perlu memakai lebar box yang responsif dan dibungkus constraint tengah; lebar fixed enam digit membuat layout verify rusak di viewport mobile yang sempit.
- Fitur jadwal survei di project ini mengikuti alur buyer mengajukan request, lalu marketing memproses `pending -> approved/rejected`, dan kedua halaman Flutter harus membaca list dari backend, bukan data lokal.
- Backend CORS untuk Flutter web dev sebaiknya mengizinkan origin loopback lokal (`localhost`/`127.0.0.1`) lintas port, karena port web dev Flutter berubah-ubah dan preflight auth akan gagal bila allowlist hanya exact-match port tertentu.
- Untuk akses dev ke emulator atau HP, backend URL Flutter sebaiknya bisa dioverride via `PUIMEY_API_BASE_URL`; build Android debug/profile juga perlu cleartext HTTP di manifest supaya request ke IP LAN tidak diblokir.
- Untuk akses dev ke emulator atau HP, backend URL Flutter sebaiknya bisa dioverride via `PUIMEY_API_BASE_URL`; build Android debug/profile juga perlu cleartext HTTP di manifest supaya request ke IP LAN tidak diblokir.
- Auth HTTP request di app ini sebaiknya punya timeout eksplisit; kalau backend lambat atau host salah, tanpa timeout spinner login bisa terlihat menggantung di device.
- Auth HTTP request di app ini sebaiknya punya timeout eksplisit; kalau backend lambat atau host salah, tanpa timeout spinner login bisa terlihat menggantung di device.
- Backend URL yang disimpan di app dan bisa diedit dari login screen mengurangi kebutuhan rebuild saat IP LAN berubah.
- Backend host untuk physical device sekarang lebih tepat ditulis langsung di AppConfig daripada dipilih lewat dialog UI.
- Asset properti memakai path `/uploads/properties/...` dari backend; selain membentuk URL absolut di controller, Express juga harus men-serve folder statis `backend/uploads/properties` atau browser akan mendapat `Cannot GET` meski file fisiknya ada.
- Catalog/search/detail property surfaces should include booking/sold rows in the API, but order flows should block only sold/archived properties.
- Hero banner home menggunakan `DecorationImage` pada container utama; pakai `BoxFit.cover` bila user ingin gambar memenuhi seluruh kartu, karena `BoxFit.contain` + alignment kanan hanya menampilkan gambar kecil di sisi kanan.
- Harga properti sekarang lebih cocok ditampilkan sebagai nominal Rupiah penuh via `intl` dibanding format nightly atau sewa singkat.
- Purchase flow structure: migration table `property_purchases` dengan snapshot buyer data + payment proof tracking; controller menangani CRUD roles (buyer create/upload, marketing review); Flutter form collect buyer data pre-fill dari profile, lalu navigate ke status page untuk tracking.
- Role aplikasi sekarang distandarkan ke tiga nilai enum: `pembeli`, `staf`, dan `admin`; istilah buyer/marketing lama hanya boleh tersisa sebagai nama domain/route historis, bukan nilai otorisasi.
- Fitur admin inti memakai namespace backend `/api/admin/*` dengan `requireAuth` + `requireRole('admin')`; Flutter admin services juga wajib mengecek session role admin sebelum request agar UX sesuai trust boundary.

## User Preferences

- Gunakan URL/path backend yang dinamis untuk asset properti; jangan hardcode host seperti `10.0.2.2` di data seed atau payload persisten.
- Saat UI properti diubah, user ingin backend + migrasi + seeder ikut disinkronkan, dan UI harus membaca data aktual dari backend (bukan hardcoded lokal).
- Untuk semua input kata sandi di auth flow, user ingin toggle tampilkan/sembunyikan password tersedia di tiap field.
- Untuk setiap shell command, cek dulu apakah `rtk` mendukung command tersebut; jika bisa, selalu pakai prefix `rtk` untuk hemat token dan konsistensi workflow.
- Saat user meminta menu/fitur baru di app, user mengharapkan wiring end-to-end: navigation Flutter, API backend, migration, dan seed data ikut dibuat sekaligus.
- Untuk fitur preferensi/filter buyer, user memilih scope awal yang lengkap: kategori multi-pilih, lokasi, harga, kamar, luas, dan catatan; jangan kirim versi placeholder yang hanya UI sederhana.
- Untuk workflow Claude Code multi-agent di repo ini, user memilih tetap satu branch untuk backend + Flutter; utamakan orchestrator, ownership file yang jelas, handoff eksplisit, git/integration review, dan security gate daripada worktree/branch terpisah.
- User ingin custom Claude agent dibuat khusus dalam scope project ini, bukan global user scope.
- Untuk navbar bawah, user ingin warna aksen tetap coklat (bukan biru/navy) dan container putih compact agar tombol aktif terlihat seperti dibingkai.
- Untuk request yang menyertakan gambar referensi navbar, utamakan meniru style visual referensi terbaru (mis. bar gelap + tombol aktif ungu menonjol) meski berbeda dari iterasi sebelumnya.
- Untuk navbar modern aplikasi, user sekarang mengarah ke bar gelap rounded dengan bubble aktif putih dan ikon coklat, plus notch yang bergeser mengikuti item aktif.
- Untuk navbar modern terakhir, user ingin versi yang compact dan minimalis seperti reference: bar gelap, bubble aktif putih kecil, ikon nonaktif abu terang, label aktif oranye/coklat, dan notch yang tidak terlalu lebar.
- Untuk update referensi navbar terbaru, user ingin versi terang (bar putih) dengan bubble aktif putih berikon coklat/oranye dan lekukan halus yang lebih compact.
- Untuk tampilan web desktop, jika user meminta kembali ke tampilan sebelumnya, pertahankan layout mobile/bottom navbar yang sudah ada dan jangan paksa drawer sidebar baru tanpa diminta lagi.
- Untuk tampilan web staf/admin, bottom navbar boleh disembunyikan dan navigasi dipindah ke menu button/sidebar yang sudah ada; buyer mobile tetap memakai bottom navbar.
- Untuk tab navbar Simpan, user kini ingin diganti menjadi Halaman Suka dengan ikon favorite, dan properti yang di-like dari detail harus otomatis muncul di halaman tersebut.
- Untuk Halaman Suka, user ingin tampilan yang lebih umum, rapi, dan aesthetic: hero ringkas, kartu favorit yang clean, dan tidak terlalu ramai elemen dekoratif.
- Untuk Halaman Suka, user sekarang ingin layout seperti referensi recent booking/history: kartu recent di atas, daftar history di bawah, dan tanpa CTA Jelajah Properti di dalam halaman.
- User tidak ingin semua UI/logic ditaruh di halaman Home; kode harus modular sesuai folder section fitur yang sudah disediakan, dengan tampilan tetap sama.
- Untuk Halaman Suka, user tidak ingin placeholder card terpisah; halaman harus langsung memakai layout daftar favorit properti yang umum (baik saat kosong maupun saat ada data).

## Do-Not-Repeat

- Jika user minta "tambah" elemen UI, jangan hapus blok yang sudah ada; sisipkan di bawah atau di sekitar layout yang ada.
- Saat menyesuaikan bottom navbar, jangan membuat tinggi container terlalu besar hingga label/ikon terlihat tenggelam atau menyebabkan overflow.

<!-- Mistakes made and corrected. Each entry prevents the same mistake recurring. -->
<!-- Format: [YYYY-MM-DD] Description of what went wrong and what to do instead. -->

## Decision Log

- [2026-04-19] Gambar properti disimpan sebagai path stabil `/uploads/properties/...` di database, lalu controller membentuk URL final dari request host aktif. Dipilih agar seed tetap portable untuk emulator, web, dan host lokal lain tanpa migrasi ulang per environment.
