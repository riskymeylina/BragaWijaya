import 'package:flutter/material.dart';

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
import 'screens/consultation/buyer_consultation_requests_page.dart';
import 'screens/consultation/manage_consultations_page.dart';
import 'screens/home/promo_properti_page.dart';
import 'screens/notifications/notifications_page.dart';
import 'screens/property/property_detail_page.dart';
import 'screens/property/property_preferences_page.dart';
import 'screens/profile/buyer_address_page.dart';
import 'screens/profile/buyer_contact_page.dart';
import 'screens/surveys/buyer_survey_requests_page.dart';
import 'screens/surveys/marketing_survey_requests_page.dart';
import 'screens/surveys/survey_form_page.dart';
import 'screens/purchases/purchase_form_page.dart';
import 'screens/purchases/purchase_status_page.dart';
import 'screens/purchases/upload_payment_page.dart';
import 'screens/purchases/manage_purchases_page.dart';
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
  '/buyer-address',
  '/buyer-contact',
  '/buyer-survey-requests',
  '/marketing-survey-requests',
  '/survey-form',
  '/notifications',
  '/purchase-form',
  '/purchase-status',
  '/upload-payment',
  '/manage-purchases',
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

void main() {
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

        if (settings.name == '/consultation') {
          final args = settings.arguments as Map<String, dynamic>?;
          return _buildGuardedRoute(
            settings: settings,
            builder: (_) => ConsultationPage(
              propertyId: args?['propertyId'] as int?,
              propertyTitle: args?['propertyTitle'] as String?,
            ),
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
          '/property-preferences': (context) => const PropertyPreferencesPage(),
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
