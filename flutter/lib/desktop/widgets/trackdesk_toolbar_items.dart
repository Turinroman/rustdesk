import 'package:flutter/material.dart';

/// Keep every command reachable without horizontal panning. A tiny window
/// can scroll across rows without scrolling the remote desktop.
class TrackDeskToolbarItems extends StatelessWidget {
  final Axis axis;
  final List<Widget> items;

  const TrackDeskToolbarItems({super.key, required this.axis, required this.items});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: axis == Axis.horizontal ? Axis.vertical : Axis.horizontal,
        primary: false,
        padding: axis == Axis.horizontal
            ? const EdgeInsets.symmetric(horizontal: 4)
            : const EdgeInsets.symmetric(vertical: 4),
        child: Wrap(
          direction: axis,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: items,
        ),
      );
}

class TrackDeskHints extends StatelessWidget {
  final Widget child;
  const TrackDeskHints({super.key, required this.child});

  @override
  Widget build(BuildContext context) => TooltipTheme(
        data: TooltipTheme.of(context).copyWith(
          waitDuration: const Duration(milliseconds: 250),
          preferBelow: true,
          verticalOffset: 24,
          margin: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: child,
      );
}
