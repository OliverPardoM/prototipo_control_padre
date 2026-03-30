import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/features/notifications/domain/provider/notification_provider.dart';
import 'package:control_parental/features/time/domain/mocks/mock_time.dart';
import 'package:control_parental/features/time/ui/widgets/limit_configuration_modal.dart';
import 'package:control_parental/features/time/ui/widgets/sumary_card.dart';
import 'package:control_parental/features/time/ui/widgets/website_categories.dart';
import 'package:control_parental/features/time/ui/widgets/website_title.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ScreenTimePage extends StatefulWidget {
  const ScreenTimePage({super.key});

  @override
  State<ScreenTimePage> createState() => _ScreenTimePageState();
}

class _ScreenTimePageState extends State<ScreenTimePage> {
  int dailyLimitMinutes = 120;
  int usedToday = 50;
  List<Map<String, dynamic>> apps = MockTime.apps;
  List<Map<String, dynamic>> websites = MockTime.websites;
  Future<void> _openLimitsModal(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LimitsConfigModal(
        initialDailyLimit: dailyLimitMinutes,
        initialApps: apps,
        onSave: (newDailyLimit, newApps) {
          setState(() {
            dailyLimitMinutes = newDailyLimit;
            apps = newApps;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    int remaining = dailyLimitMinutes - usedToday;
    double usagePercentage = usedToday / dailyLimitMinutes;
    final customColors = Theme.of(context).extension<CustomColors>()!;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: customColors.background,
        appBar: AppBar(
          automaticallyImplyActions: false,
          title: Text(
            "Tiempo de uso",
            style: theme.textTheme.headlineLarge?.copyWith(
              /* color: colorScheme.onPrimary, */
              fontSize: AppTheme.textHeadline,
            ),
          ),
          backgroundColor: customColors.background,
          elevation: 0,
          foregroundColor: theme.colorScheme.onSurface,
          centerTitle: false,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Material(
                color: Colors.transparent, // elimina fondo y borde
                elevation: 0, // elimina sombra predeterminada del AppBar
                child: Container(
                  decoration: BoxDecoration(
                    color: customColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TabBar(
                    indicator: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicatorPadding: EdgeInsets.zero,
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: theme.colorScheme.primary,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                    unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      Tab(text: "Apps"),
                      Tab(text: "Sitios Web"),
                    ],
                  ),
                ),
              ),
            ),
          ),
          actions: [
            Consumer<NotificationProvider>(
              builder: (context, notifProvider, _) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      tooltip: 'Notificaciones',
                      onPressed: () =>
                          Navigator.pushNamed(context, '/notifications'),
                    ),
                    if (notifProvider.unreadCount > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${notifProvider.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => {Navigator.pushNamed(context, '/setting-limit')},
              tooltip: "Configurar límites",
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                // Acción de refrescar
              },
              tooltip: "Refrescar",
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SumaryCard(
                used: usedToday,
                limit: dailyLimitMinutes,
                remaining: remaining,
                percentage: usagePercentage,
              ),
              const SizedBox(height: 24),

              Expanded(
                child: TabBarView(
                  children: [
                    // Vista de Apps
                    _buildAppsView(context),

                    // Vista de Sitios Web
                    _buildWebsitesView(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Vista de Apps
  Widget _buildAppsView(BuildContext context) {
    return ListView(
      children: [
        _buildSectionHeader(context, "Apps más usadas", Icons.apps),
        const SizedBox(height: 12),
        _buildAppsGrid(context, apps),
      ],
    );
  }

  // Vista de Sitios Web
  Widget _buildWebsitesView(BuildContext context) {
    final theme = Theme.of(context);

    // Calcular tiempo total en sitios web
    int totalWebTime = websites.fold(
      0,
      (sum, site) => sum + (site["timeSpent"] as int),
    );

    return ListView(
      children: [
        _buildSectionHeader(context, "Sitios web visitados", Icons.public),
        const SizedBox(height: 12),

        // Tarjeta de resumen web
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Tiempo total en navegación",
                    style: theme.textTheme.titleMedium,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "$totalWebTime min",
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: totalWebTime / dailyLimitMinutes > 1
                    ? 1
                    : totalWebTime / dailyLimitMinutes,
                backgroundColor: Colors.grey.shade200,
                color: theme.colorScheme.primary,
                minHeight: 8,
              ),
              const SizedBox(height: 16),

              // Lista de sitios web
              ...websites.map((site) => WebsiteTitle(site: site)),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Categorías web
        _buildSectionHeader(
          context,
          "Categorías más visitadas",
          Icons.category,
        ),
        const SizedBox(height: 12),
        WebsiteCategories(),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: theme.colorScheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildAppsGrid(BuildContext context, List<Map<String, dynamic>> apps) {
    final theme = Theme.of(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: apps.length,
      itemBuilder: (context, index) {
        final app = apps[index];
        final isBlocked = app["limit"] == 0;
        final percentage = app["limit"] > 0
            ? (app["limit"] / 120).clamp(0.0, 1.0)
            : 0.0;

        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (app["color"] as Color).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(app["icon"], size: 28, color: app["color"]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      app["name"],
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isBlocked
                            ? Colors.red.withOpacity(0.1)
                            : theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isBlocked ? "Bloqueado" : "${app["limit"]} min",
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isBlocked
                              ? Colors.red
                              : theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isBlocked)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 40,
                    height: 40,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Center(
                          child: Text(
                            "${(percentage * 100).toInt()}%",
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        CircularProgressIndicator(
                          value: percentage,
                          strokeWidth: 3,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            app["color"],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
