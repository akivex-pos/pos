import 'package:flutter/material.dart';
import '../../../core/theme/design_system.dart';

enum PosAlertType {
  success,
  warning,
  error,
  info,
}

class PosAlertCard extends StatelessWidget {
  final String title;
  final String? message;
  final PosAlertType type;
  final IconData? icon;
  final VoidCallback? onDismiss;
  final List<Widget>? actions;

  const PosAlertCard({
    super.key,
    required this.title,
    this.message,
    required this.type,
    this.icon,
    this.onDismiss,
    this.actions,
  });

  Color _getAlertColor() {
    switch (type) {
      case PosAlertType.success:
        return AppColors.success;
      case PosAlertType.warning:
        return AppColors.warning;
      case PosAlertType.error:
        return AppColors.error;
      case PosAlertType.info:
        return AppColors.primary;
    }
  }

  Color _getBackgroundColor() {
    final color = _getAlertColor();
    return color.withOpacity(0.1);
  }

  IconData _getDefaultIcon() {
    switch (type) {
      case PosAlertType.success:
        return Icons.check_circle;
      case PosAlertType.warning:
        return Icons.warning;
      case PosAlertType.error:
        return Icons.error;
      case PosAlertType.info:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final alertColor = _getAlertColor();
    final backgroundColor = _getBackgroundColor();
    final effectiveIcon = icon ?? _getDefaultIcon();

    return Semantics(
      liveRegion: true,
      label: '$title${message != null ? ': $message' : ''}',
      child: Card(
        elevation: AppShadows.elevation2,
        color: backgroundColor,
        surfaceTintColor: Colors.transparent,
        shape: AppRadius.shapeMd,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    effectiveIcon,
                    size: 24,
                    color: alertColor,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (message != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            message!,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onDismiss != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        size: 20,
                      ),
                      color: AppColors.textSecondary,
                      onPressed: onDismiss,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                  ],
                ],
              ),
              if (actions != null && actions!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
