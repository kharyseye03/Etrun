import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';

/// Gabarit commun aux écrans d'authentification.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.footer,
    this.step,
  });

  final String title;
  final String subtitle;
  final List<Widget> fields;
  final Widget footer;

  /// Indicateur d'étape affiché sous le bouton retour (inscription).
  final Widget? step;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppDimens.xl),
                children:
                    [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: EtBackButton(),
                          ),
                          if (step != null) ...[
                            const SizedBox(height: AppDimens.xl),
                            step!,
                          ],
                          const SizedBox(height: AppDimens.xxl),
                          Text(title, style: AppTextStyles.headline),
                          const SizedBox(height: AppDimens.sm),
                          Text(
                            subtitle,
                            style: AppTextStyles.caption.copyWith(fontSize: 15),
                          ),
                          const SizedBox(height: AppDimens.xxl),
                          for (final field in fields) ...[
                            field,
                            const SizedBox(height: AppDimens.lg),
                          ],
                        ]
                        .animate(interval: 60.ms)
                        .fadeIn(duration: 400.ms)
                        .slideY(begin: 0.15, curve: Curves.easeOutCubic),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.xl,
                AppDimens.sm,
                AppDimens.xl,
                AppDimens.xl,
              ),
              child: footer,
            ),
          ],
        ),
      ),
    );
  }
}
