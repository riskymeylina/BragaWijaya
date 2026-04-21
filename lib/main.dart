import 'package:flutter/material.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/verify_code_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/home/home_page.dart';
import 'screens/home/promo_properti_page.dart';
import 'screens/notifications/notifications_page.dart';
import 'screens/property/property_detail_page.dart';
import 'screens/property/property_preferences_page.dart';
import 'screens/surveys/buyer_survey_requests_page.dart';
import 'screens/surveys/marketing_survey_requests_page.dart';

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

          return MaterialPageRoute(
            builder: (_) => PropertyDetailPage(propertyId: propertyId),
            settings: settings,
          );
        }

        return null;
      },
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot': (context) => const ForgotPasswordScreen(),
        '/verify': (context) => const VerifyCodeScreen(),
        '/reset-password': (context) => const ResetPasswordScreen(),
        '/home': (context) => const HomePage(),
        '/promo-properti': (context) => const PromoPropertiPage(),
        '/notifications': (context) => const NotificationsPage(),
        '/property-preferences': (context) => const PropertyPreferencesPage(),
        '/buyer-survey-requests': (context) => const BuyerSurveyRequestsPage(),
        '/marketing-survey-requests': (context) => const MarketingSurveyRequestsPage(),
      },
    );
  }
}
