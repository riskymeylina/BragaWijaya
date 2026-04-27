# Cerebrum

> OpenWolf's learning memory. Updated automatically as the AI learns from interactions.
> Do not edit manually unless correcting an error.
> Last updated: 2026-04-21

## User Preferences

- Gunakan URL/path backend yang dinamis untuk asset properti; jangan hardcode host seperti `10.0.2.2` di data seed atau payload persisten.
- Saat UI properti diubah, user ingin backend + migrasi + seeder ikut disinkronkan, dan UI harus membaca data aktual dari backend (bukan hardcoded lokal).
- Untuk semua input kata sandi di auth flow, user ingin toggle tampilkan/sembunyikan password tersedia di tiap field.
- Untuk setiap shell command, cek dulu apakah `rtk` mendukung command tersebut; jika bisa, selalu pakai prefix `rtk` untuk hemat token dan konsistensi workflow.

## Key Learnings

- **Project:** puimey
- **Description:** A new Flutter project.
- Detail properti kini membutuhkan payload `gallery` terstruktur dari backend agar modal preview dan keterangan gambar konsisten dengan data server.
- Tooling migration backend mengikuti best practice dengan memusatkan parsing env DB di `backend/src/config/db.js` dan helper migration filesystem/status di `backend/src/utils/migration.js`, sementara migration SQL historis tetap immutable.
- Auth OTP di project ini perlu memakai lebar box yang responsif dan dibungkus constraint tengah; lebar fixed enam digit membuat layout verify rusak di viewport mobile yang sempit.
- Fitur jadwal survei di project ini mengikuti alur buyer mengajukan request, lalu marketing memproses `pending -> approved/rejected`, dan kedua halaman Flutter harus membaca list dari backend, bukan data lokal.
- Backend CORS untuk Flutter web dev sebaiknya mengizinkan origin loopback lokal (`localhost`/`127.0.0.1`) lintas port, karena port web dev Flutter berubah-ubah dan preflight auth akan gagal bila allowlist hanya exact-match port tertentu.
- Asset properti memakai path `/uploads/properties/...` dari backend; selain membentuk URL absolut di controller, Express juga harus men-serve folder statis `backend/uploads/properties` atau browser akan mendapat `Cannot GET` meski file fisiknya ada.
- Hero banner home menggunakan `DecorationImage` pada container utama; pakai `BoxFit.cover` bila user ingin gambar memenuhi seluruh kartu, karena `BoxFit.contain` + alignment kanan hanya menampilkan gambar kecil di sisi kanan.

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

## Do-Not-Repeat

- Jika user minta "tambah" elemen UI, jangan hapus blok yang sudah ada; sisipkan di bawah atau di sekitar layout yang ada.
- Saat menyesuaikan bottom navbar, jangan membuat tinggi container terlalu besar hingga label/ikon terlihat tenggelam atau menyebabkan overflow.

<!-- Mistakes made and corrected. Each entry prevents the same mistake recurring. -->
<!-- Format: [YYYY-MM-DD] Description of what went wrong and what to do instead. -->

## Decision Log

- [2026-04-19] Gambar properti disimpan sebagai path stabil `/uploads/properties/...` di database, lalu controller membentuk URL final dari request host aktif. Dipilih agar seed tetap portable untuk emulator, web, dan host lokal lain tanpa migrasi ulang per environment.
