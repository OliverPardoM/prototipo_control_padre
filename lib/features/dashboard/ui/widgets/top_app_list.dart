// lib/features/activity_report/widgets/top_apps_list.dart

import 'package:control_parental/features/dashboard/domain/models/activity_report.dart';
import 'package:flutter/material.dart';

class TopAppsList extends StatelessWidget {
  final ActivityReport report;

  const TopAppsList({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final stats = report.appStats;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Encabezado
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Aplicaciones más usadas', style: textTheme.titleLarge),
                Icon(Icons.apps_rounded, color: colorScheme.primary, size: 22),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${stats.length} aplicaciones activas',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 16),

            // ── Lista de apps
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: stats.length,
              separatorBuilder: (_, __) => Divider(
                height: 24,
                thickness: 1,
                color: colorScheme.outline.withOpacity(0.5),
              ),
              itemBuilder: (context, index) {
                final stat = stats[index];
                return _AppUsageItem(stat: stat, rank: index + 1);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Ítem individual de una app en la lista de uso
class _AppUsageItem extends StatelessWidget {
  final AppUsageStat stat;
  final int rank;

  const _AppUsageItem({required this.stat, required this.rank});

  Color _rankColor(BuildContext context, int rank) {
    return switch (rank) {
      1 => const Color(0xFFFFB300), // Oro
      2 => const Color(0xFF90A4AE), // Plata
      3 => const Color(0xFF8D6E63), // Bronce
      _ => Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final rankColor = _rankColor(context, rank);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // ── Icono de la app (asset PNG)
            SizedBox(
              width: 44,
              height: 44,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(stat.iconAsset, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),

            // ── Nombre y tiempo
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stat.appName,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stat.formattedTime,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),

            // ── Porcentaje + rango
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${stat.percentage.toStringAsFixed(1)}%',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: rankColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: rankColor.withOpacity(0.5)),
                  ),
                  child: Center(
                    child: Text(
                      '#$rank',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: rankColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),

        // ── Barra de progreso
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: stat.percentage / 100),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: colorScheme.surface,
                valueColor: AlwaysStoppedAnimation<Color>(
                  colorScheme.primary.withOpacity(0.8),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
