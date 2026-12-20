import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../models/item_report_record.dart';
import '../services/item_report_repository.dart';
import '../services/public_report_link.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({required this.repository, super.key});

  final ItemReportRepository repository;

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  late Stream<List<ItemReportRecord>> _reports;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    _reports = widget.repository.watchMyReports();
  }

  void _retry() {
    setState(_subscribe);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My reports')),
      body: StreamBuilder<List<ItemReportRecord>>(
        stream: _reports,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = switch (error) {
              ItemReportFailure failure => failure.message,
              FirebaseException failure
                  when failure.code == 'permission-denied' =>
                'Firebase denied access to your reports. Check the user '
                    'Firestore security rules.',
              FirebaseException failure =>
                'Your reports could not be loaded (${failure.code}). Check '
                    'your connection and Firebase settings.',
              _ =>
                'Your reports could not be loaded. Check your connection '
                    'and try again.',
            };
            return ErrorState(message: message, onRetry: _retry);
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const LoadingState(message: 'Loading your reports...');
          }

          final reports = snapshot.data ?? const <ItemReportRecord>[];
          if (reports.isEmpty) {
            return const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'No reports yet',
              message: 'Lost and found reports you submit will appear here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: reports.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _ReportRecordCard(
                report: reports[index],
                repository: widget.repository,
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Text(
            'Owner-only details are stored separately. Configure restrictive '
            'Firebase security rules before production.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

class _ReportRecordCard extends StatelessWidget {
  const _ReportRecordCard({required this.report, required this.repository});

  final ItemReportRecord report;
  final ItemReportRepository repository;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final date = MaterialLocalizations.of(context)
        .formatShortDate(report.eventDate);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ReportPhoto(
              storagePath: report.photoStoragePath,
              repository: repository,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          report.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Show report QR code',
                        onPressed: () => _showQrCode(context),
                        icon: const Icon(Icons.qr_code_2_rounded),
                      ),
                      _StatusChip(status: report.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${report.type.label} · ${report.category} · $date',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    report.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    report.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQrCode(BuildContext context) {
    final options = Firebase.app().options;
    final baseUrl = const String.fromEnvironment(
      'FIREBASE_PUBLIC_REPORT_BASE_URL',
    );
    final publicApiKey = const String.fromEnvironment(
      'FIREBASE_PUBLIC_REPORT_API_KEY',
    );
    final link = PublicReportLink.forReport(
      reportId: report.id,
      projectId: options.projectId,
      apiKey: publicApiKey.isEmpty ? options.apiKey : publicApiKey,
      publicReportBaseUrl: baseUrl.isEmpty ? null : baseUrl,
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Share report QR code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(
              data: link.toString(),
              version: QrVersions.auto,
              size: 220,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 12),
            SelectableText(
              link.toString(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The QR opens public report details only. Private contact and '
              'identifying details are not included.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: link.toString()));
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Report link copied.')),
                );
              }
            },
            child: const Text('Copy link'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ReportPhoto extends StatefulWidget {
  const _ReportPhoto({required this.storagePath, required this.repository});

  final String? storagePath;
  final ItemReportRepository repository;

  @override
  State<_ReportPhoto> createState() => _ReportPhotoState();
}

class _ReportPhotoState extends State<_ReportPhoto> {
  Future<String>? _downloadUrl;

  @override
  void initState() {
    super.initState();
    _loadPhotoUrl();
  }

  @override
  void didUpdateWidget(covariant _ReportPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storagePath != widget.storagePath ||
        oldWidget.repository != widget.repository) {
      _loadPhotoUrl();
    }
  }

  void _loadPhotoUrl() {
    final path = widget.storagePath;
    _downloadUrl = path == null
        ? null
        : widget.repository.photoDownloadUrl(path);
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).colorScheme.surfaceContainerHighest;

    if (_downloadUrl == null) {
      return _placeholder(background);
    }

    return FutureBuilder<String>(
      future: _downloadUrl,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              snapshot.data!,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _placeholder(background),
            ),
          );
        }
        if (snapshot.hasError) {
          return _placeholder(background, icon: Icons.broken_image_outlined);
        }
        return _placeholder(
          background,
          child: const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
    );
  }

  Widget _placeholder(Color background, {IconData? icon, Widget? child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: background,
        child: SizedBox.square(
          dimension: 72,
          child: Center(
            child: child ?? Icon(icon ?? Icons.inventory_2_outlined),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = status.isEmpty
        ? 'Unknown'
        : '${status[0].toUpperCase()}${status.substring(1)}';

    return Chip(
      visualDensity: VisualDensity.compact,
      label: Text(label),
      backgroundColor: colorScheme.secondaryContainer,
      labelStyle: TextStyle(color: colorScheme.onSecondaryContainer),
      side: BorderSide.none,
    );
  }
}
