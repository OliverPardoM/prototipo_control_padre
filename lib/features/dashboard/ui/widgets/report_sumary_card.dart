// lib/features/activity_report/widgets/report_summary_card.dart

import 'package:control_parental/features/dashboard/domain/models/activity_report.dart';
import 'package:flutter/material.dart';

/// Card de resumen de actividad.
/// Muestra el tiempo total usado, el límite diario, el tiempo restante
/// y un indicador visual del porcentaje de uso.
class ReportSummaryCard extends StatelessWidget {
  final ActivityReport report;

  const ReportSummaryCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isExceeded = report.isLimitExceeded;

    // Color del indicador según estado
    final indicatorColor = isExceeded
        ? colorScheme.error
        : report.usagePercentage > 0.8
        ? Colors.orange.shade600
        : Colors.green.shade500;

    final statusLabel = isExceeded
        ? '¡Límite superado!'
        : report.usagePercentage > 0.8
        ? 'Casi al límite'
        : 'Dentro del límite';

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    'Resumen de actividad',
                    style: textTheme.titleLarge,
                    softWrap: true,
                  ),
                ),
                const SizedBox(width: 8),
                _StatusBadge(label: statusLabel, color: indicatorColor),
              ],
            ),
            const SizedBox(height: 20),

            // ── Indicador circular de uso
            Center(
              child: _UsageCircularIndicator(
                percentage: report.usagePercentage,
                color: indicatorColor,
                totalUsage: report.formattedTotalUsage,
                limitLabel: 'de ${report.formattedDailyLimit}',
              ),
            ),
            const SizedBox(height: 24),

            // ── Estadísticas en fila
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    icon: Icons.timer_outlined,
                    label: 'Tiempo usado',
                    value: report.formattedTotalUsage,
                    color: colorScheme.primary,
                  ),
                ),
                Container(width: 1, height: 48, color: colorScheme.outline),
                Expanded(
                  child: _StatItem(
                    icon: Icons.hourglass_bottom_outlined,
                    label: 'Tiempo restante',
                    value: report.formattedRemaining,
                    color: indicatorColor,
                  ),
                ),
                Container(width: 1, height: 48, color: colorScheme.outline),
                Expanded(
                  child: _StatItem(
                    icon: Icons.lock_clock_outlined,
                    label: 'Límite diario',
                    value: report.formattedDailyLimit,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Sub-widgets internos del ReportSummaryCard
// ─────────────────────────────────────────────

/// Indicador circular animado de porcentaje de uso
class _UsageCircularIndicator extends StatelessWidget {
  final double percentage;
  final Color color;
  final String totalUsage;
  final String limitLabel;

  const _UsageCircularIndicator({
    required this.percentage,
    required this.color,
    required this.totalUsage,
    required this.limitLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Fondo del círculo
          SizedBox(
            width: 160,
            height: 160,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 14,
              color: colorScheme.surface,
              strokeCap: StrokeCap.round,
            ),
          ),
          // Progreso animado
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: percentage),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return SizedBox(
                width: 160,
                height: 160,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 14,
                  color: color,
                  strokeCap: StrokeCap.round,
                ),
              );
            },
          ),
          // Texto central
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                totalUsage,
                style: textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              Text(
                limitLabel,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${(percentage * 100).toStringAsFixed(0)}%',
                style: textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Ítem individual de estadística
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurface.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Badge de estado con color dinámico
class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
