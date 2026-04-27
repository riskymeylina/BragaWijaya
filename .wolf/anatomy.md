# anatomy.md

> Auto-maintained by OpenWolf. Last scanned: 2026-04-23T21:38:41.573Z
> Files: 607 tracked | Anatomy hits: 0 | Misses: 0

## ./

- `.flutter-plugins-dependencies` (~2515 tok)
- `.gitignore` — Git ignore rules (~200 tok)
- `.metadata` — This file tracks properties of this Flutter project. (~467 tok)
- `analysis_options.yaml` — This file configures the analyzer, which statically analyzes Dart code to (~414 tok)
- `CLAUDE.md` — Repo-level Claude/OpenWolf guidance plus single-branch multi-agent workflow and skill mapping. (~1200 tok)
- `pubspec.yaml` — Dart/Flutter package manifest (~383 tok)
- `README.md` — Project overview and multi-agent operating guide for backend + Flutter collaboration. (~1200 tok)

## ./backend/migrations/

- `0006_create_survey_requests.sql` — Creates survey_requests table and seeds pending/approved/rejected survey request records. (~2500 tok)

## ./backend/src/controllers/

- `surveyController.js` — Survey HTTP handlers for create/list/process actions with role and status validation. (~4200 tok)

## ./backend/src/routes/

- `surveyRoutes.js` — Express routes for buyer survey requests and marketing approval/rejection flow. (~180 tok)

## ./backend/src/services/

- `surveyService.js` — Survey request queries for buyer lists, marketing queues, property lookup, and status updates. (~2300 tok)

## ./lib/models/

- `survey_request_model.dart` — Survey request response model with buyer/property/status scheduling fields. (~900 tok)

## ./lib/screens/surveys/

- `buyer_survey_requests_page.dart` — Buyer survey request list page with backend-driven status cards and refresh/error states. (~3600 tok)
- `marketing_survey_requests_page.dart` — Marketing survey processing list with backend filters and approve/reject dialogs. (~6200 tok)

## ./lib/screens/home/

- `home_page.dart` — Home page with role tabs, Jelajah property discovery tab, and redesigned Lokasi tab branch history list layout. (~19000 tok)
- `promo_properti_page.dart` — Hero-led promo showcase page with responsive anti-clipping hero spacing, property summary, facility tiles, repositioned detail CTA, and promo grid cards. (~4300 tok)

## ./lib/services/

- `survey_service.dart` — Survey API client for buyer/marketing list, create, and approve/reject actions. (~2200 tok)

## ./lib/widgets/home/

- `home_cards.dart` — Presentational home cards for branches, promo, property grid, and property states. (~2100 tok)
- `home_category_item.dart` — Home category chip/card widget with selected/unselected styling. (~650 tok)
- `home_menu_widgets.dart` — Reusable home tab placeholder, profile menu card, and drawer menu item widgets. (~1500 tok)
- `home_models.dart` — Shared home-only view models for profile sections, categories, and office branches. (~350 tok)

## .claude/

- `.gitignore` — Git ignore rules (~9 tok)
- `settings.json` (~441 tok)
- `settings.local.json` (~270 tok)

## .claude/agents/

- `puimey-backend-agent.md` (~353 tok)
- `puimey-frontend-agent.md` (~319 tok)
- `puimey-git-integration-agent.md` (~272 tok)
- `puimey-orchestrator.md` (~340 tok)
- `puimey-security-agent.md` (~295 tok)

## .claude/rules/

- `openwolf.md` (~459 tok)

## .claude/worktrees/agent-a1fd7251/

- `.flutter-plugins-dependencies` (~1854 tok)
- `.gitignore` — Git ignore rules (~200 tok)
- `.metadata` — This file tracks properties of this Flutter project. (~467 tok)
- `analysis_options.yaml` — This file configures the analyzer, which statically analyzes Dart code to (~414 tok)
- `pubspec.yaml` — Dart/Flutter package manifest (~349 tok)
- `README.md` — Project documentation (~142 tok)

## .claude/worktrees/agent-a1fd7251/.claude/

- `settings.local.json` (~116 tok)

## .claude/worktrees/agent-a1fd7251/.dart_tool/

- `package_config.json` (~4172 tok)
- `package_graph.json` (~3428 tok)
- `version` (~2 tok)

## .claude/worktrees/agent-a1fd7251/.dart_tool/dartpad/

- `web_plugin_registrant.dart` — Flutter web plugin registrant file. (~178 tok)

## .claude/worktrees/agent-a1fd7251/.dart_tool/extension_discovery/

- `vs_code.json` (~24 tok)

## .claude/worktrees/agent-a1fd7251/android/

- `.gitignore` — Git ignore rules (~72 tok)
- `build.gradle.kts` — Gradle Kotlin build configuration (~150 tok)
- `gradle.properties` (~46 tok)
- `local.properties` (~21 tok)
- `settings.gradle.kts` — Gradle Kotlin settings (~213 tok)

## .claude/worktrees/agent-a1fd7251/android/.gradle/8.12/

- `gc.properties` (~0 tok)

## .claude/worktrees/agent-a1fd7251/android/.gradle/buildOutputCleanup/

- `cache.properties` — Wed Apr 01 21:33:33 WIB 2026 (~14 tok)

## .claude/worktrees/agent-a1fd7251/android/.gradle/vcs-1/

- `gc.properties` (~0 tok)

## .claude/worktrees/agent-a1fd7251/android/app/

- `build.gradle.kts` — Gradle Kotlin build configuration (~381 tok)

## .claude/worktrees/agent-a1fd7251/android/app/src/debug/

- `AndroidManifest.xml` (~110 tok)

## .claude/worktrees/agent-a1fd7251/android/app/src/main/

- `AndroidManifest.xml` (~640 tok)

## .claude/worktrees/agent-a1fd7251/android/app/src/main/java/io/flutter/plugins/

- `GeneratedPluginRegistrant.java` — Generated file. Do not edit. (~527 tok)

## .claude/worktrees/agent-a1fd7251/android/app/src/main/kotlin/com/example/mobile/

- `MainActivity.kt` — Declares MainActivity (~34 tok)

## .claude/worktrees/agent-a1fd7251/android/app/src/main/res/drawable-v21/

- `launch_background.xml` (~129 tok)

## .claude/worktrees/agent-a1fd7251/android/app/src/main/res/drawable/

- `launch_background.xml` (~128 tok)

## .claude/worktrees/agent-a1fd7251/android/app/src/main/res/values-night/

- `styles.xml` (~290 tok)

## .claude/worktrees/agent-a1fd7251/android/app/src/main/res/values/

- `styles.xml` (~290 tok)

## .claude/worktrees/agent-a1fd7251/android/app/src/profile/

- `AndroidManifest.xml` (~110 tok)

## .claude/worktrees/agent-a1fd7251/android/gradle/wrapper/

- `gradle-wrapper.properties` (~55 tok)

## .claude/worktrees/agent-a1fd7251/ios/

- `.gitignore` — Git ignore rules (~161 tok)

## .claude/worktrees/agent-a1fd7251/ios/Flutter/

- `AppFrameworkInfo.plist` (~214 tok)
- `Debug.xcconfig` — include "Generated.xcconfig" (~9 tok)
- `flutter_export_environment.sh` — This is a generated file; do not edit or check into version control. (~152 tok)
- `Generated.xcconfig` — This is a generated file; do not edit or check into version control. (~134 tok)
- `Release.xcconfig` — include "Generated.xcconfig" (~9 tok)

## .claude/worktrees/agent-a1fd7251/ios/Flutter/ephemeral/

- `flutter_lldb_helper.py` — handle_new_rx_page (~365 tok)
- `flutter_lldbinit` (~29 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner.xcodeproj/

- `project.pbxproj` — !$*UTF8*$! (~6469 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner.xcodeproj/project.xcworkspace/

- `contents.xcworkspacedata` (~38 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)
- `WorkspaceSettings.xcsettings` (~63 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner.xcodeproj/xcshareddata/xcschemes/

- `Runner.xcscheme` (~1050 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner.xcworkspace/

- `contents.xcworkspacedata` (~43 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)
- `WorkspaceSettings.xcsettings` (~63 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner/

- `AppDelegate.swift` — AppDelegate: application (~108 tok)
- `GeneratedPluginRegistrant.h` — clang-format off (~108 tok)
- `GeneratedPluginRegistrant.m` — clang-format off (~315 tok)
- `Info.plist` (~562 tok)
- `Runner-Bridging-Header.h` — import "GeneratedPluginRegistrant.h" (~12 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner/Assets.xcassets/AppIcon.appiconset/

- `Contents.json` (~755 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner/Assets.xcassets/LaunchImage.imageset/

- `Contents.json` (~119 tok)
- `README.md` — Project documentation (~85 tok)

## .claude/worktrees/agent-a1fd7251/ios/Runner/Base.lproj/

- `LaunchScreen.storyboard` (~644 tok)
- `Main.storyboard` (~435 tok)

## .claude/worktrees/agent-a1fd7251/ios/RunnerTests/

- `RunnerTests.swift` — RunnerTests: testExample (~80 tok)

## .claude/worktrees/agent-a1fd7251/lib/

- `main.dart` — Stateless widget: MyApp (~472 tok)

## .claude/worktrees/agent-a1fd7251/lib/screens/auth/

- `forgot_password_screen.dart` — lib/auth/forgot_password_screen.dart (~2352 tok)
- `login_screen.dart` — lib/screens/login_screen.dart (~3836 tok)
- `register_screen.dart` — lib/screens/auth/register_screen.dart (~3297 tok)
- `reset_password_screen.dart` — lib/auth/reset_password_screen.dart (~1856 tok)
- `verify_code_screen.dart` — lib/auth/verify_code_screen.dart (~1898 tok)

## .claude/worktrees/agent-a1fd7251/lib/screens/home/

- `home_page.dart` — Stateful widget: HomePage (~18917 tok)
- `promo_properti_page.dart` — Stateless widget: PromoPropertiPage (~1239 tok)

## .claude/worktrees/agent-a1fd7251/lib/screens/notifications/

- `notifications_page.dart` — lib/models/notification_page.dart (~3647 tok)

## .claude/worktrees/agent-a1fd7251/lib/screens/onboarding/

- `onboarding_screen.dart` — lib/screens/onboarding/onboarding_screen.dart (~1574 tok)

## .claude/worktrees/agent-a1fd7251/lib/screens/splash/

- `splash_screen.dart` — Stateful widget: SplashScreen (~1886 tok)

## .claude/worktrees/agent-a1fd7251/lib/services/

- `auth_service.dart` — UserRoles: normalize, label, _extractNameFromEmail, _inferRoleFromEmail (~999 tok)

## .claude/worktrees/agent-a1fd7251/lib/widgets/

- `bottom_nav_section.dart` — Stateless widget: BottomNavSection (~1172 tok)

## .claude/worktrees/agent-a1fd7251/linux/

- `.gitignore` — Git ignore rules (~6 tok)
- `CMakeLists.txt` — CMake build configuration (~1220 tok)

## .claude/worktrees/agent-a1fd7251/linux/flutter/

- `CMakeLists.txt` — CMake build configuration (~726 tok)
- `generated_plugin_registrant.cc` — clang-format off (~191 tok)
- `generated_plugin_registrant.h` — clang-format off (~87 tok)
- `generated_plugins.cmake` (~209 tok)

## .claude/worktrees/agent-a1fd7251/linux/runner/

- `CMakeLists.txt` — CMake build configuration (~250 tok)
- `main.cc` — include "my_application.h" (~50 tok)
- `my_application.cc` — include "my_application.h" (~1464 tok)
- `my_application.h` — my_application_new: (~116 tok)

## .claude/worktrees/agent-a1fd7251/macos/

- `.gitignore` — Git ignore rules (~26 tok)

## .claude/worktrees/agent-a1fd7251/macos/Flutter/

- `Flutter-Debug.xcconfig` — include "ephemeral/Flutter-Generated.xcconfig" (~14 tok)
- `Flutter-Release.xcconfig` — include "ephemeral/Flutter-Generated.xcconfig" (~14 tok)
- `GeneratedPluginRegistrant.swift` (~130 tok)

## .claude/worktrees/agent-a1fd7251/macos/Flutter/ephemeral/

- `flutter_export_environment.sh` — This is a generated file; do not edit or check into version control. (~141 tok)
- `Flutter-Generated.xcconfig` — This is a generated file; do not edit or check into version control. (~105 tok)

## .claude/worktrees/agent-a1fd7251/macos/Runner.xcodeproj/

- `project.pbxproj` — !$*UTF8*$! (~7211 tok)

## .claude/worktrees/agent-a1fd7251/macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)

## .claude/worktrees/agent-a1fd7251/macos/Runner.xcodeproj/xcshareddata/xcschemes/

- `Runner.xcscheme` (~1009 tok)

## .claude/worktrees/agent-a1fd7251/macos/Runner.xcworkspace/

- `contents.xcworkspacedata` (~43 tok)

## .claude/worktrees/agent-a1fd7251/macos/Runner.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)

## .claude/worktrees/agent-a1fd7251/macos/Runner/

- `AppDelegate.swift` — AppDelegate: applicationShouldTerminateAfterLastWindowClosed, applicationSupportsSecureRestorableState (~87 tok)
- `DebugProfile.entitlements` (~96 tok)
- `Info.plist` (~292 tok)
- `MainFlutterWindow.swift` — MainFlutterWindow: awakeFromNib (~108 tok)
- `Release.entitlements` (~67 tok)

## .claude/worktrees/agent-a1fd7251/macos/Runner/Assets.xcassets/AppIcon.appiconset/

- `Contents.json` (~389 tok)

## .claude/worktrees/agent-a1fd7251/macos/Runner/Base.lproj/

- `MainMenu.xib` (~6418 tok)

## .claude/worktrees/agent-a1fd7251/macos/Runner/Configs/

- `AppInfo.xcconfig` — Application-level settings for the Runner target. (~164 tok)
- `Debug.xcconfig` — include "../../Flutter/Flutter-Debug.xcconfig" (~22 tok)
- `Release.xcconfig` — include "../../Flutter/Flutter-Release.xcconfig" (~22 tok)
- `Warnings.xcconfig` (~159 tok)

## .claude/worktrees/agent-a1fd7251/macos/RunnerTests/

- `RunnerTests.swift` — RunnerTests: testExample (~81 tok)

## .claude/worktrees/agent-a1fd7251/test/

- `widget_test.dart` — This is a basic Flutter widget test. (~290 tok)

## .claude/worktrees/agent-a1fd7251/web/

- `index.html` — mobile (~333 tok)
- `manifest.json` (~270 tok)

## .claude/worktrees/agent-a1fd7251/windows/

- `.gitignore` — Git ignore rules (~83 tok)
- `CMakeLists.txt` — CMake build configuration (~1064 tok)

## .claude/worktrees/agent-a1fd7251/windows/flutter/

- `CMakeLists.txt` — CMake build configuration (~963 tok)
- `generated_plugin_registrant.cc` — clang-format off (~172 tok)
- `generated_plugin_registrant.h` — clang-format off (~87 tok)
- `generated_plugins.cmake` (~217 tok)

## .claude/worktrees/agent-a1fd7251/windows/runner/

- `CMakeLists.txt` — CMake build configuration (~459 tok)
- `flutter_window.cpp` — include "flutter_window.h" (~627 tok)
- `flutter_window.h` — ifndef RUNNER_FLUTTER_WINDOW_H_ (~275 tok)
- `main.cpp` — include <flutter/dart_project.h> (~372 tok)
- `resource.h` — {{NO_DEPENDENCIES}} (~128 tok)
- `runner.exe.manifest` (~165 tok)
- `Runner.rc` — Microsoft Visual C++ generated resource script. (~838 tok)
- `utils.cpp` — include "utils.h" (~532 tok)
- `utils.h` — ifndef RUNNER_UTILS_H_ (~198 tok)
- `win32_window.cpp` — include "win32_window.h" (~2521 tok)
- `win32_window.h` — ifndef RUNNER_WIN32_WINDOW_H_ (~1036 tok)

## .claude/worktrees/agent-a7cda9fb/

- `.flutter-plugins-dependencies` (~1854 tok)
- `.gitignore` — Git ignore rules (~200 tok)
- `.metadata` — This file tracks properties of this Flutter project. (~467 tok)
- `analysis_options.yaml` — This file configures the analyzer, which statically analyzes Dart code to (~414 tok)
- `pubspec.yaml` — Dart/Flutter package manifest (~349 tok)
- `README.md` — Project documentation (~142 tok)

## .claude/worktrees/agent-a7cda9fb/.claude/

- `settings.local.json` (~21 tok)

## .claude/worktrees/agent-a7cda9fb/.dart_tool/

- `package_config.json` (~4172 tok)
- `package_graph.json` (~3428 tok)
- `version` (~2 tok)

## .claude/worktrees/agent-a7cda9fb/.dart_tool/dartpad/

- `web_plugin_registrant.dart` — Flutter web plugin registrant file. (~178 tok)

## .claude/worktrees/agent-a7cda9fb/.dart_tool/extension_discovery/

- `vs_code.json` (~24 tok)

## .claude/worktrees/agent-a7cda9fb/android/

- `.gitignore` — Git ignore rules (~72 tok)
- `build.gradle.kts` — Gradle Kotlin build configuration (~150 tok)
- `gradle.properties` (~46 tok)
- `local.properties` (~21 tok)
- `settings.gradle.kts` — Gradle Kotlin settings (~213 tok)

## .claude/worktrees/agent-a7cda9fb/android/.gradle/8.12/

- `gc.properties` (~0 tok)

## .claude/worktrees/agent-a7cda9fb/android/.gradle/buildOutputCleanup/

- `cache.properties` — Wed Apr 01 21:33:36 WIB 2026 (~14 tok)

## .claude/worktrees/agent-a7cda9fb/android/.gradle/vcs-1/

- `gc.properties` (~0 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/

- `build.gradle.kts` — Gradle Kotlin build configuration (~381 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/src/debug/

- `AndroidManifest.xml` (~110 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/src/main/

- `AndroidManifest.xml` (~640 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/src/main/java/io/flutter/plugins/

- `GeneratedPluginRegistrant.java` — Generated file. Do not edit. (~527 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/src/main/kotlin/com/example/mobile/

- `MainActivity.kt` — Declares MainActivity (~34 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/src/main/res/drawable-v21/

- `launch_background.xml` (~129 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/src/main/res/drawable/

- `launch_background.xml` (~128 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/src/main/res/values-night/

- `styles.xml` (~290 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/src/main/res/values/

- `styles.xml` (~290 tok)

## .claude/worktrees/agent-a7cda9fb/android/app/src/profile/

- `AndroidManifest.xml` (~110 tok)

## .claude/worktrees/agent-a7cda9fb/android/gradle/wrapper/

- `gradle-wrapper.properties` (~55 tok)

## .claude/worktrees/agent-a7cda9fb/ios/

- `.gitignore` — Git ignore rules (~161 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Flutter/

- `AppFrameworkInfo.plist` (~214 tok)
- `Debug.xcconfig` — include "Generated.xcconfig" (~9 tok)
- `flutter_export_environment.sh` — This is a generated file; do not edit or check into version control. (~152 tok)
- `Generated.xcconfig` — This is a generated file; do not edit or check into version control. (~134 tok)
- `Release.xcconfig` — include "Generated.xcconfig" (~9 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Flutter/ephemeral/

- `flutter_lldb_helper.py` — handle_new_rx_page (~365 tok)
- `flutter_lldbinit` (~29 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcodeproj/

- `project.pbxproj` — !$*UTF8*$! (~6469 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcodeproj/project.xcworkspace/

- `contents.xcworkspacedata` (~38 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)
- `WorkspaceSettings.xcsettings` (~63 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcodeproj/xcshareddata/xcschemes/

- `Runner.xcscheme` (~1050 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcworkspace/

- `contents.xcworkspacedata` (~43 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)
- `WorkspaceSettings.xcsettings` (~63 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner/

- `AppDelegate.swift` — AppDelegate: application (~108 tok)
- `GeneratedPluginRegistrant.h` — clang-format off (~108 tok)
- `GeneratedPluginRegistrant.m` — clang-format off (~315 tok)
- `Info.plist` (~562 tok)
- `Runner-Bridging-Header.h` — import "GeneratedPluginRegistrant.h" (~12 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner/Assets.xcassets/AppIcon.appiconset/

- `Contents.json` (~755 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner/Assets.xcassets/LaunchImage.imageset/

- `Contents.json` (~119 tok)
- `README.md` — Project documentation (~85 tok)

## .claude/worktrees/agent-a7cda9fb/ios/Runner/Base.lproj/

- `LaunchScreen.storyboard` (~644 tok)
- `Main.storyboard` (~435 tok)

## .claude/worktrees/agent-a7cda9fb/ios/RunnerTests/

- `RunnerTests.swift` — RunnerTests: testExample (~80 tok)

## .claude/worktrees/agent-a7cda9fb/lib/

- `main.dart` — Stateless widget: MyApp (~472 tok)

## .claude/worktrees/agent-a7cda9fb/lib/screens/auth/

- `forgot_password_screen.dart` — lib/auth/forgot_password_screen.dart (~2352 tok)
- `login_screen.dart` — lib/screens/login_screen.dart (~3836 tok)
- `register_screen.dart` — lib/screens/auth/register_screen.dart (~3297 tok)
- `reset_password_screen.dart` — lib/auth/reset_password_screen.dart (~1856 tok)
- `verify_code_screen.dart` — lib/auth/verify_code_screen.dart (~1898 tok)

## .claude/worktrees/agent-a7cda9fb/lib/screens/home/

- `home_page.dart` — Stateful widget: HomePage (~18917 tok)
- `promo_properti_page.dart` — Stateless widget: PromoPropertiPage (~1239 tok)

## .claude/worktrees/agent-a7cda9fb/lib/screens/notifications/

- `notifications_page.dart` — lib/models/notification_page.dart (~3647 tok)

## .claude/worktrees/agent-a7cda9fb/lib/screens/onboarding/

- `onboarding_screen.dart` — lib/screens/onboarding/onboarding_screen.dart (~1574 tok)

## .claude/worktrees/agent-a7cda9fb/lib/screens/splash/

- `splash_screen.dart` — Stateful widget: SplashScreen (~1886 tok)

## .claude/worktrees/agent-a7cda9fb/lib/services/

- `auth_service.dart` — UserRoles: normalize, label, _extractNameFromEmail, _inferRoleFromEmail (~999 tok)

## .claude/worktrees/agent-a7cda9fb/lib/widgets/

- `bottom_nav_section.dart` — Stateless widget: BottomNavSection (~1172 tok)

## .claude/worktrees/agent-a7cda9fb/linux/

- `.gitignore` — Git ignore rules (~6 tok)
- `CMakeLists.txt` — CMake build configuration (~1220 tok)

## .claude/worktrees/agent-a7cda9fb/linux/flutter/

- `CMakeLists.txt` — CMake build configuration (~726 tok)
- `generated_plugin_registrant.cc` — clang-format off (~191 tok)
- `generated_plugin_registrant.h` — clang-format off (~87 tok)
- `generated_plugins.cmake` (~209 tok)

## .claude/worktrees/agent-a7cda9fb/linux/runner/

- `CMakeLists.txt` — CMake build configuration (~250 tok)
- `main.cc` — include "my_application.h" (~50 tok)
- `my_application.cc` — include "my_application.h" (~1464 tok)
- `my_application.h` — my_application_new: (~116 tok)

## .claude/worktrees/agent-a7cda9fb/macos/

- `.gitignore` — Git ignore rules (~26 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Flutter/

- `Flutter-Debug.xcconfig` — include "ephemeral/Flutter-Generated.xcconfig" (~14 tok)
- `Flutter-Release.xcconfig` — include "ephemeral/Flutter-Generated.xcconfig" (~14 tok)
- `GeneratedPluginRegistrant.swift` (~130 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Flutter/ephemeral/

- `flutter_export_environment.sh` — This is a generated file; do not edit or check into version control. (~141 tok)
- `Flutter-Generated.xcconfig` — This is a generated file; do not edit or check into version control. (~105 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcodeproj/

- `project.pbxproj` — !$*UTF8*$! (~7211 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcodeproj/xcshareddata/xcschemes/

- `Runner.xcscheme` (~1009 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcworkspace/

- `contents.xcworkspacedata` (~43 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Runner.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Runner/

- `AppDelegate.swift` — AppDelegate: applicationShouldTerminateAfterLastWindowClosed, applicationSupportsSecureRestorableState (~87 tok)
- `DebugProfile.entitlements` (~96 tok)
- `Info.plist` (~292 tok)
- `MainFlutterWindow.swift` — MainFlutterWindow: awakeFromNib (~108 tok)
- `Release.entitlements` (~67 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Runner/Assets.xcassets/AppIcon.appiconset/

- `Contents.json` (~389 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Runner/Base.lproj/

- `MainMenu.xib` (~6418 tok)

## .claude/worktrees/agent-a7cda9fb/macos/Runner/Configs/

- `AppInfo.xcconfig` — Application-level settings for the Runner target. (~164 tok)
- `Debug.xcconfig` — include "../../Flutter/Flutter-Debug.xcconfig" (~22 tok)
- `Release.xcconfig` — include "../../Flutter/Flutter-Release.xcconfig" (~22 tok)
- `Warnings.xcconfig` (~159 tok)

## .claude/worktrees/agent-a7cda9fb/macos/RunnerTests/

- `RunnerTests.swift` — RunnerTests: testExample (~81 tok)

## .claude/worktrees/agent-a7cda9fb/test/

- `widget_test.dart` — This is a basic Flutter widget test. (~290 tok)

## .claude/worktrees/agent-a7cda9fb/web/

- `index.html` — mobile (~333 tok)
- `manifest.json` (~270 tok)

## .claude/worktrees/agent-a7cda9fb/windows/

- `.gitignore` — Git ignore rules (~83 tok)
- `CMakeLists.txt` — CMake build configuration (~1064 tok)

## .claude/worktrees/agent-a7cda9fb/windows/flutter/

- `CMakeLists.txt` — CMake build configuration (~963 tok)
- `generated_plugin_registrant.cc` — clang-format off (~172 tok)
- `generated_plugin_registrant.h` — clang-format off (~87 tok)
- `generated_plugins.cmake` (~217 tok)

## .claude/worktrees/agent-a7cda9fb/windows/runner/

- `CMakeLists.txt` — CMake build configuration (~459 tok)
- `flutter_window.cpp` — include "flutter_window.h" (~627 tok)
- `flutter_window.h` — ifndef RUNNER_FLUTTER_WINDOW_H_ (~275 tok)
- `main.cpp` — include <flutter/dart_project.h> (~372 tok)
- `resource.h` — {{NO_DEPENDENCIES}} (~128 tok)
- `runner.exe.manifest` (~165 tok)
- `Runner.rc` — Microsoft Visual C++ generated resource script. (~838 tok)
- `utils.cpp` — include "utils.h" (~532 tok)
- `utils.h` — ifndef RUNNER_UTILS_H_ (~198 tok)
- `win32_window.cpp` — include "win32_window.h" (~2521 tok)
- `win32_window.h` — ifndef RUNNER_WIN32_WINDOW_H_ (~1036 tok)

## .claude/worktrees/agent-ab05c0df/

- `.flutter-plugins-dependencies` (~1854 tok)
- `.gitignore` — Git ignore rules (~200 tok)
- `.metadata` — This file tracks properties of this Flutter project. (~467 tok)
- `analysis_options.yaml` — This file configures the analyzer, which statically analyzes Dart code to (~414 tok)
- `pubspec.yaml` — Dart/Flutter package manifest (~349 tok)
- `README.md` — Project documentation (~142 tok)

## .claude/worktrees/agent-ab05c0df/.claude/

- `settings.local.json` (~123 tok)

## .claude/worktrees/agent-ab05c0df/.dart_tool/

- `package_config.json` (~4172 tok)
- `package_graph.json` (~3428 tok)
- `version` (~2 tok)

## .claude/worktrees/agent-ab05c0df/.dart_tool/dartpad/

- `web_plugin_registrant.dart` — Flutter web plugin registrant file. (~178 tok)

## .claude/worktrees/agent-ab05c0df/.dart_tool/extension_discovery/

- `vs_code.json` (~24 tok)

## .claude/worktrees/agent-ab05c0df/android/

- `.gitignore` — Git ignore rules (~72 tok)
- `build.gradle.kts` — Gradle Kotlin build configuration (~150 tok)
- `gradle.properties` (~46 tok)
- `local.properties` (~21 tok)
- `settings.gradle.kts` — Gradle Kotlin settings (~213 tok)

## .claude/worktrees/agent-ab05c0df/android/.gradle/8.12/

- `gc.properties` (~0 tok)

## .claude/worktrees/agent-ab05c0df/android/.gradle/buildOutputCleanup/

- `cache.properties` — Wed Apr 01 21:33:36 WIB 2026 (~14 tok)

## .claude/worktrees/agent-ab05c0df/android/.gradle/vcs-1/

- `gc.properties` (~0 tok)

## .claude/worktrees/agent-ab05c0df/android/app/

- `build.gradle.kts` — Gradle Kotlin build configuration (~381 tok)

## .claude/worktrees/agent-ab05c0df/android/app/src/debug/

- `AndroidManifest.xml` (~110 tok)

## .claude/worktrees/agent-ab05c0df/android/app/src/main/

- `AndroidManifest.xml` (~640 tok)

## .claude/worktrees/agent-ab05c0df/android/app/src/main/java/io/flutter/plugins/

- `GeneratedPluginRegistrant.java` — Generated file. Do not edit. (~527 tok)

## .claude/worktrees/agent-ab05c0df/android/app/src/main/kotlin/com/example/mobile/

- `MainActivity.kt` — Declares MainActivity (~34 tok)

## .claude/worktrees/agent-ab05c0df/android/app/src/main/res/drawable-v21/

- `launch_background.xml` (~129 tok)

## .claude/worktrees/agent-ab05c0df/android/app/src/main/res/drawable/

- `launch_background.xml` (~128 tok)

## .claude/worktrees/agent-ab05c0df/android/app/src/main/res/values-night/

- `styles.xml` (~290 tok)

## .claude/worktrees/agent-ab05c0df/android/app/src/main/res/values/

- `styles.xml` (~290 tok)

## .claude/worktrees/agent-ab05c0df/android/app/src/profile/

- `AndroidManifest.xml` (~110 tok)

## .claude/worktrees/agent-ab05c0df/android/gradle/wrapper/

- `gradle-wrapper.properties` (~55 tok)

## .claude/worktrees/agent-ab05c0df/ios/

- `.gitignore` — Git ignore rules (~161 tok)

## .claude/worktrees/agent-ab05c0df/ios/Flutter/

- `AppFrameworkInfo.plist` (~214 tok)
- `Debug.xcconfig` — include "Generated.xcconfig" (~9 tok)
- `flutter_export_environment.sh` — This is a generated file; do not edit or check into version control. (~152 tok)
- `Generated.xcconfig` — This is a generated file; do not edit or check into version control. (~134 tok)
- `Release.xcconfig` — include "Generated.xcconfig" (~9 tok)

## .claude/worktrees/agent-ab05c0df/ios/Flutter/ephemeral/

- `flutter_lldb_helper.py` — handle_new_rx_page (~365 tok)
- `flutter_lldbinit` (~29 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner.xcodeproj/

- `project.pbxproj` — !$*UTF8*$! (~6469 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner.xcodeproj/project.xcworkspace/

- `contents.xcworkspacedata` (~38 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)
- `WorkspaceSettings.xcsettings` (~63 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner.xcodeproj/xcshareddata/xcschemes/

- `Runner.xcscheme` (~1050 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner.xcworkspace/

- `contents.xcworkspacedata` (~43 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)
- `WorkspaceSettings.xcsettings` (~63 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner/

- `AppDelegate.swift` — AppDelegate: application (~108 tok)
- `GeneratedPluginRegistrant.h` — clang-format off (~108 tok)
- `GeneratedPluginRegistrant.m` — clang-format off (~315 tok)
- `Info.plist` (~562 tok)
- `Runner-Bridging-Header.h` — import "GeneratedPluginRegistrant.h" (~12 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner/Assets.xcassets/AppIcon.appiconset/

- `Contents.json` (~755 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner/Assets.xcassets/LaunchImage.imageset/

- `Contents.json` (~119 tok)
- `README.md` — Project documentation (~85 tok)

## .claude/worktrees/agent-ab05c0df/ios/Runner/Base.lproj/

- `LaunchScreen.storyboard` (~644 tok)
- `Main.storyboard` (~435 tok)

## .claude/worktrees/agent-ab05c0df/ios/RunnerTests/

- `RunnerTests.swift` — RunnerTests: testExample (~80 tok)

## .claude/worktrees/agent-ab05c0df/lib/

- `main.dart` — Stateless widget: MyApp (~472 tok)

## .claude/worktrees/agent-ab05c0df/lib/screens/auth/

- `forgot_password_screen.dart` — lib/auth/forgot_password_screen.dart (~2352 tok)
- `login_screen.dart` — lib/screens/login_screen.dart (~3836 tok)
- `register_screen.dart` — lib/screens/auth/register_screen.dart (~3297 tok)
- `reset_password_screen.dart` — lib/auth/reset_password_screen.dart (~1856 tok)
- `verify_code_screen.dart` — lib/auth/verify_code_screen.dart (~1898 tok)

## .claude/worktrees/agent-ab05c0df/lib/screens/home/

- `home_page.dart` — Stateful widget: HomePage (~18917 tok)
- `promo_properti_page.dart` — Stateless widget: PromoPropertiPage (~1239 tok)

## .claude/worktrees/agent-ab05c0df/lib/screens/notifications/

- `notifications_page.dart` — lib/models/notification_page.dart (~3647 tok)

## .claude/worktrees/agent-ab05c0df/lib/screens/onboarding/

- `onboarding_screen.dart` — lib/screens/onboarding/onboarding_screen.dart (~1574 tok)

## .claude/worktrees/agent-ab05c0df/lib/screens/splash/

- `splash_screen.dart` — Stateful widget: SplashScreen (~1886 tok)

## .claude/worktrees/agent-ab05c0df/lib/services/

- `auth_service.dart` — UserRoles: normalize, label, _extractNameFromEmail, _inferRoleFromEmail (~999 tok)

## .claude/worktrees/agent-ab05c0df/lib/widgets/

- `bottom_nav_section.dart` — Stateless widget: BottomNavSection (~1172 tok)

## .claude/worktrees/agent-ab05c0df/linux/

- `.gitignore` — Git ignore rules (~6 tok)
- `CMakeLists.txt` — CMake build configuration (~1220 tok)

## .claude/worktrees/agent-ab05c0df/linux/flutter/

- `CMakeLists.txt` — CMake build configuration (~726 tok)
- `generated_plugin_registrant.cc` — clang-format off (~191 tok)
- `generated_plugin_registrant.h` — clang-format off (~87 tok)
- `generated_plugins.cmake` (~209 tok)

## .claude/worktrees/agent-ab05c0df/linux/runner/

- `CMakeLists.txt` — CMake build configuration (~250 tok)
- `main.cc` — include "my_application.h" (~50 tok)
- `my_application.cc` — include "my_application.h" (~1464 tok)
- `my_application.h` — my_application_new: (~116 tok)

## .claude/worktrees/agent-ab05c0df/macos/

- `.gitignore` — Git ignore rules (~26 tok)

## .claude/worktrees/agent-ab05c0df/macos/Flutter/

- `Flutter-Debug.xcconfig` — include "ephemeral/Flutter-Generated.xcconfig" (~14 tok)
- `Flutter-Release.xcconfig` — include "ephemeral/Flutter-Generated.xcconfig" (~14 tok)
- `GeneratedPluginRegistrant.swift` (~130 tok)

## .claude/worktrees/agent-ab05c0df/macos/Flutter/ephemeral/

- `flutter_export_environment.sh` — This is a generated file; do not edit or check into version control. (~141 tok)
- `Flutter-Generated.xcconfig` — This is a generated file; do not edit or check into version control. (~105 tok)

## .claude/worktrees/agent-ab05c0df/macos/Runner.xcodeproj/

- `project.pbxproj` — !$*UTF8*$! (~7211 tok)

## .claude/worktrees/agent-ab05c0df/macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)

## .claude/worktrees/agent-ab05c0df/macos/Runner.xcodeproj/xcshareddata/xcschemes/

- `Runner.xcscheme` (~1009 tok)

## .claude/worktrees/agent-ab05c0df/macos/Runner.xcworkspace/

- `contents.xcworkspacedata` (~43 tok)

## .claude/worktrees/agent-ab05c0df/macos/Runner.xcworkspace/xcshareddata/

- `IDEWorkspaceChecks.plist` (~66 tok)

## .claude/worktrees/agent-ab05c0df/macos/Runner/

- `AppDelegate.swift` — AppDelegate: applicationShouldTerminateAfterLastWindowClosed, applicationSupportsSecureRestorableState (~87 tok)
- `DebugProfile.entitlements` (~96 tok)
- `Info.plist` (~292 tok)
- `MainFlutterWindow.swift` — MainFlutterWindow: awakeFromNib (~108 tok)
- `Release.entitlements` (~67 tok)

## .claude/worktrees/agent-ab05c0df/macos/Runner/Assets.xcassets/AppIcon.appiconset/

- `Contents.json` (~389 tok)

## .claude/worktrees/agent-ab05c0df/macos/Runner/Base.lproj/

- `MainMenu.xib` (~6418 tok)

## .claude/worktrees/agent-ab05c0df/macos/Runner/Configs/

- `AppInfo.xcconfig` — Application-level settings for the Runner target. (~164 tok)
- `Debug.xcconfig` — include "../../Flutter/Flutter-Debug.xcconfig" (~22 tok)
- `Release.xcconfig` — include "../../Flutter/Flutter-Release.xcconfig" (~22 tok)
- `Warnings.xcconfig` (~159 tok)

## .claude/worktrees/agent-ab05c0df/macos/RunnerTests/

- `RunnerTests.swift` — RunnerTests: testExample (~81 tok)

## .claude/worktrees/agent-ab05c0df/test/

- `widget_test.dart` — This is a basic Flutter widget test. (~290 tok)

## .claude/worktrees/agent-ab05c0df/web/

- `index.html` — mobile (~333 tok)
- `manifest.json` (~270 tok)

## .claude/worktrees/agent-ab05c0df/windows/

- `.gitignore` — Git ignore rules (~83 tok)
- `CMakeLists.txt` — CMake build configuration (~1064 tok)

## .claude/worktrees/agent-ab05c0df/windows/flutter/

- `CMakeLists.txt` — CMake build configuration (~963 tok)
- `generated_plugin_registrant.cc` — clang-format off (~172 tok)
- `generated_plugin_registrant.h` — clang-format off (~87 tok)
- `generated_plugins.cmake` (~217 tok)

## .claude/worktrees/agent-ab05c0df/windows/runner/

- `CMakeLists.txt` — CMake build configuration (~459 tok)
- `flutter_window.cpp` — include "flutter_window.h" (~627 tok)
- `flutter_window.h` — ifndef RUNNER_FLUTTER_WINDOW_H_ (~275 tok)
- `main.cpp` — include <flutter/dart_project.h> (~372 tok)
- `resource.h` — {{NO_DEPENDENCIES}} (~128 tok)
- `runner.exe.manifest` (~165 tok)
- `Runner.rc` — Microsoft Visual C++ generated resource script. (~838 tok)
- `utils.cpp` — include "utils.h" (~532 tok)
- `utils.h` — ifndef RUNNER_UTILS_H_ (~198 tok)
- `win32_window.cpp` — include "win32_window.h" (~2521 tok)
- `win32_window.h` — ifndef RUNNER_WIN32_WINDOW_H_ (~1036 tok)

## .dart_tool/

- `package_config.json` (~5050 tok)
- `package_graph.json` (~4240 tok)
- `version` (~2 tok)

## .dart_tool/chrome-device/Default/

- `Account Web Data` (~20754 tok)
- `Account Web Data-journal` (~0 tok)
- `Affiliation Database` (~14200 tok)
- `Affiliation Database-journal` (~0 tok)
- `BookmarkMergedSurfaceOrdering` (~2 tok)
- `BrowsingTopicsSiteData` (~7646 tok)
- `BrowsingTopicsSiteData-journal` (~0 tok)
- `BrowsingTopicsState` (~174 tok)
- `DIPS` (~9830 tok)
- `Favicons` — Declares INTEGER (~12956 tok)
- `Favicons-journal` (~0 tok)
- `heavy_ad_intervention_opt_out.db-journal` (~0 tok)
- `History` (~61022 tok)
- `History-journal` (~0 tok)
- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)
- `Login Data` (~10923 tok)
- `Login Data For Account` (~10923 tok)
- `Login Data For Account-journal` (~0 tok)
- `Login Data-journal` (~0 tok)
- `MediaDeviceSalts` (~6554 tok)
- `MediaDeviceSalts-journal` (~0 tok)
- `Network Action Predictor` (~16383 tok)
- `Network Action Predictor-journal` (~0 tok)
- `passkey_enclave_state` (~18 tok)
- `Preferences` (~7025 tok)
- `PreferredApps` (~9 tok)
- `README` (~48 tok)
- `Secure Preferences` (~4100 tok)
- `ServerCertificate` (~5462 tok)
- `ServerCertificate-journal` (~0 tok)
- `SharedStorage` (~1093 tok)
- `Shortcuts` — Declares INTEGER (~5462 tok)
- `Shortcuts-journal` (~0 tok)
- `Top Sites` (~5462 tok)
- `Top Sites-journal` (~0 tok)
- `trusted_vault.pb` (~23 tok)
- `Web Data` (~42051 tok)
- `Web Data-journal` (~0 tok)

## .dart_tool/chrome-device/Default/AutofillStrikeDatabase/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/BudgetDatabase/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/ClientCertificates/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/Download Service/EntryDB/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/Extension Rules/

- `000003.log` (~82 tok)
- `CURRENT` (~5 tok)
- `LOCK` (~0 tok)
- `LOG` (~108 tok)
- `LOG.old` (~108 tok)
- `MANIFEST-000001` (~11 tok)

## .dart_tool/chrome-device/Default/Extension Scripts/

- `000003.log` (~82 tok)
- `CURRENT` (~5 tok)
- `LOCK` (~0 tok)
- `LOG` (~109 tok)
- `LOG.old` (~109 tok)
- `MANIFEST-000001` (~11 tok)

## .dart_tool/chrome-device/Default/Extension State/

- `000003.log` (~244 tok)
- `CURRENT` (~5 tok)
- `LOCK` (~0 tok)
- `LOG` (~108 tok)
- `LOG.old` (~108 tok)
- `MANIFEST-000001` (~11 tok)

## .dart_tool/chrome-device/Default/Feature Engagement Tracker/AvailabilityDB/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/Feature Engagement Tracker/EventDB/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/GCM Store/

- `000003.log` (~352 tok)
- `CURRENT` (~5 tok)
- `LOCK` (~0 tok)
- `LOG` (~94 tok)
- `MANIFEST-000001` (~11 tok)

## .dart_tool/chrome-device/Default/GCM Store/Encryption/

- `000003.log` (~0 tok)
- `CURRENT` (~5 tok)
- `LOCK` (~0 tok)
- `LOG` (~110 tok)
- `LOG.old` (~110 tok)
- `MANIFEST-000001` (~11 tok)

## .dart_tool/chrome-device/Default/Local Storage/leveldb/

- `000003.log` (~14462 tok)
- `CURRENT` (~5 tok)
- `LOCK` (~0 tok)
- `LOG` (~111 tok)
- `LOG.old` (~111 tok)
- `MANIFEST-000001` (~11 tok)

## .dart_tool/chrome-device/Default/Network/

- `Cookies` — Declares INTEGER (~5462 tok)
- `Cookies-journal` (~0 tok)
- `Device Bound Sessions` (~5462 tok)
- `Device Bound Sessions-journal` (~0 tok)
- `Network Persistent State` (~2171 tok)
- `NetworkDataMigrated` (~0 tok)
- `Reporting and NEL` (~9827 tok)
- `Reporting and NEL-journal` (~0 tok)
- `TransportSecurity` (~229 tok)
- `Trust Tokens` (~9831 tok)
- `Trust Tokens-journal` (~0 tok)

## .dart_tool/chrome-device/Default/PersistentOriginTrials/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/Safe Browsing Network/

- `NetworkDataMigrated` (~0 tok)
- `Safe Browsing Cookies` — Declares INTEGER (~5462 tok)
- `Safe Browsing Cookies-journal` (~0 tok)

## .dart_tool/chrome-device/Default/Segmentation Platform/SegmentInfoDB/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/Segmentation Platform/SignalDB/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/chrome_cart_db/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/commerce_subscription_db/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/discount_infos_db/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/discounts_db/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/optimization_guide_hint_cache_store/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## .dart_tool/chrome-device/Default/parcel_tracking_db/

- `LOCK` (~0 tok)
- `LOG` (~0 tok)
- `LOG.old` (~0 tok)

## C:/Users/charl/.claude/plans/

- `buat-halaman-untuk-tombol-typed-fog.md` — Context (~3099 tok)
- `buat-ketika-ini-di-synthetic-whistle.md` — Rencana Implementasi Jadwal Survei (~2068 tok)
- `curious-twirling-lynx.md` — Context (~1873 tok)
- `do-multiple-commit-based-memoized-quill.md` — Context (~1407 tok)
- `fix-this-lib-screens-home-home-page-dart-memoized-lollipop.md` — Context (~2397 tok)
- `pada-bagian-backend-folder-transient-puzzle.md` — Context (~1547 tok)
- `pada-bagian-frontend-folder-hazy-boot.md` — Context (~1778 tok)
- `pada-bagian-frontend-folder-peaceful-hejlsberg.md` — Context (~1137 tok)
- `sekarang-buat-tombol-alamat-precious-umbrella.md` — Context (~2287 tok)
- `untuk-membuat-multiple-agent-agile-nova.md` — Context (~1856 tok)

## backend/

- `package.json` — Node.js package manifest (~199 tok)
- `schema.sql` — Database schema (~1823 tok)

## backend/migrations/

- `0006_create_survey_requests.sql` — SQL: tables: survey_requests (~1416 tok)
- `0007_create_user_property_preferences.sql` — SQL: tables: user_property_preferences (~428 tok)
- `0008_create_user_buyer_profiles.sql` — SQL: tables: user_buyer_profiles (~211 tok)

## backend/src/

- `app.js` — API routes: GET (1 endpoints) (~707 tok)

## backend/src/config/

- `db.js` — mysql: getDatabaseName, getDbConfig (~221 tok)
- `security.js` — getRequiredEnv: getJwtSecret, getAllowedCorsOrigins (~144 tok)

## backend/src/controllers/

- `authController.js` — authService: createError, normalizeEmail, isValidEmail + 23 more (~5192 tok)
- `propertyController.js` — API routes: GET (1 endpoints) (~1036 tok)
- `surveyController.js` — surveyService: createError, normalizeStatus, validateSurveyRequestId + 10 more (~1738 tok)

## backend/src/middleware/

- `authMiddleware.js` — jwt: requireAuth, requireRole, roleGuard (~304 tok)
- `rateLimitMiddleware.js` — rateLimit: createAuthRateLimiter (~389 tok)
- `uploadMiddleware.js` — fs: ensureUploadDirectory, fileFilter (~349 tok)

## backend/src/routes/

- `authRoutes.js` — API routes: POST, GET, PATCH (13 endpoints) (~476 tok)
- `surveyRoutes.js` — API routes: POST, GET, PATCH (4 endpoints) (~187 tok)

## backend/src/scripts/

- `ensureDatabase.js` — Declares ensureDatabase (~178 tok)
- `migrate.js` — applyMigration: migrate (~323 tok)
- `migrationStatus.js` — Declares showStatus (~255 tok)

## backend/src/services/

- `authService.js` — pool: createError, findUserByEmail, findUserById + 22 more (~3325 tok)
- `propertyService.js` — pool: findAllAvailableProperties, findPropertyById, findPropertyGalleryByPropertyId (~558 tok)
- `surveyService.js` — pool: createSurveyRequest, findSurveyRequestsByBuyerId, findSurveyRequestsForMarketing + 3 more (~1367 tok)

## backend/src/utils/

- `migration.js` — fs: createMigrationConnection, getMigrationsDir, listMigrationFiles + 5 more (~502 tok)
- `token.js` — crypto: generateToken, generateResetCode, generateResetSessionToken, hashResetValue (~229 tok)

## lib/

- `main.dart` — Stateless widget: _VerificationRequiredScreen (~1559 tok)

## lib/models/

- `buyer_address_model.dart` — Class: BuyerAddressModel (~282 tok)
- `buyer_contact_model.dart` — Class: BuyerContactModel (~156 tok)
- `property_model.dart` — Class: PropertyModel (~1199 tok)
- `property_preferences_model.dart` — Class: PropertyPreferencesModel (~887 tok)
- `survey_request_model.dart` — Class: SurveyRequestModel (~864 tok)

## lib/screens/auth/

- `forgot_password_screen.dart` — Stateful widget: ForgotPasswordScreen (~824 tok)
- `login_screen.dart` — Stateful widget: LoginScreen (~1227 tok)
- `register_screen.dart` — Stateful widget: RegisterScreen (~1373 tok)
- `reset_password_screen.dart` — Stateful widget: ResetPasswordScreen (~1356 tok)
- `verify_code_screen.dart` — Stateful widget: VerifyCodeScreen (~1604 tok)

## lib/screens/auth/utils/

- `auth_feedback.dart` — Declares Duration (~110 tok)

## lib/screens/auth/widgets/

- `auth_field_label.dart` — Stateless widget: AuthFieldLabel (~249 tok)
- `auth_footer_link.dart` — Stateless widget: AuthFooterLink (~349 tok)
- `auth_otp_input.dart` — Stateless widget: AuthOtpInput (~773 tok)
- `auth_page_scaffold.dart` — Stateless widget: AuthPageScaffold (~1299 tok)
- `auth_primary_button.dart` — Stateless widget: AuthPrimaryButton (~357 tok)
- `auth_text_field.dart` — Stateless widget: AuthTextField (~772 tok)
- `login_social_button.dart` — Stateless widget: LoginSocialButton (~266 tok)

## lib/screens/home/

- `home_page.dart` — Stateful widget: HomePage (~15722 tok)

## lib/screens/profile/

- `buyer_address_page.dart` — Stateful widget: BuyerAddressPage (~2791 tok)
- `buyer_contact_page.dart` — Stateful widget: BuyerContactPage (~2317 tok)

## lib/screens/property/

- `property_detail_page.dart` — Stateful widget: PropertyDetailPage (~6860 tok)
- `property_preferences_page.dart` — Stateful widget: PropertyPreferencesPage (~4805 tok)

## lib/screens/surveys/

- `buyer_survey_requests_page.dart` — Stateful widget: BuyerSurveyRequestsPage (~2716 tok)
- `marketing_survey_requests_page.dart` — Stateful widget: MarketingSurveyRequestsPage (~4074 tok)

## lib/services/

- `app_config.dart` — Class: AppConfig (~214 tok)
- `auth_service.dart` — Class: UserRoles (~3919 tok)
- `buyer_profile_service.dart` — Class: BuyerProfileData (~1736 tok)
- `property_preferences_service.dart` — Class: PropertyPreferencesService (~782 tok)
- `property_service.dart` — Class: PropertyService (~760 tok)
- `survey_service.dart` — Class: SurveyService (~1430 tok)

## lib/widgets/home/

- `home_cards.dart` — Stateless widget: HomeOfficeBranchCard (~3446 tok)
- `home_category_item.dart` — Stateless widget: HomeCategoryItem (~808 tok)
- `home_menu_widgets.dart` — Stateless widget: HomeSimpleTabView (~2906 tok)
- `home_models.dart` — Class: HomeProfileSectionData (~260 tok)
