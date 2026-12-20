import 'package:material_ui/material_ui.dart';

import '../features/authentication/screens/auth_gate.dart';
import '../features/authentication/screens/forgot_password_screen.dart';
import '../features/authentication/screens/registration_screen.dart';
import '../features/authentication/services/auth_repository.dart';
import '../features/dashboard/screens/design_preview_screen.dart';
import '../features/lost_items/screens/matches_screen.dart';
import '../features/lost_items/screens/item_report_form_screen.dart';
import '../features/lost_items/screens/my_reports_screen.dart';
import '../features/lost_items/services/item_report_repository.dart';
import '../models/item_report_draft.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const designPreview = '/design-preview';
  static const reportLost = '/report-lost';
  static const reportFound = '/report-found';
  static const myReports = '/my-reports';
  static const matches = '/matches';

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings, {
    required AuthRepository authRepository,
    required ItemReportRepository itemReportRepository,
    String? firebaseSetupMessage,
  }) {
    final Widget page = switch (settings.name) {
      home || login => AuthGate(
        authRepository: authRepository,
        itemReportRepository: itemReportRepository,
        firebaseSetupMessage: firebaseSetupMessage,
      ),
      register => RegistrationScreen(
        authRepository: authRepository,
        firebaseSetupMessage: firebaseSetupMessage,
      ),
      forgotPassword => ForgotPasswordScreen(
        authRepository: authRepository,
        firebaseSetupMessage: firebaseSetupMessage,
      ),
      reportLost => const ItemReportFormScreen(reportType: ItemReportType.lost),
      reportFound => const ItemReportFormScreen(
        reportType: ItemReportType.found,
      ),
      myReports => MyReportsScreen(repository: itemReportRepository),
      matches => MatchesScreen(repository: itemReportRepository),
      designPreview => const DesignPreviewScreen(),
      _ => _UnknownRouteScreen(routeName: settings.name),
    };

    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }
}

class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen({required this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.route_outlined, size: 48),
              const SizedBox(height: 16),
              Text(
                'The requested page "${routeName ?? 'unknown'}" is unavailable.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
                },
                child: const Text('Return to CampusPulse'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
