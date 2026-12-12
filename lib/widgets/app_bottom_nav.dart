import 'package:flutter/material.dart';

import '../utils/helpers/context_ext.dart';

class NavItem {
  const NavItem(this.icon, this.activeIcon, this.label);
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Rounded bottom bar: 2 items, raised centre button, 2 items.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.centerIndex,
    required this.centerIcon,
    required this.onTap,
  });

  /// Exactly 4 side items (left two, right two).
  final List<NavItem> items;
  final int currentIndex;
  final int centerIndex;
  final IconData centerIcon;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Map side item positions to tab indexes, skipping the centre one.
    int tabOf(int i) => i < centerIndex ? i : i + 1;

    Widget side(int i) => Expanded(
      child: _NavButton(
        item: items[i],
        active: currentIndex == tabOf(i),
        onTap: () => onTap(tabOf(i)),
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: SizedBox(
          height: 84,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 68,
                decoration: BoxDecoration(
                  color: c.navBar,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: c.softShadow,
                ),
                child: Row(
                  children: [
                    side(0),
                    side(1),
                    const SizedBox(width: 72),
                    side(2),
                    side(3),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: GestureDetector(
                  onTap: () => onTap(centerIndex),
                  child: AnimatedScale(
                    scale: currentIndex == centerIndex ? 1.08 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: c.primaryGradient,
                        boxShadow: c.primaryGlow,
                        border: Border.all(color: c.navBar, width: 4),
                      ),
                      child: Icon(centerIcon, color: c.onPrimary, size: 30),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.onTap,
  });
  final NavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = active ? c.primary : c.navInactive;
    return InkResponse(
      onTap: onTap,
      radius: 32,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: active ? c.accentFocusBg : c.navBar,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(active ? item.activeIcon : item.icon, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelSmall?.copyWith(
              color: color,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
