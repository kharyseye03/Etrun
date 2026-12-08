import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/notifications_providers.dart';

/// Notifications : non lues en premier visuellement (point navy), touchées
/// = lues, et « Tout lire ».
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static final _date = DateFormat('d MMM', 'fr_FR');

  String _ago(DateTime at) {
    final d = DateTime.now().difference(at);
    if (d.inMinutes < 1) return 'à l\'instant';
    if (d.inHours < 1) return 'il y a ${d.inMinutes} min';
    if (d.inDays < 1) return 'il y a ${d.inHours} h';
    if (d.inDays == 1) return 'hier';
    return _date.format(at);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(notificationsProvider);
    final read = ref.watch(readNotificationsProvider);
    final unread = ref.watch(unreadCountProvider);
    void markRead(Iterable<String> ids) => ref
        .read(readNotificationsProvider.notifier)
        .update((s) => {...s, ...ids});

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                AppDimens.md,
                AppDimens.screenPadding,
                0,
              ),
              child: Row(
                children: [
                  const EtBackButton(),
                  const Spacer(),
                  if (unread > 0)
                    EtButton.ghost(
                      label: 'Tout lire',
                      onPressed: () => markRead(all.map((n) => n.id)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                AppDimens.lg,
                AppDimens.screenPadding,
                AppDimens.md,
              ),
              child: Text(
                'Notifications',
                style: AppTextStyles.headline.copyWith(fontSize: 28),
              ),
            ),
            Expanded(
              child: all.isEmpty
                  ? const Center(
                      child: EmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'Rien de neuf',
                        message:
                            'Tes rappels de cours et les nouvelles de '
                            'ta salle arriveront ici.',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.screenPadding,
                        0,
                        AppDimens.screenPadding,
                        AppDimens.xl,
                      ),
                      itemCount: all.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppDimens.sm),
                      itemBuilder: (_, i) {
                        final n = all[i];
                        final isRead = read.contains(n.id);
                        return EtCard(
                              onTap: () => markRead([n.id]),
                              color: isRead
                                  ? AppColors.surface
                                  : AppColors.navyTint,
                              padding: const EdgeInsets.all(AppDimens.md),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isRead
                                          ? AppColors.navyTint
                                          : AppColors.navy,
                                      borderRadius: BorderRadius.circular(
                                        AppDimens.radiusSm,
                                      ),
                                    ),
                                    child: Icon(
                                      n.icon,
                                      size: 20,
                                      color: isRead
                                          ? AppColors.navy
                                          : AppColors.accent,
                                    ),
                                  ),
                                  const SizedBox(width: AppDimens.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                n.title,
                                                style: AppTextStyles.cardTitle,
                                              ),
                                            ),
                                            Text(
                                              _ago(n.at),
                                              style: AppTextStyles.caption
                                                  .copyWith(fontSize: 12),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          n.body,
                                          style: AppTextStyles.caption.copyWith(
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .animate(delay: (40 * i).ms)
                            .fadeIn(duration: 300.ms)
                            .slideY(begin: 0.06);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
