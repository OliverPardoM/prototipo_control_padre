import 'package:control_parental/features/time/ui/widgets/website_detail_modal.dart';
import 'package:flutter/material.dart';

class WebsiteTitle extends StatelessWidget {
  final Map<String, dynamic> site;
  const WebsiteTitle({super.key, required this.site});

  void _showWebsiteDetails(BuildContext context, Map<String, dynamic> website) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WebsiteDetailsModal(website: website),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOverLimit = site["timeSpent"] > site["limit"];
    final progress = (site["timeSpent"] / site["limit"]).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: () => _showWebsiteDetails(context, site),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOverLimit
                ? Colors.red.withOpacity(0.3)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            // Icono o favicon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (site["color"] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  site["favicon"] != null &&
                      site["favicon"].toString().startsWith('http')
                  ? Image.network(
                      site["favicon"],
                      width: 24,
                      height: 24,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(site["icon"], color: site["color"], size: 24),
                    )
                  : Icon(site["icon"], color: site["color"], size: 24),
            ),
            const SizedBox(width: 12),

            // Información del sitio
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          site["name"],
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        site["url"],
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Barra de progreso
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isOverLimit ? Colors.red : site["color"],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "${site["timeSpent"]}/${site["limit"]} min",
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isOverLimit
                              ? Colors.red
                              : Colors.grey.shade600,
                          fontWeight: isOverLimit
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
