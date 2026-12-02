import 'dart:io';

import 'package:material_ui/material_ui.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    super.key,
    required this.imagePath,
    this.size = 170,
    this.gender,
  });

  final String? imagePath;
  final int? gender;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final String? validPath = _normalizeImagePath(imagePath);

    final Widget placeholder = _buildPlaceholder(colorScheme);

    return Container(
      width: size,
      height: size * 1.15,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.5),
        child: validPath != null
            ? Image.file(
                File(validPath),
                key: ValueKey('$validPath-$gender'),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => placeholder,
              )
            : placeholder,
      ),
    );
  }

  String? _normalizeImagePath(String? path) {
    if (path == null) return null;
    final trimmed = path.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Widget _buildPlaceholder(ColorScheme colorScheme) {
    final IconData iconData = switch (gender) {
      0 => Icons.person,
      _ => Icons.person_2,
    };

    return Center(
      child: Icon(iconData, size: size * 0.5, color: colorScheme.primary),
    );
  }
}
