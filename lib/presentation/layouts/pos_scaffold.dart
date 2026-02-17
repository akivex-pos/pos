import 'package:flutter/material.dart';
import '../../core/theme/design_system.dart';

class PosScaffold extends StatelessWidget {
  final Widget body;
  final String title;
  final List<PosNavigationItem> navigationItems;
  final int selectedIndex;
  final ValueChanged<int>? onNavigationChanged;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showBackButton;

  const PosScaffold({
    super.key,
    required this.body,
    required this.title,
    required this.navigationItems,
    this.selectedIndex = 0,
    this.onNavigationChanged,
    this.actions,
    this.floatingActionButton,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        final isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 1024;

        if (isDesktop) {
          return _buildDesktopLayout(context);
        } else if (isTablet) {
          return _buildTabletLayout(context);
        } else {
          return _buildMobileLayout(context);
        }
      },
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _PosNavigationRail(
            items: navigationItems,
            selectedIndex: selectedIndex,
            onDestinationSelected: onNavigationChanged,
            extended: true,
          ),
          Expanded(
            child: Column(
              children: [
                _PosTopBar(
                  title: title,
                  actions: actions,
                  showBackButton: showBackButton,
                ),
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: body,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: floatingActionButton,
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _PosNavigationRail(
            items: navigationItems,
            selectedIndex: selectedIndex,
            onDestinationSelected: onNavigationChanged,
            extended: false,
          ),
          Expanded(
            child: Column(
              children: [
                _PosTopBar(
                  title: title,
                  actions: actions,
                  showBackButton: showBackButton,
                ),
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: body,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: floatingActionButton,
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
        leading: showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: Container(
        color: AppColors.background,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: body,
      ),
      bottomNavigationBar: navigationItems.isNotEmpty
          ? NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: onNavigationChanged,
              destinations: navigationItems
                  .map((item) => NavigationDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.selectedIcon ?? item.icon),
                        label: item.label,
                      ))
                  .toList(),
            )
          : null,
      floatingActionButton: floatingActionButton,
    );
  }
}

class PosNavigationItem {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  const PosNavigationItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });
}

class _PosNavigationRail extends StatelessWidget {
  final List<PosNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final bool extended;

  const _PosNavigationRail({
    required this.items,
    required this.selectedIndex,
    this.onDestinationSelected,
    required this.extended,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          right: BorderSide(
            color: AppColors.outline,
            width: 1,
          ),
        ),
      ),
      child: NavigationRail(
        extended: extended,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        labelType: extended
            ? NavigationRailLabelType.none
            : NavigationRailLabelType.all,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withOpacity(0.1),
        selectedIconTheme: const IconThemeData(
          color: AppColors.primary,
          size: 24,
        ),
        unselectedIconTheme: const IconThemeData(
          color: AppColors.textSecondary,
          size: 24,
        ),
        selectedLabelTextStyle: AppTypography.labelMedium.copyWith(
          color: AppColors.primary,
        ),
        unselectedLabelTextStyle: AppTypography.labelMedium.copyWith(
          color: AppColors.textSecondary,
        ),
        destinations: items
            .map((item) => NavigationRailDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.selectedIcon ?? item.icon),
                  label: Text(item.label),
                ))
            .toList(),
      ),
    );
  }
}

class _PosTopBar extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;

  const _PosTopBar({
    required this.title,
    this.actions,
    required this.showBackButton,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.outline,
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
      ),
      child: Row(
        children: [
          if (showBackButton) ...[
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
              color: AppColors.textPrimary,
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Text(
            title,
            style: AppTypography.titleLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}
