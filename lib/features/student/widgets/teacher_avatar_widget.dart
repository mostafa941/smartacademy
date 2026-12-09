import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Displays a teacher's circular photo (or gradient initial fallback) and
/// optionally handles taps to open the teacher's profile page.
class TeacherAvatarWidget extends StatelessWidget {
  final String? name;
  final String? photoUrl;
  final double size;
  final VoidCallback? onTap;

  const TeacherAvatarWidget({
    super.key,
    this.name,
    this.photoUrl,
    this.size = 44,
    this.onTap,
  });

  static const List<List<Color>> _palettes = [
    [Color(0xFF6B4EFF), Color(0xFF9B6BFF)],
    [Color(0xFF724F96), Color(0xFF34AADC)],
    [Color(0xFF34C759), Color(0xFF30D158)],
    [Color(0xFFFF9500), Color(0xFFFFCC00)],
    [Color(0xFFFF2D55), Color(0xFFFF6B81)],
    [Color(0xFF5AC8FA), Color(0xFF724F96)],
    [Color(0xFFAF52DE), Color(0xFFDA8FFF)],
  ];

  @override
  Widget build(BuildContext context) {
    final trimmedPhoto = photoUrl?.trim() ?? '';
    final bool hasPhoto = trimmedPhoto.isNotEmpty;
    final trimmedName = name?.trim() ?? '';
    final String initial = trimmedName.isNotEmpty ? trimmedName[0] : 'م';
    final colors = _palettes[initial.codeUnitAt(0) % _palettes.length];

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: hasPhoto
            ? null
            : LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        border: onTap != null
            ? Border.all(
                color: const Color(0xFF724F96).withValues(alpha: 0.35),
                width: 1.5,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: colors[0].withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: hasPhoto
          ? ClipOval(
              child: CachedNetworkImage(
                imageUrl: trimmedPhoto,
                fit: BoxFit.cover,
                width: size,
                height: size,
                placeholder: (_, _) => Center(
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: size * 0.42,
                    ),
                  ),
                ),
                errorWidget: (_, _, _) => Center(
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: size * 0.42,
                    ),
                  ),
                ),
              ),
            )
          : Center(
              child: Text(
                initial,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: size * 0.45,
                ),
              ),
            ),
    );

    if (onTap == null) return avatar;

    return Semantics(
      button: true,
      label: 'عرض ملف المدرس',
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: avatar,
        ),
      ),
    );
  }
}
