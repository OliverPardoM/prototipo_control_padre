import 'package:control_parental/core/widgets/buttons/custom_button.dart';
import 'package:flutter/material.dart';

class WebsiteDetailsModal extends StatelessWidget {
  final Map<String, dynamic> website;

  const WebsiteDetailsModal({super.key, required this.website});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: (website["color"] as Color).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          website["icon"],
                          size: 32,
                          color: website["color"],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              website["name"],
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              website["url"],
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Estadísticas
                  _buildDetailCard(
                    context,
                    "Tiempo hoy",
                    "${website["timeSpent"]} min",
                    Icons.timer,
                    website["color"],
                  ),
                  const SizedBox(height: 12),
                  _buildDetailCard(
                    context,
                    "Límite diario",
                    "${website["limit"]} min",
                    Icons.hourglass_empty,
                    website["color"],
                  ),
                  const SizedBox(height: 12),
                  _buildDetailCard(
                    context,
                    "Promedio diario",
                    "${(website["timeSpent"] * 0.8).toInt()} min",
                    Icons.trending_up,
                    website["color"],
                  ),

                  const SizedBox(height: 24),

                  // Historial semanal
                  Text(
                    "Historial semanal",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  ...List.generate(7, (index) {
                    final day = DateTime.now().subtract(
                      Duration(days: 6 - index),
                    );
                    final dayName = _getDayName(day);
                    final randomTime =
                        (website["timeSpent"] * (0.5 + index * 0.1)).toInt();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 40,
                            child: Text(
                              dayName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: (randomTime / website["limit"]).clamp(
                                0.0,
                                1.0,
                              ),
                              minHeight: 8,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                website["color"],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text("$randomTime min"),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Botones de acción
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    variant: AppButtonVariant.outline,
                    onPressed: () => Navigator.pop(context),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [const Icon(Icons.close), const Text("Cerrar")],
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: AppButton(
                    variant: AppButtonVariant.destructive,
                    onPressed: () {
                      Navigator.pop(context);
                      _showBlockOptions(context);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.block),
                        const Text("Bloquear"),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: Colors.grey.shade600)),
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getDayName(DateTime date) {
    const days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    return days[date.weekday - 1];
  }

  void _showBlockOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Bloquear ${website["name"]}"),
        content: const Text("¿Qué acción deseas realizar?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("${website["name"]} bloqueado por hoy"),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text("Bloquear hoy"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("${website["name"]} bloqueado permanentemente"),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text("Bloquear siempre"),
          ),
        ],
      ),
    );
  }
}
