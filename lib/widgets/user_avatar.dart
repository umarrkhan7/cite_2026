import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/user_service.dart';
import '../utils/helpers/context_ext.dart';

/// Current user's picture (or initial). editable = tap to change, with a
/// small camera badge.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.size = 72, this.editable = false});
  final double size;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final users = Get.find<UserService>();
    return Obx(() {
      final p = users.profile.value;
      final name = (p?.displayName.isNotEmpty ?? false) ? p!.displayName : '?';
      final url = p?.avatarUrl;
      final busy = users.uploadingAvatar.value;
      final circle = Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.onPrimary,
          boxShadow: c.softShadow,
        ),
        child: ClipOval(
          child: Container(
            color: c.accentFocusBg,
            alignment: Alignment.center,
            child: busy
                ? CircularProgressIndicator(color: c.primary, strokeWidth: 2)
                : url != null
                ? Image.network(
                    url,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _initial(context, name),
                  )
                : _initial(context, name),
          ),
        ),
      );
      if (!editable) return circle;
      return GestureDetector(
        onTap: busy ? null : users.pickAvatar,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            circle,
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: size * 0.36,
                height: size * 0.36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.primary,
                  border: Border.all(color: c.onPrimary, width: 2),
                ),
                child: Icon(
                  Icons.photo_camera_rounded,
                  size: size * 0.18,
                  color: c.onPrimary,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _initial(BuildContext context, String name) => Text(
    name[0].toUpperCase(),
    style: TextStyle(
      color: context.colors.primary,
      fontWeight: FontWeight.w800,
      fontSize: size * 0.4,
    ),
  );
}
