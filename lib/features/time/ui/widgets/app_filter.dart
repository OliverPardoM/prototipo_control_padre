import 'package:control_parental/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AppsFilterTabs extends StatefulWidget {
  final Function(String filter)? onFilterChanged;

  const AppsFilterTabs({super.key, this.onFilterChanged});

  @override
  State<AppsFilterTabs> createState() => _AppsFilterTabsState();
}

class _AppsFilterTabsState extends State<AppsFilterTabs> {
  final List<String> _filters = [
    "Todos",
    "Disponibles",
    "Bloqueados",
    "Mas utilizados",
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(
          _filters.length,
          (index) => Padding(
            padding: const EdgeInsets.only(right: 10),
            child: _tab(context, _filters[index], index),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, String title, int index) {
    final theme = Theme.of(context);
    final bool active = _selectedIndex == index;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });

        widget.onFilterChanged?.call(title);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: active ? theme.colorScheme.primary : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: active ? Colors.white : theme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
