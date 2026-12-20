import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseSetupMessage = await FirebaseBootstrap.initialize();
  runApp(CampusPulseApp(firebaseSetupMessage: firebaseSetupMessage));
}
