import 'package:material_ui/material_ui.dart';

import 'features/authentication/services/auth_repository.dart';
import 'features/authentication/services/firebase_auth_repository.dart';
import 'features/lost_items/services/firebase_item_report_repository.dart';
import 'features/lost_items/services/item_report_repository.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';

class CampusPulseApp extends StatelessWidget {
  const CampusPulseApp({
    this.authRepository,
    this.itemReportRepository,
    this.firebaseSetupMessage,
    super.key,
  });

  final AuthRepository? authRepository;
  final ItemReportRepository? itemReportRepository;
  final String? firebaseSetupMessage;

  @override
  Widget build(BuildContext context) {
    final authService = authRepository ?? FirebaseAuthRepository();
    final reportService =
        itemReportRepository ?? FirebaseItemReportRepository();

    return MaterialApp(
      title: 'CampusPulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.home,
      onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(
        settings,
        authRepository: authService,
        itemReportRepository: reportService,
        firebaseSetupMessage: firebaseSetupMessage,
      ),
    );
  }
}
