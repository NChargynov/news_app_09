import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MainBottomNavigation extends StatelessWidget {
  const MainBottomNavigation({
    super.key,
    required this.activeIndex,
    required this.onSelected,
  });

  final int activeIndex;
  final ValueChanged<int> onSelected;

  static const _tabs = [
    (
      label: 'Explore',
      icon: 'nav_explore.svg',
      activeIcon: 'nav_explore_active.svg',
    ),
    (
      label: 'Favourite',
      icon: 'nav_favourite.svg',
      activeIcon: 'nav_favourite.svg',
    ),
    (label: 'Menu', icon: 'nav_menu.svg', activeIcon: 'nav_menu_active.svg'),
  ];

  // Left edge and width of each slot in the three 375 px Figma states.
  static const _slots = [
    [(30.0, 155.0), (220.0, 60.0), (285.0, 60.0)],
    [(35.0, 60.0), (110.0, 164.0), (285.0, 60.0)],
    [(35.0, 60.0), (115.0, 60.0), (217.0, 128.0)],
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: ColoredBox(
          color: const Color(0xBFF4F4F4),
          child: SizedBox(
            height: math.max(100, 65 + bottomInset),
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = math.min(constraints.maxWidth, 375.0);
                final scale = width / 375;
                final inset = (constraints.maxWidth - width) / 2;
                final slots = _slots[activeIndex];
                return Stack(
                  children: [
                    for (var index = 0; index < _tabs.length; index++)
                      Positioned(
                        top: 25,
                        left: inset + slots[index].$1 * scale,
                        width: slots[index].$2 * scale,
                        height: 50,
                        child: _NavigationItem(
                          label: _tabs[index].label,
                          icon: index == activeIndex
                              ? _tabs[index].activeIcon
                              : _tabs[index].icon,
                          selected: index == activeIndex,
                          scale: scale,
                          onTap: () => onSelected(index),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.scale,
    required this.onTap,
  });

  final String label;
  final String icon;
  final bool selected;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final picture = SvgPicture.asset('assets/icons/$icon');
    const shape = StadiumBorder();
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? Colors.white : Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: selected
              ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20 * scale),
                  child: Row(
                    children: [
                      picture,
                      SizedBox(width: 15 * scale),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            label.toUpperCase(),
                            maxLines: 1,
                            style: const TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF232323),
                              letterSpacing: 0,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Center(child: picture),
        ),
      ),
    );
  }
}
