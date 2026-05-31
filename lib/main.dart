import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'services/app_config.dart';
import 'services/auth_service.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/verify_code_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/home/home_page.dart';
import 'screens/consultation/consultation_page.dart';
import 'screens/consultation/consultation_detail_page.dart';
import 'screens/consultation/buyer_consultation_room_page.dart';
import 'screens/consultation/buyer_consultation_requests_page.dart';
import 'screens/consultation/manage_consultations_page.dart';
import 'screens/home/promo_properti_page.dart';
import 'screens/notifications/notifications_page.dart';
import 'screens/property/property_detail_page.dart';
import 'screens/property/marketing_property_availability_page.dart';
import 'screens/property/property_preferences_page.dart';
import 'screens/property/property_search_page.dart';
import 'screens/settings/help_page.dart';
import 'screens/settings/settings_page.dart';
import 'screens/profile/buyer_address_page.dart';
import 'screens/profile/buyer_administration_page.dart';
import 'screens/profile/buyer_contact_page.dart';
import 'screens/surveys/buyer_survey_requests_page.dart';
import 'screens/surveys/marketing_survey_requests_page.dart';
import 'screens/surveys/survey_form_page.dart';
import 'screens/purchases/purchase_form_page.dart';
import 'screens/purchases/purchase_detail_page.dart';
import 'screens/purchases/purchase_status_page.dart';
import 'screens/purchases/upload_payment_page.dart';
import 'screens/purchases/manage_purchases_page.dart';
import 'screens/purchases/marketing_orders_page.dart';
import 'screens/purchases/marketing_transaction_recap_page.dart';
import 'screens/admin/admin_pages.dart';
import 'models/purchase_order_model.dart';

const Set<String> _publicRoutes = {
  '/splash',
  '/onboarding',
  '/login',
  '/register',
  '/forgot',
  '/verify',
  '/reset-password',
  '/promo-properti',
};

const Set<String> _verifiedOnlyRoutes = {
  '/property-preferences',
  '/buyer-administration',
  '/buyer-address',
  '/buyer-contact',
  '/consultation',
  '/consultation-form',
  '/consultation-detail',
  '/buyer-consultation-requests',
  '/manage-consultations',
  '/buyer-survey-requests',
  '/marketing-survey-requests',
  '/survey-form',
  '/notifications',
  '/purchase-form',
  '/purchase-detail',
  '/purchase-status',
  '/upload-payment',
  '/manage-purchases',
  '/marketing-orders',
  '/marketing-property-availability',
  '/marketing-transaction-recap',
  '/admin/properties',
  '/admin/buyers',
  '/admin/staff',
  '/admin/reports/global',
  '/admin/reports/sales',
  '/admin/reports/availability',
  '/admin/transactions',
};

Route<dynamic> _buildGuardedRoute({
  required RouteSettings settings,
  required WidgetBuilder builder,
}) {
  return MaterialPageRoute(
    settings: settings,
    builder: (context) => FutureBuilder<Map<String, dynamic>?>(
      future: AuthService().restoreSession(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final routeName = settings.name ?? '';
        final session = snapshot.data;
        final hasSession =
            session != null && (session['token'] ?? '').toString().isNotEmpty;
        final isVerified =
            (session?['sessionState'] ?? '').toString() ==
            SessionState.verified;

        if (_publicRoutes.contains(routeName)) {
          return builder(context);
        }

        if (!hasSession) {
          return const LoginScreen();
        }

        if (_verifiedOnlyRoutes.contains(routeName) && !isVerified) {
          return const _VerificationRequiredScreen();
        }

        return builder(context);
      },
    ),
  );
}

class _VerificationRequiredScreen extends StatelessWidget {
  const _VerificationRequiredScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Perlu tersambung ke server untuk memverifikasi sesi Anda sebelum membuka fitur ini.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/home'),
                child: const Text('Kembali ke Beranda'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await AppConfig.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Penjualan Properti',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFDD096)),
        useMaterial3: true,
        fontFamily: 'TomatoGrotesk',
        textTheme: Typography.blackMountainView.apply(
          fontFamily: 'TomatoGrotesk',
        ),
      ),
      initialRoute: '/splash',
      onGenerateRoute: (settings) {
        if (settings.name == '/property-detail') {
          final propertyId = settings.arguments as int?;
          if (propertyId == null) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('ID properti tidak ditemukan')),
              ),
            );
          }

          return _buildGuardedRoute(
            settings: settings,
            builder: (_) => PropertyDetailPage(propertyId: propertyId),
          );
        }

        if (settings.name == '/property-search') {
          final args = settings.arguments as Map<String, dynamic>? ?? const {};
          return _buildGuardedRoute(
            settings: settings,
            builder: (_) => PropertySearchPage(
              initialQuery: args['query'] as String?,
              brand: args['brand'] as String?,
              size: args['size'] as String?,
              minPrice: args['minPrice'] as int?,
              maxPrice: args['maxPrice'] as int?,
              featuredOnly: args['featuredOnly'] as bool? ?? false,
              title: args['title'] as String? ?? 'Cari Properti',
            ),
          );
        }

        if (settings.name == '/consultation') {
          final args = settings.arguments as Map<String, dynamic>?;
          return _buildGuardedRoute(
            settings: settings,
            builder: (_) {
              final propertyId = args?['propertyId'] as int?;
              final propertyTitle = args?['propertyTitle'] as String?;
              if (propertyId != null || propertyTitle != null) {
                return ConsultationPage(
                  propertyId: propertyId,
                  propertyTitle: propertyTitle,
                );
              }

              final role = (AuthService().getSession()?['role'] ?? '')
                  .toString()
                  .toLowerCase();
              if (role == UserRoles.staf || role == UserRoles.admin) {
                return const ManageConsultationsPage();
              }
              return const BuyerConsultationRoomPage();
            },
          );
        }

        if (settings.name == '/consultation-form') {
          final args = settings.arguments as Map<String, dynamic>?;
          return _buildGuardedRoute(
            settings: settings,
            builder: (_) => ConsultationPage(
              propertyId: args?['propertyId'] as int?,
              propertyTitle: args?['propertyTitle'] as String?,
            ),
          );
        }

        if (settings.name == '/consultation-detail') {
          final consultationId = settings.arguments as int?;
          if (consultationId == null) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Data konsultasi tidak ditemukan')),
              ),
            );
          }

          return _buildGuardedRoute(
            settings: settings,
            builder: (_) =>
                ConsultationDetailPage(consultationId: consultationId),
          );
        }

        if (settings.name == '/survey-form') {
          final args = settings.arguments as Map<String, dynamic>?;
          final propertyId = args?['propertyId'];
          final propertyTitle = args?['propertyTitle'];
          if (propertyId is! int || propertyTitle is! String) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Data properti tidak ditemukan')),
              ),
            );
          }

          return _buildGuardedRoute(
            settings: settings,
            builder: (_) => SurveyFormPage(
              propertyId: propertyId,
              propertyTitle: propertyTitle,
            ),
          );
        }

        if (settings.name == '/purchase-form') {
          final args = settings.arguments as Map<String, dynamic>?;
          if (args == null) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Data properti tidak ditemukan')),
              ),
            );
          }

          return _buildGuardedRoute(
            settings: settings,
            builder: (_) => PurchaseFormPage(
              propertyId: args['propertyId'] as int,
              propertyTitle: args['propertyTitle'] as String,
              propertyPrice: args['propertyPrice'] as int,
            ),
          );
        }

        if (settings.name == '/upload-payment') {
          final order = settings.arguments as PurchaseOrderModel?;
          if (order == null) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Data pemesanan tidak ditemukan')),
              ),
            );
          }

          return _buildGuardedRoute(
            settings: settings,
            builder: (_) => UploadPaymentPage(order: order),
          );
        }

        if (settings.name == '/purchase-detail') {
          final purchaseId = settings.arguments as int?;
          if (purchaseId == null) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Data pemesanan tidak ditemukan')),
              ),
            );
          }

          return _buildGuardedRoute(
            settings: settings,
            builder: (_) => PurchaseDetailPage(purchaseId: purchaseId),
          );
        }

        final builders = <String, WidgetBuilder>{
          '/splash': (context) => const SplashScreen(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/forgot': (context) => const ForgotPasswordScreen(),
          '/verify': (context) => const VerifyCodeScreen(),
          '/reset-password': (context) => const ResetPasswordScreen(),
          '/home': (context) {
            final args =
                ModalRoute.of(context)?.settings.arguments
                    as Map<String, dynamic>?;
            return HomePage(initialIndex: args?['selectedIndex'] as int? ?? 0);
          },
          '/promo-properti': (context) => const PromoPropertiPage(),
          '/notifications': (context) => const NotificationsPage(),
          '/settings': (context) => const SettingsPage(),
          '/help': (context) => const HelpPage(),
          '/property-preferences': (context) => const PropertyPreferencesPage(),
          '/buyer-administration': (context) => const BuyerAdministrationPage(),
          '/buyer-address': (context) => const BuyerAddressPage(),
          '/buyer-contact': (context) => const BuyerContactPage(),
          '/buyer-survey-requests': (context) =>
              const BuyerSurveyRequestsPage(),
          '/marketing-survey-requests': (context) =>
              const MarketingSurveyRequestsPage(),
          '/buyer-consultation-requests': (context) =>
              const BuyerConsultationRequestsPage(),
          '/manage-consultations': (context) => const ManageConsultationsPage(),
          '/purchase-status': (context) => const PurchaseStatusPage(),
          '/manage-purchases': (context) => const ManagePurchasesPage(),
          '/marketing-orders': (context) => const MarketingOrdersPage(),
          '/marketing-property-availability': (context) =>
              const MarketingPropertyAvailabilityPage(),
          '/marketing-transaction-recap': (context) =>
              const MarketingTransactionRecapPage(),
          '/admin/properties': (context) => const ManagePropertiesPage(),
          '/admin/buyers': (context) => const ManageBuyersPage(),
          '/admin/staff': (context) => const ManageStaffPage(),
          '/admin/reports/global': (context) => const GlobalReportPage(),
          '/admin/reports/sales': (context) => const SalesReportPage(),
          '/admin/reports/availability': (context) =>
              const AvailabilityReportPage(),
          '/admin/transactions': (context) => const TransactionsPage(),
        };

        final builder = builders[settings.name];
        if (builder == null) {
          return null;
        }

        return _buildGuardedRoute(settings: settings, builder: builder);
      },
    );
  }
}
