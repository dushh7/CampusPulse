import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../authentication/services/auth_error_message.dart';
import '../../authentication/services/auth_repository.dart';
import '../../lost_items/services/item_report_repository.dart';
import '../../../models/item_report_draft.dart';
import '../../../routes/app_routes.dart';
import '../widgets/report_action_card.dart';
import '../widgets/session_draft_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.authRepository,
    required this.itemReportRepository,
    required this.user,
    super.key,
  });

  final AuthRepository authRepository;
  final ItemReportRepository itemReportRepository;
  final AuthUser user;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<ItemReportDraft> _pendingDrafts = [];
  bool _isSubmittingReport = false;

  Future<void> _signOut(BuildContext context) async {
    try {
      await widget.authRepository.signOut();
    } on FirebaseAuthException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(AuthErrorMessage.fromFirebase(error))),
          );
      }
    }
  }

  Future<void> _createReport(String route) async {
    final draft = await Navigator.of(context).pushNamed<ItemReportDraft>(route);
    if (!mounted || draft == null || _isSubmittingReport) {
      return;
    }

    await _submitReport(draft);
  }

  Future<void> _submitReport(ItemReportDraft draft) async {
    if (_isSubmittingReport) {
      return;
    }

    setState(() => _isSubmittingReport = true);
    try {
      await widget.itemReportRepository.submit(draft);
      if (!mounted) {
        return;
      }
      setState(() => _pendingDrafts.remove(draft));
      _showMessage('Report submitted successfully.');
    } on ItemReportFailure catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        if (!_pendingDrafts.contains(draft)) {
          _pendingDrafts.insert(0, draft);
        }
      });
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isSubmittingReport = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24,
        title: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox.square(
                dimension: 40,
                child: Icon(Icons.radar_rounded, color: colorScheme.onPrimary),
              ),
            ),
            const SizedBox(width: 12),
            const Text('CampusPulse'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SMART CAMPUS  •  LOST & FOUND',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.user.displayName == null ||
                            widget.user.displayName!.isEmpty
                        ? 'Welcome to CampusPulse'
                        : 'Welcome, ${widget.user.displayName}!',
                    style: Theme.of(context).textTheme.headlineLarge
                        ?.copyWith(fontWeight: FontWeight.w800, height: 1.12),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Let’s help campus belongings find their way home.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _WelcomeCard(),
                  const SizedBox(height: 24),
                  _SessionNotice(
                    pendingCount: _pendingDrafts.length,
                    isSubmitting: _isSubmittingReport,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'What would you like to do?',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 560;
                      final cardWidth = isWide
                          ? (constraints.maxWidth - 16) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: cardWidth,
                            child: ReportActionCard(
                              title: 'I lost something',
                              description:
                                  'Share details about a missing belonging.',
                              icon: Icons.search_rounded,
                              color: colorScheme.primary,
                              onTap: _isSubmittingReport
                                  ? null
                                  : () => _createReport(AppRoutes.reportLost),
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: ReportActionCard(
                              title: 'I found something',
                              description:
                                  'Help a campus neighbor recover an item.',
                              icon: Icons.volunteer_activism_outlined,
                              color: colorScheme.secondary,
                              onTap: _isSubmittingReport
                                  ? null
                                  : () => _createReport(AppRoutes.reportFound),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRoutes.matches);
                      },
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Find matches'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 4,
                    children: [
                      Text(
                        'Unsubmitted drafts',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushNamed(AppRoutes.myReports);
                        },
                        icon: const Icon(Icons.folder_open_outlined),
                        label: const Text('My reports'),
                      ),
                    ],
                  ),
                  if (_pendingDrafts.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Chip(
                      avatar: const Icon(Icons.cloud_off_outlined, size: 18),
                      label: Text('${_pendingDrafts.length} pending'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (_pendingDrafts.isEmpty)
                    const Card(
                      child: SizedBox(
                        height: 250,
                        child: EmptyState(
                          icon: Icons.cloud_done_outlined,
                          title: 'No pending submissions',
                          message:
                              'Your saved reports are available in My reports. '
                              'If a submission fails, its draft stays here '
                              'until you retry or close the app.',
                        ),
                      ),
                    )
                  else
                    ..._pendingDrafts.map(
                      (draft) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SessionDraftCard(
                          draft: draft,
                          onRetry: () => _submitReport(draft),
                          isRetrying: _isSubmittingReport,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.of(context)
                            .pushNamed(AppRoutes.designPreview);
                      },
                      icon: const Icon(Icons.palette_outlined),
                      label: const Text('Design system preview'),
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

class _SessionNotice extends StatelessWidget {
  const _SessionNotice({
    required this.pendingCount,
    required this.isSubmitting,
  });

  final int pendingCount;
  final bool isSubmitting;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final message = isSubmitting
        ? 'Uploading your photo and saving your report...'
        : pendingCount == 0
        ? 'Reports you submit are stored in Firebase and appear in My reports.'
        : '$pendingCount report${pendingCount == 1 ? '' : 's'} could not be '
              'submitted. Retry while this draft is still in the app.';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isSubmitting)
            SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colorScheme.onTertiaryContainer,
              ),
            )
          else
            Icon(
              Icons.info_outline_rounded,
              color: colorScheme.onTertiaryContainer,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onTertiaryContainer,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryNavy, AppColors.primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const SizedBox.square(
              dimension: 48,
              child: Icon(
                Icons.volunteer_activism_outlined,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Find it. Report it. Bring it home.',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Small acts of help make a big difference across campus.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _FeatureChip(
                icon: Icons.qr_code_2_rounded,
                label: 'QR report links',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
