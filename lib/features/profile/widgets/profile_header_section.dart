import 'package:flutter/material.dart';

class ProfileHeaderSection extends StatelessWidget {
  const ProfileHeaderSection({
    super.key,
    required this.userName,
    this.avatarPath,
    this.avatarRadius = 56,
  });

  final String userName;
  final String? avatarPath;
  final double avatarRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = userName.trim().isEmpty ? 'User Name' : userName.trim();
    final hasAvatar = avatarPath != null && avatarPath!.trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: avatarRadius * 2,
          height: avatarRadius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.surfaceContainerHighest,
          ),
          clipBehavior: Clip.antiAlias,
          child: hasAvatar
              ? Image.asset(
                  avatarPath!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      _AvatarFallback(radius: avatarRadius),
                )
              : _AvatarFallback(radius: avatarRadius),
        ),
        const SizedBox(height: 14),
        Text(
          displayName,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.person,
        size: radius * 0.9,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
