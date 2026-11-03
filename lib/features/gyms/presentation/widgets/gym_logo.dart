import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../data/models/gym.dart';

/// Monogramme de l'enseigne, en attendant les vrais logos.
class GymLogo extends StatelessWidget {
  const GymLogo({super.key, required this.gym, this.size = 52});

  final Gym gym;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: gym.brandColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: gym.brandColor.withValues(alpha: 0.28)),
      ),
      child: Text(
        gym.initials,
        style: AppTextStyles.cardTitle.copyWith(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: gym.brandColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
