// lib/features/dashboard/ui/pages/dashbord.dart

import 'package:control_parental/core/theme/app_theme.dart';
import 'package:control_parental/features/dashboard/domain/provider/activity_report_provider.dart';
import 'package:control_parental/features/dashboard/ui/widgets/activity_history_card.dart';
import 'package:control_parental/features/dashboard/ui/widgets/activity_report_filter.dart';
import 'package:control_parental/features/dashboard/ui/widgets/report_sumary_card.dart';
import 'package:control_parental/features/dashboard/ui/widgets/top_app_list.dart';
import 'package:control_parental/features/dashboard/ui/widgets/usage_chart.dart';
import 'package:control_parental/features/profile/domain/model/child_model.dart';
import 'package:control_parental/features/profile/domain/provider/child_provider.dart';
import 'package:control_parental/features/profile/ui/widgets/child_avatar.dart';
import 'package:control_parental/features/notifications/domain/provider/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ActivityReportView extends StatelessWidget {
  const ActivityReportView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = theme.extension<CustomColors>()!;

    return Scaffold(
      backgroundColor: customColors.background,
      appBar: _buildAppBar(context),
      body: const _ReportBody(),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final customColors = theme.extension<CustomColors>()!;

    return AppBar(
      backgroundColor: customColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      title: Consumer<ChildProvider>(
        builder: (context, childProvider, _) {
          final selectedChild = childProvider.selectedChild;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reporte de actividad',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: AppTheme.textHeadline,
                ),
              ),
              if (selectedChild != null)
                InkWell(
                  onTap: () => _showProfileSelector(context, childProvider),
                  borderRadius: BorderRadius.circular(20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        selectedChild.name,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_drop_down,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                    ],
                  ),
                )
              else
                Text(
                  'Dispositivo de tu hijo/a',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
            ],
          );
        },
      ),
      toolbarHeight: 72,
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
        // ── Avatar del hijo (tu código original sin cambios) ──────────
        Consumer<ChildProvider>(
          builder: (context, childProvider, _) {
            final selectedChild = childProvider.selectedChild;

            if (selectedChild == null) {
              return IconButton(
                icon: const Icon(Icons.person_add_outlined),
                onPressed: () => _navigateToAddChild(context),
              );
            }

            return Stack(
              clipBehavior: Clip.none,
              children: [
                ChildAvatar(
                  size: 44,
                  icon: _getAvatarIcon(selectedChild.avatarIndex),
                  backgroundColor: colorScheme.primaryContainer,
                  iconColor: colorScheme.onPrimaryContainer,
                  selected: true,
                  onTap: () => _showProfileSelector(context, childProvider),
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.arrow_drop_down,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ── Todo lo demás sin ningún cambio ──────────────────────────────────────

  void _showProfileSelector(BuildContext context, ChildProvider childProvider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Seleccionar hijo',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, '/son-profile');
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...childProvider.children.map(
                (child) => _buildProfileOption(
                  context: context,
                  child: child,
                  isActive: childProvider.selectedChild?.id == child.id,
                  onTap: () {
                    childProvider.selectChild(child);
                    Navigator.pop(context);
                  },
                ),
              ),
              if (childProvider.children.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.child_care_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay hijos agregados',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _navigateToAddChild(context);
                          },
                          child: const Text('Agregar primer hijo'),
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

  Widget _buildProfileOption({
    required BuildContext context,
    required Child child,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: ChildAvatar(
        size: 48,
        icon: _getAvatarIcon(child.avatarIndex),
        backgroundColor: colorScheme.primaryContainer,
        iconColor: colorScheme.onPrimaryContainer,
        selected: isActive,
      ),
      title: Text(
        child.name,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        '${child.age} años${child.deviceName != null ? ' · ${child.deviceName}' : ''}',
      ),
      trailing: isActive
          ? Icon(Icons.check_circle, color: colorScheme.primary)
          : null,
      onTap: onTap,
    );
  }

  IconData _getAvatarIcon(int avatarIndex) {
    switch (avatarIndex) {
      case 0:
        return Icons.child_care;
      case 1:
        return Icons.sports_soccer;
      case 2:
        return Icons.palette;
      case 3:
        return Icons.music_note;
      case 4:
        return Icons.auto_stories;
      default:
        return Icons.child_care;
    }
  }

  void _navigateToAddChild(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navegar a pantalla para agregar hijo')),
    );
  }
}

// ── _ReportBody, _ReportContent, _LoadingSkeleton, _SkeletonCard ─────────────
// Sin ningún cambio respecto a tu código original

class _ReportBody extends StatelessWidget {
  const _ReportBody();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityReportProvider>();

    return Column(
      children: [
        const SizedBox(height: 12),
        const PeriodFilter(),
        const SizedBox(height: 16),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: provider.isLoading
                ? const _LoadingSkeleton(key: ValueKey('loading'))
                : _ReportContent(
                    key: ValueKey(provider.selectedPeriod),
                    report: provider.currentReport,
                  ),
          ),
        ),
      ],
    );
  }
}

class _ReportContent extends StatelessWidget {
  final report;
  const _ReportContent({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ReportSummaryCard(report: report),
        const SizedBox(height: 16),
        UsageChartCard(report: report),
        const SizedBox(height: 16),
        TopAppsList(report: report),
        const SizedBox(height: 16),
        ActivityHistoryCard(report: report),
      ],
    );
  }
}

class _LoadingSkeleton extends StatefulWidget {
  const _LoadingSkeleton({super.key});

  @override
  State<_LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<_LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animation = Tween<double>(
      begin: 0.3,
      end: 0.7,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            _SkeletonCard(
              height: 280,
              color: colorScheme.outline.withOpacity(_animation.value),
            ),
            const SizedBox(height: 16),
            _SkeletonCard(
              height: 240,
              color: colorScheme.outline.withOpacity(_animation.value),
            ),
            const SizedBox(height: 16),
            _SkeletonCard(
              height: 320,
              color: colorScheme.outline.withOpacity(_animation.value),
            ),
          ],
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final double height;
  final Color color;

  const _SkeletonCard({required this.height, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
