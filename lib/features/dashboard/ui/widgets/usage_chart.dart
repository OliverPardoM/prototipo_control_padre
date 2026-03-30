import 'package:control_parental/features/dashboard/domain/models/activity_report.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

const List<Color> _chartColors = [
  Color(0xFF0288D1),
  Color(0xFF00ACC1),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFFE53935),
  Color(0xFF8E24AA),
];

class UsageChartCard extends StatefulWidget {
  final ActivityReport report;

  const UsageChartCard({super.key, required this.report});

  @override
  State<UsageChartCard> createState() => _UsageChartCardState();
}

class _UsageChartCardState extends State<UsageChartCard> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final stats = widget.report.appStats;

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
                Text('Uso por aplicación', style: textTheme.titleLarge),
                Icon(
                  Icons.bar_chart_rounded,
                  color: colorScheme.primary,
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Porcentaje de tiempo por app',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 24),

            // ── Gráfico de barras
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  maxY: 100,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) =>
                          colorScheme.surface.withOpacity(0.95),
                      tooltipBorder: BorderSide(
                        color: colorScheme.outline,
                        width: 1,
                      ),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final app = stats[groupIndex];
                        return BarTooltipItem(
                          '${app.appName}\n${app.percentage.toStringAsFixed(1)}%',
                          TextStyle(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                    touchCallback: (event, response) {
                      setState(() {
                        _touchedIndex =
                            response?.spot?.touchedBarGroupIndex ?? -1;
                      });
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 25,
                        reservedSize: 36,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}%',
                            style: TextStyle(
                              color: colorScheme.onSurface.withOpacity(0.5),
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= stats.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: Image.asset(
                                stats[index].iconAsset,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.apps_rounded,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 25,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: colorScheme.outline.withOpacity(0.5),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(stats.length, (index) {
                    final stat = stats[index];
                    final isTouched = index == _touchedIndex;
                    final barColor = _chartColors[index % _chartColors.length];

                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: stat.percentage,
                          color: isTouched
                              ? barColor
                              : barColor.withOpacity(0.75),
                          width: isTouched ? 26 : 22,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(6),
                            topRight: Radius.circular(6),
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: 100,
                            color: colorScheme.surface,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
              ),
            ),
            const SizedBox(height: 16),

            // ── Leyenda
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: List.generate(stats.length, (index) {
                final stat = stats[index];
                final color = _chartColors[index % _chartColors.length];
                return _LegendItem(
                  color: color,
                  label: stat.appName,
                  percentage: stat.percentage,
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ítem de leyenda del gráfico
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double percentage;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          '$label (${percentage.toStringAsFixed(1)}%)',
          style: TextStyle(
            fontSize: 11,
            color: colorScheme.onSurface.withOpacity(0.75),
          ),
        ),
      ],
    );
  }
}
