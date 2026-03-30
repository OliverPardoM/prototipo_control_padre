import 'package:control_parental/features/profile/domain/provider/child_provider.dart';
import 'package:control_parental/features/profile/ui/widgets/child_avatar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:control_parental/features/profile/domain/model/child_model.dart';

class ChildProfileSelector extends StatelessWidget {
  final double avatarSize;
  final bool showNameInTitle;
  final VoidCallback? onAddChild;
  final VoidCallback? onChildSelected;

  const ChildProfileSelector({
    super.key,
    this.avatarSize = 44,
    this.showNameInTitle = true,
    this.onAddChild,
    this.onChildSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ChildProvider>(
      builder: (context, childProvider, _) {
        final selectedChild = childProvider.selectedChild;

        if (selectedChild == null) {
          return _buildEmptyState(context);
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showNameInTitle)
              _buildChildName(context, selectedChild, childProvider),
            const SizedBox(width: 8),
            _buildAvatarWithSelector(context, selectedChild, childProvider),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.person_add_outlined),
      onPressed: () {
        if (onAddChild != null) {
          onAddChild!();
        } else {
          _showAddChildDialog(context);
        }
      },
      tooltip: 'Agregar hijo',
    );
  }

  Widget _buildChildName(
    BuildContext context,
    Child child,
    ChildProvider provider,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () => _showProfileSelector(context, provider),
      borderRadius: BorderRadius.circular(20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            child.name,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.arrow_drop_down, size: 16, color: colorScheme.primary),
        ],
      ),
    );
  }

  Widget _buildAvatarWithSelector(
    BuildContext context,
    Child child,
    ChildProvider provider,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ChildAvatar(
          size: avatarSize,
          icon: _getAvatarIcon(child.avatarIndex),
          backgroundColor: colorScheme.primaryContainer,
          iconColor: colorScheme.onPrimaryContainer,
          selected: true,
          onTap: () => _showProfileSelector(context, provider),
        ),
        // Indicador de selector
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
            child: Icon(
              Icons.arrow_drop_down,
              size: avatarSize * 0.3,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showProfileSelector(
    BuildContext context,
    ChildProvider provider,
  ) async {
    final result = await showModalBottomSheet<Child?>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _ProfileSelectorSheet(
        provider: provider,
        onAddChild: onAddChild ?? () => _showAddChildDialog(context),
      ),
    );

    if (result != null) {
      provider.selectChild(result);
      onChildSelected?.call();
    }
  }

  void _showAddChildDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar hijo'),
        content: const Text('¿Quieres agregar un nuevo perfil?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Navegar a agregar hijo')),
              );
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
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
}

class _ProfileSelectorSheet extends StatelessWidget {
  final ChildProvider provider;
  final VoidCallback onAddChild;

  const _ProfileSelectorSheet({
    required this.provider,
    required this.onAddChild,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
                  Navigator.pop(context);
                  onAddChild();
                },
                icon: const Icon(Icons.add),
                label: const Text('Agregar'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...provider.children.map(
            (child) => _buildProfileOption(
              context: context,
              child: child,
              isActive: provider.selectedChild?.id == child.id,
              onTap: () => Navigator.pop(context, child),
            ),
          ),
          if (provider.children.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.child_care_outlined,
                      size: 64,
                      color: colorScheme.onSurfaceVariant,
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
                        onAddChild();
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
}
