import 'package:flutter/material.dart';

class ChildAvatar extends StatelessWidget {
  final double size;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final bool selected;
  final VoidCallback? onTap;
  final ImageProvider? image;

  const ChildAvatar({
    super.key,
    this.size = 70,
    this.icon = Icons.child_care,
    this.backgroundColor = const Color(0xFFE3F2FD),
    this.iconColor = Colors.blue,
    this.selected = false,
    this.onTap,
    this.image,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: image == null ? backgroundColor : null,
        image: image != null
            ? DecorationImage(image: image!, fit: BoxFit.cover)
            : null,
        border: selected
            ? Border.all(color: Theme.of(context).colorScheme.primary, width: 3)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: image == null
          ? Icon(icon, size: size * 0.45, color: iconColor)
          : null,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: avatar);
    }

    return avatar;
  }
}
