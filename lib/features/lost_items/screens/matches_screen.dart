import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../models/item_report_record.dart';
import '../services/item_report_matcher.dart';
import '../services/item_report_repository.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({required this.repository, super.key});

  final ItemReportRepository repository;

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  late Stream<List<ItemReportRecord>> _reports;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    _reports = widget.repository.watchActiveReports();
  }

  void _retry() {
    setState(_subscribe);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find matches')),
      body: StreamBuilder<List<ItemReportRecord>>(
        stream: _reports,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = switch (error) {
              ItemReportFailure failure => failure.message,
              FirebaseException failure
                  when failure.code == 'permission-denied' =>
                'Firebase denied access to public reports. Check the Firestore '
                    'rules deployment.',
              FirebaseException failure
                  when failure.code == 'failed-precondition' =>
                'Firebase needs a report query index. Deploy the indexes from '
                    'firebase.json, then retry.',
              FirebaseException failure =>
                'Reports could not be loaded (${failure.code}). Check Firebase '
                    'and your connection.',
              _ => 'Reports could not be loaded. Check Firebase and retry.',
            };
            return ErrorState(message: message, onRetry: _retry);
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const LoadingState(
              message: 'Looking for possible matches...',
            );
          }

          final matches = ItemReportMatcher.rank(
            snapshot.data ?? const <ItemReportRecord>[],
          );
          if (matches.isEmpty) {
            return const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No possible matches yet',
              message:
                  'Matches appear when an open lost and found report share '
                  'a category or have similar item and location details.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: matches.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _MatchCard(match: matches[index]),
          );
        },
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match});

  final ItemReportMatch match;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Possible match · ${match.score}/100',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MatchDetails(label: 'LOST', report: match.lostReport),
            const SizedBox(height: 12),
            Divider(color: colorScheme.outlineVariant),
            const SizedBox(height: 8),
            _MatchDetails(label: 'FOUND', report: match.foundReport),
            const SizedBox(height: 12),
            Text(
              'Suggestions compare category, item name, and location. '
              'Confirm details with the owner before claiming an item.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchDetails extends StatelessWidget {
  const _MatchDetails({required this.label, required this.report});

  final String label;
  final ItemReportRecord report;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label · ${report.category}',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colorScheme.secondary,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          report.name,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${report.location} · ${MaterialLocalizations.of(context).formatShortDate(report.eventDate)}',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Text(
          report.description,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
