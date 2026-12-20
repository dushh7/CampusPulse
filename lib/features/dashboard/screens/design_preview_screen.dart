import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/empty_state.dart';

class DesignPreviewScreen extends StatelessWidget {
  const DesignPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Design system')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'CampusPulse building blocks',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'A shared visual language keeps every screen clear and consistent.',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            Text(
              'Brand colors',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            const _ColorToken(
              name: 'Primary Navy',
              value: '#14213D',
              color: AppColors.primaryNavy,
            ),
            const SizedBox(height: 10),
            const _ColorToken(
              name: 'Primary Blue',
              value: '#2563EB',
              color: AppColors.primaryBlue,
            ),
            const SizedBox(height: 10),
            const _ColorToken(
              name: 'Accent Teal',
              value: '#14B8A6',
              color: AppColors.accentTeal,
            ),
            const SizedBox(height: 24),
            Text(
              'Helpful empty states',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Card(
              child: const EmptyState(
                icon: Icons.inbox_outlined,
                title: 'Nothing here yet',
                message:
                    'When there is something to show, it will appear here.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorToken extends StatelessWidget {
  const _ColorToken({
    required this.name,
    required this.value,
    required this.color,
  });

  final String name;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                name,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
