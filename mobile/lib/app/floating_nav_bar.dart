import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'biz_able_theme.dart';

class FloatingNavItem {
  const FloatingNavItem(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// A rounded navigation bar that floats above the page content.
///
/// On narrow screens (phones) it shows icons only; every item still has a
/// tooltip and a screen-reader label. Wider screens also show the labels.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.highContrast = false,
  });

  /// Below this width only icons are shown.
  static const labelBreakpoint = 600.0;

  static const _barHeight = 64.0;
  static const _barHeightWithLabels = 72.0;
  static const _maxBarWidth = 640.0;

  final List<FloatingNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final borderColor = highContrast ? Colors.black : const Color(0xFFD3E0E1);
    final background = highContrast
        ? Colors.white
        : Colors.white.withValues(alpha: 0.82);
    final radius = BorderRadius.circular(_barHeightWithLabels / 2);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: BizAbleSpacing.unit * 1.5),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showLabels = constraints.maxWidth >= labelBreakpoint;
          return Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxBarWidth),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: BizAbleSpacing.unit * 2,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F172B3A),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        // Grows with large text instead of clipping labels.
                        constraints: BoxConstraints(
                          minHeight: showLabels
                              ? _barHeightWithLabels
                              : _barHeight,
                        ),
                        padding: const EdgeInsets.all(
                          BizAbleSpacing.unit * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: background,
                          borderRadius: radius,
                          border: Border.all(
                            color: borderColor,
                            width: highContrast ? 1.5 : 1,
                          ),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < items.length; i++)
                                Expanded(
                                  child: _NavButton(
                                    item: items[i],
                                    selected: i == selectedIndex,
                                    showLabel: showLabels,
                                    selectedColor: colors.primary,
                                    unselectedColor: highContrast
                                        ? Colors.black
                                        : BizAbleColors.muted,
                                    indicatorColor: highContrast
                                        ? const Color(0xFFCDEFEA)
                                        : BizAbleColors.tealSurface,
                                    onTap: () => onSelected(i),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.showLabel,
    required this.selectedColor,
    required this.unselectedColor,
    required this.indicatorColor,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final bool showLabel;
  final Color selectedColor;
  final Color unselectedColor;
  final Color indicatorColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final color = selected ? selectedColor : unselectedColor;
    final shape = const StadiumBorder();

    final icon = AnimatedScale(
      scale: selected ? 1.08 : 1,
      duration: duration,
      curve: Curves.easeOutCubic,
      child: Icon(selected ? item.selectedIcon : item.icon, color: color),
    );

    final content = showLabel
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          )
        : icon;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        excludeFromSemantics: true,
        // Labels are already visible on wide screens.
        triggerMode: showLabel ? TooltipTriggerMode.manual : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            decoration: ShapeDecoration(
              shape: shape,
              color: selected ? indicatorColor : Colors.transparent,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: shape,
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: BizAbleSpacing.minControlHeight,
                  ),
                  child: Center(child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
