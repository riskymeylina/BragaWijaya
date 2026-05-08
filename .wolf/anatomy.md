# anatomy.md

> Auto-maintained by OpenWolf. Last scanned: 2026-04-29T01:10:00.000Z
> Files: 2 tracked | Anatomy hits: 0 | Misses: 0

## ./


## ./backend/migrations/

### 0003_create_properties.sql
- Seed properti kini diposisikan sebagai listing jual, bukan staycation/sewa, dengan promo, deskripsi, dan harga yang disesuaikan.

### 0009_update_properties_for_sale.sql
- Migrasi pembaruan untuk menyamakan data properti yang sudah ada ke copy penjualan dan harga jual yang konsisten.


## ./backend/src/controllers/


## ./backend/src/routes/


## ./backend/src/scripts/

### migrate.js
- Runner migrasi utama kini diekspor sebagai fungsi agar bisa dipakai ulang oleh script fresh.

### migrateFresh.js
- Script fresh reset menghapus database target, membuat ulang database, lalu menjalankan pipeline migrasi yang sama.

## ./backend/src/services/


## ./lib/models/


## ./lib/screens/home/

### home_page.dart
- Subtitle kategori Kos diubah dari nuansa sewa harian-bulanan menjadi aset investasi agar konsisten dengan model jual properti.


## ./lib/screens/auth/


## ./lib/screens/auth/utils/


## ./lib/screens/auth/widgets/


## ./lib/screens/consultation/


## ./lib/screens/like/

### liked_properties_section.dart
- UI section Halaman Suka dipisah dari Home untuk modularisasi fitur likes tanpa mengubah tampilan.
- Menampilkan layout recent-like plus history list ala referensi, dengan data dari LikedPropertiesStore dan tanpa CTA jelajah di halaman.
- Runtime-safe after removing the Container.color/decoration conflict in the recent liked card.
- ~320 tokens


## ./lib/screens/surveys/


## ./lib/services/

### property_service.dart
- Format harga properti kini memakai currency Rupiah penuh dari `intl` supaya nominal jual tampil konsisten di seluruh aplikasi.

### liked_properties_store.dart
- Holds global in-memory liked/favorite property state and listeners for cross-screen sync.
- Used by property detail and home likes tab to keep UI updated immediately.
- ~120 tokens


## ./lib/screens/property/

### property_detail_page.dart
- Label harga detail diubah dari `/Night` menjadi konteks harga jual.

### property_preferences_page.dart
- Section harga preferensi diseragamkan menjadi `Rentang Harga Properti`.


## ./lib/widgets/


## ./lib/widgets/home/


## .claude/


## .claude/agents/


## .claude/rules/


## .claude/worktrees/agent-a1fd7251/


## .claude/worktrees/agent-a1fd7251/.claude/


## .claude/worktrees/agent-a1fd7251/.dart_tool/


## .claude/worktrees/agent-a1fd7251/.dart_tool/dartpad/


## .claude/worktrees/agent-a1fd7251/.dart_tool/extension_discovery/


## .claude/worktrees/agent-a1fd7251/android/


## .claude/worktrees/agent-a1fd7251/android/.gradle/8.12/


## .claude/worktrees/agent-a1fd7251/android/.gradle/buildOutputCleanup/


## .claude/worktrees/agent-a1fd7251/android/.gradle/vcs-1/


## .claude/worktrees/agent-a1fd7251/android/app/


## .claude/worktrees/agent-a1fd7251/android/app/src/debug/


## .claude/worktrees/agent-a1fd7251/android/app/src/main/


## .claude/worktrees/agent-a1fd7251/android/app/src/main/java/io/flutter/plugins/


## .claude/worktrees/agent-a1fd7251/android/app/src/main/kotlin/com/example/mobile/


## .claude/worktrees/agent-a1fd7251/android/app/src/main/res/drawable-v21/


## .claude/worktrees/agent-a1fd7251/android/app/src/main/res/drawable/


## .claude/worktrees/agent-a1fd7251/android/app/src/main/res/values-night/


## .claude/worktrees/agent-a1fd7251/android/app/src/main/res/values/


## .claude/worktrees/agent-a1fd7251/android/app/src/profile/


## .claude/worktrees/agent-a1fd7251/android/gradle/wrapper/


## .claude/worktrees/agent-a1fd7251/ios/


## .claude/worktrees/agent-a1fd7251/ios/Flutter/


## .claude/worktrees/agent-a1fd7251/ios/Flutter/ephemeral/


## .claude/worktrees/agent-a1fd7251/ios/Runner.xcodeproj/


## .claude/worktrees/agent-a1fd7251/ios/Runner.xcodeproj/project.xcworkspace/


## .claude/worktrees/agent-a1fd7251/ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/


## .claude/worktrees/agent-a1fd7251/ios/Runner.xcodeproj/xcshareddata/xcschemes/


## .claude/worktrees/agent-a1fd7251/ios/Runner.xcworkspace/


## .claude/worktrees/agent-a1fd7251/ios/Runner.xcworkspace/xcshareddata/


## .claude/worktrees/agent-a1fd7251/ios/Runner/


## .claude/worktrees/agent-a1fd7251/ios/Runner/Assets.xcassets/AppIcon.appiconset/


## .claude/worktrees/agent-a1fd7251/ios/Runner/Assets.xcassets/LaunchImage.imageset/


## .claude/worktrees/agent-a1fd7251/ios/Runner/Base.lproj/


## .claude/worktrees/agent-a1fd7251/ios/RunnerTests/


## .claude/worktrees/agent-a1fd7251/lib/


## .claude/worktrees/agent-a1fd7251/lib/screens/auth/


## .claude/worktrees/agent-a1fd7251/lib/screens/home/


## .claude/worktrees/agent-a1fd7251/lib/screens/notifications/


## .claude/worktrees/agent-a1fd7251/lib/screens/onboarding/


## .claude/worktrees/agent-a1fd7251/lib/screens/splash/


## .claude/worktrees/agent-a1fd7251/lib/services/


## .claude/worktrees/agent-a1fd7251/lib/widgets/


## .claude/worktrees/agent-a1fd7251/linux/


## .claude/worktrees/agent-a1fd7251/linux/flutter/


## .claude/worktrees/agent-a1fd7251/linux/runner/


## .claude/worktrees/agent-a1fd7251/macos/


## .claude/worktrees/agent-a1fd7251/macos/Flutter/


## .claude/worktrees/agent-a1fd7251/macos/Flutter/ephemeral/


## .claude/worktrees/agent-a1fd7251/macos/Runner.xcodeproj/


## .claude/worktrees/agent-a1fd7251/macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/


## .claude/worktrees/agent-a1fd7251/macos/Runner.xcodeproj/xcshareddata/xcschemes/


## .claude/worktrees/agent-a1fd7251/macos/Runner.xcworkspace/


## .claude/worktrees/agent-a1fd7251/macos/Runner.xcworkspace/xcshareddata/


## .claude/worktrees/agent-a1fd7251/macos/Runner/


## .claude/worktrees/agent-a1fd7251/macos/Runner/Assets.xcassets/AppIcon.appiconset/


## .claude/worktrees/agent-a1fd7251/macos/Runner/Base.lproj/


## .claude/worktrees/agent-a1fd7251/macos/Runner/Configs/


## .claude/worktrees/agent-a1fd7251/macos/RunnerTests/


## .claude/worktrees/agent-a1fd7251/test/


## .claude/worktrees/agent-a1fd7251/web/


## .claude/worktrees/agent-a1fd7251/windows/


## .claude/worktrees/agent-a1fd7251/windows/flutter/


## .claude/worktrees/agent-a1fd7251/windows/runner/


## .claude/worktrees/agent-a7cda9fb/


## .claude/worktrees/agent-a7cda9fb/.claude/


## .claude/worktrees/agent-a7cda9fb/.dart_tool/


## .claude/worktrees/agent-a7cda9fb/.dart_tool/dartpad/


## .claude/worktrees/agent-a7cda9fb/.dart_tool/extension_discovery/


## .claude/worktrees/agent-a7cda9fb/android/


## .claude/worktrees/agent-a7cda9fb/android/.gradle/8.12/


## .claude/worktrees/agent-a7cda9fb/android/.gradle/buildOutputCleanup/


## .claude/worktrees/agent-a7cda9fb/android/.gradle/vcs-1/


## .claude/worktrees/agent-a7cda9fb/android/app/


## .claude/worktrees/agent-a7cda9fb/android/app/src/debug/


## .claude/worktrees/agent-a7cda9fb/android/app/src/main/


## .claude/worktrees/agent-a7cda9fb/android/app/src/main/java/io/flutter/plugins/


## .claude/worktrees/agent-a7cda9fb/android/app/src/main/kotlin/com/example/mobile/


## .claude/worktrees/agent-a7cda9fb/android/app/src/main/res/drawable-v21/


## .claude/worktrees/agent-a7cda9fb/android/app/src/main/res/drawable/


## .claude/worktrees/agent-a7cda9fb/android/app/src/main/res/values-night/


## .claude/worktrees/agent-a7cda9fb/android/app/src/main/res/values/


## .claude/worktrees/agent-a7cda9fb/android/app/src/profile/


## .claude/worktrees/agent-a7cda9fb/android/gradle/wrapper/


## .claude/worktrees/agent-a7cda9fb/ios/


## .claude/worktrees/agent-a7cda9fb/ios/Flutter/


## .claude/worktrees/agent-a7cda9fb/ios/Flutter/ephemeral/


## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcodeproj/


## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcodeproj/project.xcworkspace/


## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/


## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcodeproj/xcshareddata/xcschemes/


## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcworkspace/


## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcworkspace/xcshareddata/


## .claude/worktrees/agent-a7cda9fb/ios/Runner/


## .claude/worktrees/agent-a7cda9fb/ios/Runner/Assets.xcassets/AppIcon.appiconset/


## .claude/worktrees/agent-a7cda9fb/ios/Runner/Assets.xcassets/LaunchImage.imageset/


## .claude/worktrees/agent-a7cda9fb/ios/Runner/Base.lproj/


## .claude/worktrees/agent-a7cda9fb/ios/RunnerTests/


## .claude/worktrees/agent-a7cda9fb/lib/


## .claude/worktrees/agent-a7cda9fb/lib/screens/auth/


## .claude/worktrees/agent-a7cda9fb/lib/screens/home/


## .claude/worktrees/agent-a7cda9fb/lib/screens/notifications/


## .claude/worktrees/agent-a7cda9fb/lib/screens/onboarding/


## .claude/worktrees/agent-a7cda9fb/lib/screens/splash/


## .claude/worktrees/agent-a7cda9fb/lib/services/


## .claude/worktrees/agent-a7cda9fb/lib/widgets/


## .claude/worktrees/agent-a7cda9fb/linux/


## .claude/worktrees/agent-a7cda9fb/linux/flutter/


## .claude/worktrees/agent-a7cda9fb/linux/runner/


## .claude/worktrees/agent-a7cda9fb/macos/


## .claude/worktrees/agent-a7cda9fb/macos/Flutter/


## .claude/worktrees/agent-a7cda9fb/macos/Flutter/ephemeral/


## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcodeproj/


## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/


## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcodeproj/xcshareddata/xcschemes/


## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcworkspace/


## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcworkspace/xcshareddata/


## .claude/worktrees/agent-a7cda9fb/macos/Runner/


## .claude/worktrees/agent-a7cda9fb/macos/Runner/Assets.xcassets/AppIcon.appiconset/


## .claude/worktrees/agent-a7cda9fb/macos/Runner/Base.lproj/


## .claude/worktrees/agent-a7cda9fb/macos/Runner/Configs/


## .claude/worktrees/agent-a7cda9fb/macos/RunnerTests/


## .claude/worktrees/agent-a7cda9fb/test/


## .claude/worktrees/agent-a7cda9fb/web/


## .claude/worktrees/agent-a7cda9fb/windows/


## .claude/worktrees/agent-a7cda9fb/windows/flutter/


## .claude/worktrees/agent-a7cda9fb/windows/runner/


## .claude/worktrees/agent-ab05c0df/


## .claude/worktrees/agent-ab05c0df/.claude/


## .claude/worktrees/agent-ab05c0df/.dart_tool/


## .claude/worktrees/agent-ab05c0df/.dart_tool/dartpad/


## .claude/worktrees/agent-ab05c0df/.dart_tool/extension_discovery/


## .claude/worktrees/agent-ab05c0df/android/


## .claude/worktrees/agent-ab05c0df/android/.gradle/8.12/


## .claude/worktrees/agent-ab05c0df/android/.gradle/buildOutputCleanup/


## .claude/worktrees/agent-ab05c0df/android/.gradle/vcs-1/


## .claude/worktrees/agent-ab05c0df/android/app/


## .claude/worktrees/agent-ab05c0df/android/app/src/debug/


## .claude/worktrees/agent-ab05c0df/android/app/src/main/


## .claude/worktrees/agent-ab05c0df/android/app/src/main/java/io/flutter/plugins/


## .claude/worktrees/agent-ab05c0df/android/app/src/main/kotlin/com/example/mobile/


## .claude/worktrees/agent-ab05c0df/android/app/src/main/res/drawable-v21/


## .claude/worktrees/agent-ab05c0df/android/app/src/main/res/drawable/


## .claude/worktrees/agent-ab05c0df/android/app/src/main/res/values-night/


## .claude/worktrees/agent-ab05c0df/android/app/src/main/res/values/


## .claude/worktrees/agent-ab05c0df/android/app/src/profile/


## .claude/worktrees/agent-ab05c0df/android/gradle/wrapper/


## .claude/worktrees/agent-ab05c0df/ios/


## .claude/worktrees/agent-ab05c0df/ios/Flutter/


## .claude/worktrees/agent-ab05c0df/ios/Flutter/ephemeral/


## .claude/worktrees/agent-ab05c0df/ios/Runner.xcodeproj/


## .claude/worktrees/agent-ab05c0df/ios/Runner.xcodeproj/project.xcworkspace/


## .claude/worktrees/agent-ab05c0df/ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/


## .claude/worktrees/agent-ab05c0df/ios/Runner.xcodeproj/xcshareddata/xcschemes/


## .claude/worktrees/agent-ab05c0df/ios/Runner.xcworkspace/


## .claude/worktrees/agent-ab05c0df/ios/Runner.xcworkspace/xcshareddata/


## .claude/worktrees/agent-ab05c0df/ios/Runner/


## .claude/worktrees/agent-ab05c0df/ios/Runner/Assets.xcassets/AppIcon.appiconset/


## .claude/worktrees/agent-ab05c0df/ios/Runner/Assets.xcassets/LaunchImage.imageset/


## .claude/worktrees/agent-ab05c0df/ios/Runner/Base.lproj/


## .claude/worktrees/agent-ab05c0df/ios/RunnerTests/


## .claude/worktrees/agent-ab05c0df/lib/


## .claude/worktrees/agent-ab05c0df/lib/screens/auth/


## .claude/worktrees/agent-ab05c0df/lib/screens/home/


## .claude/worktrees/agent-ab05c0df/lib/screens/notifications/


## .claude/worktrees/agent-ab05c0df/lib/screens/onboarding/


## .claude/worktrees/agent-ab05c0df/lib/screens/splash/


## .claude/worktrees/agent-ab05c0df/lib/services/


## .claude/worktrees/agent-ab05c0df/lib/widgets/


## .claude/worktrees/agent-ab05c0df/linux/


## .claude/worktrees/agent-ab05c0df/linux/flutter/


## .claude/worktrees/agent-ab05c0df/linux/runner/


## .claude/worktrees/agent-ab05c0df/macos/


## .claude/worktrees/agent-ab05c0df/macos/Flutter/


## .claude/worktrees/agent-ab05c0df/macos/Flutter/ephemeral/


## .claude/worktrees/agent-ab05c0df/macos/Runner.xcodeproj/


## .claude/worktrees/agent-ab05c0df/macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/


## .claude/worktrees/agent-ab05c0df/macos/Runner.xcodeproj/xcshareddata/xcschemes/


## .claude/worktrees/agent-ab05c0df/macos/Runner.xcworkspace/


## .claude/worktrees/agent-ab05c0df/macos/Runner.xcworkspace/xcshareddata/


## .claude/worktrees/agent-ab05c0df/macos/Runner/


## .claude/worktrees/agent-ab05c0df/macos/Runner/Assets.xcassets/AppIcon.appiconset/


## .claude/worktrees/agent-ab05c0df/macos/Runner/Base.lproj/


## .claude/worktrees/agent-ab05c0df/macos/Runner/Configs/


## .claude/worktrees/agent-ab05c0df/macos/RunnerTests/


## .claude/worktrees/agent-ab05c0df/test/


## .claude/worktrees/agent-ab05c0df/web/


## .claude/worktrees/agent-ab05c0df/windows/


## .claude/worktrees/agent-ab05c0df/windows/flutter/


## .claude/worktrees/agent-ab05c0df/windows/runner/


## .dart_tool/


## .dart_tool/chrome-device/Default/


## .dart_tool/chrome-device/Default/AutofillStrikeDatabase/


## .dart_tool/chrome-device/Default/BudgetDatabase/


## .dart_tool/chrome-device/Default/ClientCertificates/


## .dart_tool/chrome-device/Default/Download Service/EntryDB/


## .dart_tool/chrome-device/Default/Extension Rules/


## .dart_tool/chrome-device/Default/Extension Scripts/


## .dart_tool/chrome-device/Default/Extension State/


## .dart_tool/chrome-device/Default/Feature Engagement Tracker/AvailabilityDB/


## .dart_tool/chrome-device/Default/Feature Engagement Tracker/EventDB/


## .dart_tool/chrome-device/Default/GCM Store/


## .dart_tool/chrome-device/Default/GCM Store/Encryption/


## .dart_tool/chrome-device/Default/Local Storage/leveldb/


## .dart_tool/chrome-device/Default/Network/


## .dart_tool/chrome-device/Default/PersistentOriginTrials/


## .dart_tool/chrome-device/Default/Safe Browsing Network/


## .dart_tool/chrome-device/Default/Segmentation Platform/SegmentInfoDB/


## .dart_tool/chrome-device/Default/Segmentation Platform/SignalDB/


## .dart_tool/chrome-device/Default/chrome_cart_db/


## .dart_tool/chrome-device/Default/commerce_subscription_db/


## .dart_tool/chrome-device/Default/discount_infos_db/


## .dart_tool/chrome-device/Default/discounts_db/


## .dart_tool/chrome-device/Default/optimization_guide_hint_cache_store/


## .dart_tool/chrome-device/Default/parcel_tracking_db/


## C:/Users/charl/.claude/plans/


## backend/


## backend/migrations/


## backend/src/


## backend/src/config/


## backend/src/controllers/


## backend/src/middleware/


## backend/src/routes/


## backend/src/scripts/


## backend/src/services/


## backend/src/utils/


## lib/


## lib/models/


## lib/screens/auth/


## lib/screens/auth/utils/


## lib/screens/auth/widgets/


## lib/screens/home/

- `home_page.dart` — Stateful widget: HomePage (~20284 tok)

## lib/screens/profile/


## lib/screens/property/


## lib/screens/surveys/


## lib/services/


## lib/widgets/

- `bottom_nav_section.dart` — Stateful widget: BottomNavSection (~1883 tok)

## lib/widgets/home/

