import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../lost_items/services/item_report_repository.dart';
import '../services/auth_repository.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    required this.authRepository,
    required this.itemReportRepository,
    this.firebaseSetupMessage,
    super.key,
  });

  final AuthRepository authRepository;
  final ItemReportRepository itemReportRepository;
  final String? firebaseSetupMessage;

  @override
  Widget build(BuildContext context) {
    if (!authRepository.isConfigured) {
      return LoginScreen(
        authRepository: authRepository,
        firebaseSetupMessage: firebaseSetupMessage,
      );
    }

    return StreamBuilder<AuthUser?>(
      stream: authRepository.authStateChanges(),
      initialData: authRepository.currentUser,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: ErrorState(
              message:
                  'Your sign-in status could not be loaded. '
                  'Please restart the app. (${snapshot.error})',
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            body: LoadingState(message: 'Checking your sign-in...'),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return LoginScreen(
            authRepository: authRepository,
            firebaseSetupMessage: firebaseSetupMessage,
          );
        }

        return DashboardScreen(
          authRepository: authRepository,
          itemReportRepository: itemReportRepository,
          user: user,
        );
      },
    );
  }
}
