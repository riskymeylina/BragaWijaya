# anatomy.md

> Auto-maintained by OpenWolf. Last scanned: 2026-05-10T16:13:16.104Z
> Files: 80 tracked | Anatomy hits: 0 | Misses: 0

## ./

- `pubspec.yaml` — Dart/Flutter package manifest (~397 tok)
- `todo.md` — TODO: Fitur yang Belum Terimplementasi (~1331 tok)
- `backend/migrations/0003_create_properties.sql`, `backend/migrations/0004_sync_property_image_paths.sql`, `backend/migrations/0005_create_property_gallery_images.sql`, `backend/migrations/0018_replace_property_dataset.sql`, `backend/uploads/properties/splash.jpg` — seeded property and gallery images now point to the backend-served splash.jpg asset so the default property imagery always resolves.
- `backend/migrations/0019_seed_property_featured_and_gallery.sql` — follow-up dataset migration that restores featured properties and seeds splash-based gallery rows for PR001-PR010 so featured lists and detail galleries are not empty.
- `backend/src/services/purchaseService.js`, `backend/src/controllers/purchaseController.js`, `backend/src/controllers/reportController.js`, `lib/models/purchase_order_model.dart`, `lib/screens/purchases/widgets/payment_info_card.dart`, `lib/screens/purchases/widgets/staff_payment_summary_card.dart`, `lib/services/invoice_pdf_service.dart` — default transfer details now point to PT. Astana Karya Bandawasa with a Bank BCA note surfaced in API payloads and payment views.
- `README.md`, `lib/services/app_config.dart`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/debug/AndroidManifest.xml`, `android/app/src/profile/AndroidManifest.xml` — dev run notes now cover emulator/phone API base URL handling and Android cleartext HTTP.
- `android/gradle.properties` — disables Kotlin incremental compilation to avoid Windows file_picker cache root mismatch during debug builds.
- `lib/services/auth_service.dart` — auth HTTP calls now use a request timeout so login and session checks fail fast instead of spinning indefinitely on a dead backend.
- `lib/services/app_config.dart`, `lib/main.dart` — Android emulator uses `10.0.2.2` while physical devices use the LAN IP constant in AppConfig.

## ./backend/migrations/


## ./backend/src/controllers/

- `backend/src/controllers/propertyController.js`, `backend/src/controllers/purchaseController.js`, `backend/src/controllers/consultationController.js`, `backend/src/controllers/surveyController.js`, `backend/src/controllers/reportController.js` — property/purchase/survey/consultation rules now treat booking as an active state, block sold/archived from ordering, and expose human-readable status labels in property payloads.


## ./backend/src/routes/


## ./backend/src/scripts/


## ./backend/src/services/

- `backend/src/services/propertyService.js`, `backend/src/services/reportService.js` — property queries now surface available/booking/sold rows, and global reports include booking counts.


## ./lib/models/

- `lib/models/property_model.dart`, `lib/models/admin_models.dart` — property models now carry `statusLabel`, and admin reports parse `booking_properties` for the dashboard.


## ./lib/screens/auth/


## ./lib/screens/auth/utils/


## ./lib/screens/auth/widgets/


## ./lib/screens/consultation/

- `lib/screens/consultation/consultation_page.dart`, `lib/screens/consultation/buyer_consultation_requests_page.dart` — consultation flows keep the original mobile bottom navigation layout.


## ./lib/screens/notifications/

- `lib/screens/notifications/notifications_page.dart` — redesigned as an inline cream/brown notification dashboard with a banner permission prompt instead of an automatic push-permission modal.

## ./lib/screens/settings/

- `lib/screens/settings/settings_page.dart` — settings now expose a persisted backend URL editor with a live connectivity check for physical phones.

## ./lib/screens/home/

- `lib/screens/home/home_page.dart`, `lib/screens/home/promo_properti_page.dart` — home categories now show only Rumah/Kos/Ruko in compact equal-width cards, and the promo hero and summary cards render the human-facing property status label instead of the raw backend code.
- `lib/screens/home/home_page.dart` — buyer/mobile keeps the bottom nav, while staff/admin web hides it and relies on the existing menu drawer/button for the same destinations.


## ./lib/screens/like/


## ./lib/screens/property/

- `lib/screens/property/property_detail_page.dart`, `lib/screens/property/property_preferences_page.dart`, `lib/screens/property/property_search_page.dart` — detail and search results now show status labels and disable ordering only for sold/archived properties, preferences now use Rumah/Kos/Ruko categories, and the detail gallery resolves room-specific Flutter assets with deterministic room-slot fallbacks.
- `lib/screens/purchases/purchase_status_page.dart`, `lib/screens/purchases/purchase_detail_page.dart` — purchase status/detail screens now use a softer gradient layout with a polished intro banner, refined spacing, and tappable payment-proof previews without changing the transaction flow.
- `lib/screens/purchases/purchase_detail_page.dart` — the verification section now hides the raw proof URL and uses compact metadata chips plus a cleaner proof preview card.


## ./lib/screens/surveys/


## ./lib/screens/admin/

- `lib/screens/admin/admin_pages.dart` — admin dashboard now shows booking counts and property status dropdowns use the new business labels.


## ./lib/services/

- `lib/services/app_config.dart`, `lib/services/auth_service.dart` — app startup now restores an optional persisted backend URL override before falling back to emulator or LAN defaults, and auth requests still fail fast with timeouts.


## ./lib/widgets/


## ./lib/widgets/home/

- `lib/widgets/home/home_category_item.dart` — home category cards now use a centered three-up cream/brown layout with stronger selected-state styling.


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


## C:/Users/acer/.claude/plans/

- `buat-dan-lakukan-proses-lexical-brooks.md` — Fitur Pembelian Properti — End-to-End Plan (~2681 tok)
- `buat-fitur-permintaan-konsultasi-misty-crayon.md` — Rencana Audit: Daftar Fitur yang Belum Terimplementasi (~1212 tok)
- `gentle-baking-quilt.md` — Purchase Form & Payment Upload Aesthetic Redesign (~4388 tok)
- `kerjakan-notifications-floating-lark.md` — Implementasi Notifications (~1590 tok)
- `kerjakan-todo-bagian-admin-humble-clock.md` — Rencana Implementasi Todo Admin (~1722 tok)
- `ubah-form-pemesanan-properti-playful-avalanche.md` — Migrasi Role Menjadi Enum: staf, admin, pembeli (~1644 tok)

## C:/Users/acer/.claude/projects/d--pui-mobile/memory/

- `feedback_use_rtk_commands.md` (~135 tok)
- `MEMORY.md` (~31 tok)

## C:/Users/charl/.claude/plans/


## backend/

- `schema.sql` — Database schema (~2453 tok)

## backend/migrations/

- `0001_init_users.sql` — SQL: tables: users (~145 tok)
- `0006_create_survey_requests.sql` — SQL: tables: survey_requests (~1466 tok)
- `0007_create_user_property_preferences.sql` — SQL: tables: user_property_preferences (~443 tok)
- `0010_create_property_purchases.sql` — SQL: tables: property_purchases (~446 tok)
- `0011_update_user_roles_to_enum.sql` (~64 tok)
- `0012_create_property_consultation_requests.sql` — SQL: tables: property_consultation_requests (~989 tok)
- `0013_create_notifications.sql` — SQL: tables: notifications (~539 tok)

## backend/src/

- `app.js` — API routes: GET (1 endpoints) (~1005 tok)

## backend/src/config/


## backend/src/controllers/

- `adminUserController.js` — adminUserService: createError, validateUserId, normalizeRole + 4 more (~733 tok)
- `consultationController.js` — consultationService: createError, normalizeStatus, validateConsultationId + 11 more (~1907 tok)
- `notificationController.js` — notificationService: createError, validateNotificationId, normalizeSearch + 6 more (~967 tok)
- `propertyController.js` — API routes: GET (1 endpoints) (~2262 tok)
- `purchaseController.js` — API routes: GET (1 endpoints) (~2450 tok)
- `reportController.js` — reportService: createError, normalizeDate, normalizeStatus + 5 more (~1066 tok)
- `surveyController.js` — surveyService: createError, normalizeStatus, validateSurveyRequestId + 10 more (~1949 tok)

## backend/src/middleware/

- `paymentProofUploadMiddleware.js` — fs: ensureUploadDirectory, fileFilter (~361 tok)

## backend/src/routes/

- `adminPropertyRoutes.js` — API routes: GET, POST, PATCH, DELETE (4 endpoints) (~154 tok)
- `adminUserRoutes.js` — API routes: GET, PATCH, DELETE (3 endpoints) (~133 tok)
- `authRoutes.js` — API routes: POST, GET, PATCH (13 endpoints) (~486 tok)
- `consultationRoutes.js` — API routes: POST, GET, PATCH (5 endpoints) (~230 tok)
- `notificationRoutes.js` — API routes: GET, PATCH, DELETE (4 endpoints) (~153 tok)
- `purchaseRoutes.js` — API routes: POST, GET, PATCH (6 endpoints) (~264 tok)
- `reportRoutes.js` — API routes: GET (4 endpoints) (~154 tok)
- `surveyRoutes.js` — API routes: POST, GET, PATCH (4 endpoints) (~190 tok)

## backend/src/scripts/


## backend/src/services/

- `adminUserService.js` — pool: findUsers, updateUserRole, deleteUser (~324 tok)
- `authService.js` — pool: createError, findUserByEmail, findUserById + 22 more (~3450 tok)
- `consultationService.js` — pool: findConsultationById, findConsultationsByBuyerId, findAllConsultations + 3 more (~858 tok)
- `notificationService.js` — pool: normalizeLimit, normalizeOffset, findNotificationsByUserId + 3 more (~595 tok)
- `propertyService.js` — pool: findAllAvailableProperties, findPropertyBySlug, findPropertyById + 5 more (~1437 tok)
- `purchaseService.js` — pool: findPurchaseById, findPurchasesByBuyerId, findAllPurchases + 5 more (~1181 tok)
- `reportService.js` — pool: buildDateConditions, getSalesReport, getAvailabilityReport, getGlobalReport, getTransactions (~934 tok)
- `surveyService.js` — pool: createSurveyRequest, findSurveyRequestsByBuyerId, findSurveyRequestsForMarketing + 3 more (~1502 tok)

## backend/src/utils/


## lib/

- `main.dart` — Stateless widget: _VerificationRequiredScreen (~3294 tok)

## lib/models/

- `admin_models.dart` — Class: AdminPropertyModel (~1425 tok)
- `consultation_request_model.dart` — Class: ConsultationRequestModel (~786 tok)
- `notification_model.dart` — Class: NotificationModel (~605 tok)
- `purchase_order_model.dart` — Class: PurchaseOrderModel (~1069 tok)
- `survey_request_model.dart` — Class: SurveyRequestModel (~906 tok)

## lib/screens/admin/

- `admin_pages.dart` — Stateful widget: GlobalReportPage (~5380 tok)

## lib/screens/auth/


## lib/screens/auth/utils/


## lib/screens/auth/widgets/


## lib/screens/consultation/

- `buyer_consultation_requests_page.dart` — Stateful widget: BuyerConsultationRequestsPage (~2900 tok)
- `consultation_page.dart` — Stateful widget: ConsultationPage (~3604 tok)
- `manage_consultations_page.dart` — Stateful widget: ManageConsultationsPage (~3619 tok)

## lib/screens/home/

- `home_page.dart` — Stateful widget: HomePage (~23504 tok)

## lib/screens/notifications/

- `notifications_page.dart` — Stateful widget: NotificationsPage (~6285 tok)

## lib/screens/profile/


## lib/screens/property/

- `property_detail_page.dart` — Stateful widget: PropertyDetailPage (~8012 tok)

## lib/screens/purchases/

- `manage_purchases_page.dart` — Stateful widget: ManagePurchasesPage (~5222 tok)
- `purchase_form_page.dart` — Stateful widget: PurchaseFormPage (~4084 tok)
- `purchase_status_page.dart` — Stateful widget: PurchaseStatusPage (~5839 tok)
- `upload_payment_page.dart` — Stateful widget: UploadPaymentPage (~3551 tok)

## lib/screens/purchases/widgets/

- `form_field.dart` — Stateful widget: FormField (~2035 tok)
- `form_section.dart` — Stateful widget: FormSection (~1260 tok)
- `payment_method_selector.dart` — Stateful widget: PaymentMethodSelector (~1114 tok)
- `payment_proof_preview.dart` — Stateful widget: PaymentProofPreview (~2839 tok)
- `price_breakdown.dart` — Stateful widget: PriceBreakdown (~1003 tok)
- `purchase_theme.dart` — Class: PurchaseTheme (~1652 tok)
- `requirements_checker.dart` — Stateful widget: RequirementsChecker (~2674 tok)
- `review_summary_card.dart` — Stateful widget: ReviewSummaryCard (~2725 tok)
- `upload_area.dart` — Stateful widget: UploadArea (~3164 tok)

## lib/screens/surveys/

- `buyer_survey_requests_page.dart` — Stateful widget: BuyerSurveyRequestsPage (~3096 tok)
- `marketing_survey_requests_page.dart` — Stateful widget: MarketingSurveyRequestsPage (~6082 tok)
- `survey_form_page.dart` — Stateful widget: SurveyFormPage (~4152 tok)

## lib/services/

- `admin_property_service.dart` — Class: AdminPropertyService (~798 tok)
- `admin_report_service.dart` — Class: AdminSalesReportResult (~1519 tok)
- `admin_user_service.dart` — Class: AdminUserService (~765 tok)
- `auth_service.dart` — Class: UserRoles (~4117 tok)
- `consultation_service.dart` — Class: ConsultationService (~1543 tok)
- `notification_service.dart` — Class: NotificationService (~1148 tok)
- `purchase_service.dart` — Class: PurchaseService (~1924 tok)

## lib/widgets/

- `bottom_nav_section.dart` — Stateful widget: BottomNavSection (~1883 tok)

## lib/widgets/home/

