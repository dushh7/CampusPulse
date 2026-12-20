import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

abstract final class FirebaseBootstrap {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );

  static const _requiredOptions = {
    'FIREBASE_API_KEY': _apiKey,
    'FIREBASE_APP_ID': _appId,
    'FIREBASE_MESSAGING_SENDER_ID': _messagingSenderId,
    'FIREBASE_PROJECT_ID': _projectId,
  };

  static Future<String?> initialize() async {
    final missingOptions = _requiredOptions.entries
        .where((entry) => entry.value.isEmpty)
        .map((entry) => entry.key)
        .toList();

    if (missingOptions.length == _requiredOptions.length) {
      return null;
    }

    if (missingOptions.isNotEmpty) {
      return 'Firebase configuration is incomplete. Missing: '
          '${missingOptions.join(', ')}.';
    }

    try {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: _apiKey,
          appId: _appId,
          messagingSenderId: _messagingSenderId,
          projectId: _projectId,
          storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
        ),
      );
      return null;
    } on FirebaseException catch (error, stackTrace) {
      debugPrint(
        'Firebase initialization failed (${error.code}): ${error.message}',
      );
      debugPrintStack(stackTrace: stackTrace);
      return 'Firebase could not initialize. Check your Firebase project '
          'configuration and try again.';
    }
  }
}
