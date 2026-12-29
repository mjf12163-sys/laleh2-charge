import 'package:flutter/material.dart';

import '../../presentation/screens/splash_screen.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/month_detail_screen.dart';
import '../../presentation/screens/units_screen.dart';
import '../../presentation/screens/expenses_screen.dart';
import '../../presentation/screens/settings_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String home = '/home';
  static const String monthDetail = '/month';
  static const String units = '/units';
  static const String expenses = '/expenses';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case monthDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => MonthDetailScreen(
            monthId: args?['monthId'] as String? ?? '',
          ),
        );
      case units:
        return MaterialPageRoute(builder: (_) => const UnitsScreen());
      case expenses:
        return MaterialPageRoute(builder: (_) => const ExpensesScreen());
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('صفحه یافت نشد: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
