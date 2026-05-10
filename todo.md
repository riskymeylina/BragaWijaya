# TODO: Fitur yang Belum Terimplementasi

Daftar ini hanya memuat fitur yang masih belum selesai atau masih parsial berdasarkan kondisi kode saat ini. Item yang sudah selesai, seperti Marketing screen dasar, Buyer Administration, Consultation Detail, Purchase Detail, Home Search/Filter/Explore, Pengaturan, dan Help tidak dicantumkan lagi.

## Auth

- [ ] Implementasikan login Google dan Facebook.
  - Status: Stub.
  - Bukti: `lib/screens/auth/login_screen.dart`.
  - Catatan: tombol social login masih memanggil handler `_handleSocialLogin()` yang menampilkan pesan "Login ... belum tersedia".

## Admin

- [ ] Implementasikan export/cetak laporan admin ke file atau print native.
  - Status: Parsial.
  - Bukti: `lib/screens/admin/admin_pages.dart`.
  - Catatan: laporan global, sales, availability, transaksi, dan invoice sudah tampil di aplikasi, tetapi belum ada generate PDF/Excel/CSV, share file, atau print native.

- [ ] Lengkapi CRUD properti admin untuk upload media dan gallery.
  - Status: Parsial.
  - Bukti: `lib/screens/admin/admin_pages.dart`, `backend/src/controllers/propertyController.js`.
  - Catatan: CRUD dasar properti sudah ada, tetapi form belum menyediakan upload thumbnail/image/gallery dan pengelolaan gallery multi-image.

## Marketing / Staf Pemasaran

- [ ] Lengkapi Konfirmasi Ketersediaan Properti dengan aksi update status.
  - Status: Parsial.
  - Bukti: `lib/screens/property/marketing_property_availability_page.dart`.
  - Catatan: halaman baru menampilkan properti tersedia dan tombol detail; belum bisa mengubah status properti menjadi tersedia/reserved/sold/archived dari akun staf.

- [ ] Batasi data Marketing "Saya" ke transaksi yang ditugaskan ke staf terkait.
  - Status: Belum ada assignment/filter staf.
  - Bukti: `lib/screens/purchases/marketing_orders_page.dart`, `lib/screens/purchases/marketing_transaction_recap_page.dart`, `backend/src/services/purchaseService.js`.
  - Catatan: halaman marketing saat ini memakai data semua order, bukan order berdasarkan assignment atau ownership staf.

## Notifications

- [ ] Lengkapi routing action notification untuk semua `actionUrl` backend.
  - Status: Parsial.
  - Bukti: `lib/screens/notifications/notifications_page.dart`.
  - Catatan: handler action notification baru mengenali beberapa path utama; route lain masih jatuh ke snackbar/error fallback.

- [ ] Implementasikan push notification delivery native/realtime.
  - Status: Belum ada integrasi push delivery.
  - Bukti: `lib/screens/notifications/notifications_page.dart`, `backend/src/routes/notificationRoutes.js`.
  - Catatan: inbox dan permission notification sudah ada, tetapi belum terlihat integrasi FCM/APNs, device token registration, atau realtime delivery.

## Purchase / Transaksi

- [ ] Implementasikan cetak/export/share invoice transaksi yang sebenarnya.
  - Status: Parsial.
  - Bukti: `lib/screens/admin/admin_pages.dart`, `lib/screens/purchases/purchase_detail_page.dart`.
  - Catatan: detail order dan dialog ringkasan sudah ada, tetapi belum ada generate invoice PDF, print native, atau share/download file.

## Testing / Quality

- [ ] Perbaiki smoke test Flutter bawaan.
  - Status: Gagal.
  - Bukti: `test/widget_test.dart`.
  - Catatan: `flutter test` gagal karena test masih mencari counter template teks "0", sementara aplikasi sudah bukan counter app.

- [ ] Investigasi crash Flutter/Dart analyzer.
  - Status: Tooling crash.
  - Bukti: `flutter_11.log`, `flutter_12.log`.
  - Catatan: `flutter analyze` / `dart analyze` pernah crash dengan analysis server exit code 255 dan library cycle/link exception.
