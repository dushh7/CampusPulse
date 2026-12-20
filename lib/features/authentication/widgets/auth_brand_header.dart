import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: SizedBox.square(
            dimension: 48,
            child: Icon(Icons.radar_rounded, color: colorScheme.onPrimary),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'CampusPulse',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.accentTeal,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}
