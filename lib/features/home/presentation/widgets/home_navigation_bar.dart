import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class HomeNavigationBar extends StatelessWidget {
  const HomeNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _items = [
    (Icons.home_outlined, Icons.home_outlined, 'Home'),
    (Icons.search, Icons.search, 'Disciplinas'),
    (Icons.chat_bubble_outline, Icons.chat_bubble, 'Comunidade'),
    (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Meu painel'),
  ];

  @override
  Widget build(BuildContext context) => Material(
    elevation: 8,
    shadowColor: Colors.black26,
    color: AppColors.surface,
    clipBehavior: Clip.antiAlias,
    child: NavigationBar(
      height: 74,
      backgroundColor: AppColors.surface,
      indicatorColor: const Color(0xFFEAF0FF),
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.body,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      destinations: [
        for (final (icon, selected, label) in _items)
          NavigationDestination(
            icon: Icon(icon, color: AppColors.body, size: 21),
            selectedIcon: Icon(
              selected,
              color: AppColors.primary,
              size: 21,
            ),
            label: label,
          ),
      ],
    ),
  );
}
