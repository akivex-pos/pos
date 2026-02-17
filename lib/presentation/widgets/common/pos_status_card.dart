import 'package:flutter/material.dart';
import '../../../core/theme/design_system.dart';

enum PosStatusType {
  success,
  warning,
  error,
  info,
  neutral,
}

class PosStatusCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final PosStatusType status;
  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? trailing;

  const PosStatusCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.status,
    this.icon,
    this.onTap,
    this.trailing,
  });

  Color _getStatusColor() {
    switch (status) {
      case PosStatusType.success:
        return AppColors.success;
      case PosStatusType.warning:
        return AppColors.warning;
      case PosStatusType.error:
        return AppColors.error;
      case PosStatusType.info:
        return AppColors.primary;
      case PosStatusType.neutral:
        return AppColors.secondary;
    }
  }

  IconData _getDefaultIcon() {
    switch (status) {
      case PosStatusType.success:
        return Icons.check_circle_outline;
      case PosStatusType.warning:
        return Icons.warning_amber_outlined;
      case PosStatusType.error:
        return Icons.error_outline;
      case PosStatusType.info:
        return Icons.info_outline;
      case PosStatusType.neutral:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    final effectiveIcon = icon ?? _getDefaultIcon();

    return Semantics(
      button: onTap != null,
      label: '$title${subtitle != null ? ': $subtitle' : ''}',
      child: Card(
        elevation: AppShadows.elevation1,
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: AppRadius.shapeMd,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.radiusMd,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: statusColor,
                  width: 4,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Icon(
                    effectiveIcon,
                    size: 24,
                    color: statusColor,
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
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            subtitle!,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpacing.md),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
