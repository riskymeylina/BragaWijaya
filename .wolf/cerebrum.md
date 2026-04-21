# Cerebrum

> OpenWolf's learning memory. Updated automatically as the AI learns from interactions.
> Do not edit manually unless correcting an error.
> Last updated: 2026-04-19

## User Preferences

- Gunakan URL/path backend yang dinamis untuk asset properti; jangan hardcode host seperti `10.0.2.2` di data seed atau payload persisten.

## Key Learnings

- **Project:** puimey
- **Description:** A new Flutter project.

## Do-Not-Repeat

- Jika user minta "tambah" elemen UI, jangan hapus blok yang sudah ada; sisipkan di bawah atau di sekitar layout yang ada.

<!-- Mistakes made and corrected. Each entry prevents the same mistake recurring. -->
<!-- Format: [YYYY-MM-DD] Description of what went wrong and what to do instead. -->

## Decision Log

- [2026-04-19] Gambar properti disimpan sebagai path stabil `/uploads/properties/...` di database, lalu controller membentuk URL final dari request host aktif. Dipilih agar seed tetap portable untuk emulator, web, dan host lokal lain tanpa migrasi ulang per environment.
