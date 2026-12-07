import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';

/// Compte à rebours jusqu'au renouvellement du QR, puis appelle
/// [onExpired] pour en demander un nouveau.
class QrValidityBar extends StatefulWidget {
  const QrValidityBar({
    super.key,
    required this.refreshAfter,
    required this.lifetime,
    required this.onExpired,
  });

  final DateTime refreshAfter;
  final Duration lifetime;
  final VoidCallback onExpired;

  @override
  State<QrValidityBar> createState() => _QrValidityBarState();
}

class _QrValidityBarState extends State<QrValidityBar> {
  late Timer _timer;
  Duration _left = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _tick() {
    final left = widget.refreshAfter.difference(DateTime.now());
    if (left.isNegative) {
      widget.onExpired();
      return;
    }
    setState(() => _left = left);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seconds = _left.inSeconds + 1;

    // Pastille sur fond navy (carte d'accès plein écran).
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.cloud.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        border: Border.all(color: AppColors.cloud.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.shield_outlined, size: 15, color: AppColors.accent),
          const SizedBox(width: 7),
          Text(
            'Code sécurisé · nouveau dans ${seconds}s',
            style: AppTextStyles.caption.copyWith(
              fontSize: 13,
              color: AppColors.cloud.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
