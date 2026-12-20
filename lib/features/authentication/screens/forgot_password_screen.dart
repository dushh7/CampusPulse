import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/primary_button.dart';
import '../services/auth_error_message.dart';
import '../services/auth_repository.dart';
import '../widgets/auth_brand_header.dart';
import '../widgets/auth_form_field.dart';
import '../widgets/auth_setup_notice.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    required this.authRepository,
    this.firebaseSetupMessage,
    super.key,
  });

  final AuthRepository authRepository;
  final String? firebaseSetupMessage;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSubmitting = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Enter your email address.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  Future<void> _sendResetEmail() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.authRepository.sendPasswordResetEmail(
        email: _emailController.text,
      );
      if (mounted) {
        setState(() => _emailSent = true);
      }
    } on FirebaseConfigurationRequired catch (error) {
      _showError(AuthErrorMessage.forException(error));
    } on FirebaseAuthException catch (error) {
      _showError(AuthErrorMessage.fromFirebase(error));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final firebaseNotice =
        widget.firebaseSetupMessage ??
        (widget.authRepository.isConfigured
            ? null
            : 'Firebase is not configured. Password reset is unavailable '
                  'until a Firebase project is connected.');

    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthBrandHeader(),
                  const SizedBox(height: 28),
                  Icon(
                    Icons.mark_email_unread_outlined,
                    size: 44,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _emailSent ? 'Check your inbox' : 'Forgot your password?',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _emailSent
                        ? 'If an account exists for this address, a reset '
                              'link is on its way.'
                        : 'Enter the email address linked to your account '
                              'and we will send a reset link.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (firebaseNotice != null) ...[
                    AuthSetupNotice(message: firebaseNotice),
                    const SizedBox(height: 24),
                  ],
                  if (!_emailSent) ...[
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthFormField(
                            controller: _emailController,
                            label: 'Email address',
                            icon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            validator: _validateEmail,
                            onSubmitted: (_) => _sendResetEmail(),
                          ),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: 'Send reset link',
                            icon: Icons.send_outlined,
                            expanded: true,
                            isLoading: _isSubmitting,
                            onPressed: _sendResetEmail,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Back to sign in'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
