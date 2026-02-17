import 'package:flutter/material.dart';
import '../../../core/theme/design_system.dart';

class PosActionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool enabled;

  const PosActionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.iconColor,
    this.backgroundColor,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBackgroundColor = backgroundColor ?? AppColors.surface;
    final effectiveIconColor = iconColor ?? AppColors.primary;
    final isInteractive = onTap != null && enabled;

    return Semantics(
      button: true,
      enabled: isInteractive,
      label: title,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: Card(
          elevation: AppShadows.elevation1,
          color: effectiveBackgroundColor,
          surfaceTintColor: Colors.transparent,
          shape: AppRadius.shapeMd,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isInteractive ? onTap : null,
            borderRadius: AppRadius.radiusMd,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: effectiveIconColor.withOpacity(0.1),
                      borderRadius: AppRadius.radiusMd,
                    ),
                    child: Icon(
                      icon,
                      size: 32,
                      color: effectiveIconColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    title,
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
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
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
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
