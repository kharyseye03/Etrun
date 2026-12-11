import 'package:flutter/material.dart';

import '../../core/constants/constants.dart';

/// Champ de saisie : libellé au-dessus, fond blanc, contour navy au focus,
/// tuile d'icône ou préfixe à gauche.
class EtTextField extends StatefulWidget {
  const EtTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType,
    this.obscure = false,
    this.prefixIcon,
    this.prefixText,
    this.iconTint = AppColors.navyTint,
    this.textInputAction,
    this.onChanged,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscure;
  final IconData? prefixIcon;

  /// Préfixe en pastille navy, comme l'indicatif « +221 ».
  final String? prefixText;

  /// Fond de la tuile d'icône.
  final Color iconTint;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  State<EtTextField> createState() => _EtTextFieldState();
}

class _EtTextFieldState extends State<EtTextField> {
  late final _controller = widget.controller ?? TextEditingController();
  late bool _hidden = widget.obscure;

  static const _radius = AppDimens.radiusMd + 2;

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(_radius),
    borderSide: BorderSide(color: color, width: width),
  );

  bool get _dark => Theme.of(context).brightness == Brightness.dark;

  Widget? get _prefix {
    final Widget? tile = widget.prefixText != null
        ? Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
            decoration: BoxDecoration(
              color: _dark ? AppColors.inkRaised : AppColors.navy,
              borderRadius: BorderRadius.circular(11),
            ),
            // widthFactor 1 : la pastille épouse son texte au lieu de
            // prendre toute la largeur du champ.
            child: Center(
              widthFactor: 1,
              child: Text(
                widget.prefixText!,
                style: AppTextStyles.button.copyWith(
                  fontSize: 15,
                  color: _dark ? AppColors.lime : AppColors.accent,
                ),
              ),
            ),
          )
        : widget.prefixIcon != null
        ? Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _dark ? AppColors.inkRaised : widget.iconTint,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              widget.prefixIcon,
              size: 18,
              color: _dark ? AppColors.inkText : AppColors.navy,
            ),
          )
        : null;
    if (tile == null) return null;
    return Padding(
      padding: const EdgeInsets.only(left: AppDimens.sm, right: AppDimens.md),
      child: tile,
    );
  }

  Widget? get _suffix {
    if (!widget.obscure) return null;
    return IconButton(
      onPressed: () => setState(() => _hidden = !_hidden),
      icon: Icon(
        _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: _dark ? AppColors.inkMuted : AppColors.textSecondary,
        size: 20,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: _dark ? AppColors.inkText : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimens.xs + 2),
        TextField(
          controller: _controller,
          keyboardType: widget.keyboardType,
          obscureText: _hidden,
          textInputAction: widget.textInputAction,
          style: _dark
              ? AppTextStyles.body.copyWith(color: AppColors.inkText)
              : AppTextStyles.body,
          cursorColor: _dark ? AppColors.lime : AppColors.navy,
          onChanged: (v) {
            widget.onChanged?.call(v);
          },
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: _dark
                ? AppTextStyles.body.copyWith(color: AppColors.inkMuted)
                : null,
            filled: true,
            fillColor: _dark ? AppColors.inkCard : AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimens.md + 2,
              vertical: AppDimens.lg,
            ),
            border: _border(
              _dark ? AppColors.inkRaised : AppColors.border,
              1.5,
            ),
            enabledBorder: _border(
              _dark ? AppColors.inkRaised : AppColors.border,
              1.5,
            ),
            focusedBorder: _border(_dark ? AppColors.lime : AppColors.navy, 2),
            prefixIcon: _prefix,
            prefixIconConstraints: const BoxConstraints(minHeight: 36),
            suffixIcon: _suffix,
            suffixIconConstraints: const BoxConstraints(minHeight: 22),
          ),
        ),
      ],
    );
  }
}
