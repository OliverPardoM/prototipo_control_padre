import 'package:control_parental/features/dashboard/domain/models/activity_report.dart';
import 'package:control_parental/features/dashboard/domain/provider/activity_report_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PeriodFilter extends StatelessWidget {
  const PeriodFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityReportProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: ReportPeriod.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final period = ReportPeriod.values[index];
          final isSelected = provider.selectedPeriod == period;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: ChoiceChip(
              label: Text(period.label),
              selected: isSelected,
              onSelected: (_) => provider.setPeriod(period),
              selectedColor: colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 13,
              ),
              side: BorderSide(
                color: isSelected ? colorScheme.primary : colorScheme.outline,
                width: 1,
              ),
              backgroundColor: colorScheme.surface,
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
          );
        },
      ),
    );
  }
}
