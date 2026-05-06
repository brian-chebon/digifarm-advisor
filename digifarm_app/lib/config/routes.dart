import 'package:flutter/material.dart';

import '../screens/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/onboarding/language_select_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/profile_setup_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/marketplace/listings_screen.dart';
import '../screens/marketplace/listing_detail_screen.dart';
import '../screens/marketplace/new_listing_screen.dart';
import '../screens/marketplace/my_listings_screen.dart';
import '../screens/chat/inbox_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/settings/profile_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String languageSelect = '/language-select';
  static const String login = '/login';
  static const String profileSetup = '/profile-setup';
  static const String home = '/home';
  static const String listings = '/listings';
  static const String listingDetail = '/listing-detail';
  static const String newListing = '/new-listing';
  static const String myListings = '/my-listings';
  static const String inbox = '/inbox';
  static const String chat = '/chat';
  static const String orders = '/orders';
  static const String settings = '/settings';
  static const String profile = '/profile';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case languageSelect:
        return MaterialPageRoute(builder: (_) => const LanguageSelectScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case profileSetup:
        return MaterialPageRoute(builder: (_) => const ProfileSetupScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case listings:
        return MaterialPageRoute(builder: (_) => const ListingsScreen());
      case listingDetail:
        final listingId = routeSettings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ListingDetailScreen(listingId: listingId),
        );
      case newListing:
        return MaterialPageRoute(builder: (_) => const NewListingScreen());
      case myListings:
        return MaterialPageRoute(builder: (_) => const MyListingsScreen());
      case inbox:
        return MaterialPageRoute(builder: (_) => const InboxScreen());
      case chat:
        final args = routeSettings.arguments as Map<String, String>;
        return MaterialPageRoute(
          builder: (_) => ChatScreen(
            listingId: args['listingId']!,
            recipientId: args['recipientId']!,
          ),
        );
      case orders:
        return MaterialPageRoute(builder: (_) => const OrdersScreen());
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Route not found: ${routeSettings.name}')),
          ),
        );
    }
  }
}
