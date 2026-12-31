import 'package:flutter/material.dart';

class ScrollableMonthStrip extends StatefulWidget {
  final ScrollController controller;
  final Widget child;
  final bool showArrows;
  final double fadeWidth;

  const ScrollableMonthStrip({
    super.key,
    required this.controller,
    required this.child,
    this.showArrows = false,
    this.fadeWidth = 24,
  });

  @override
  State<ScrollableMonthStrip> createState() => _ScrollableMonthStripState();
}

class _ScrollableMonthStripState extends State<ScrollableMonthStrip> {
  bool _canScrollBackward = false;
  bool _canScrollForward = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _handleScroll());
  }

  @override
  void didUpdateWidget(covariant ScrollableMonthStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleScroll);
      widget.controller.addListener(_handleScroll);
      WidgetsBinding.instance.addPostFrameCallback((_) => _handleScroll());
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleScroll);
    super.dispose();
  }

  void _handleScroll() {
    if (!widget.controller.hasClients) return;
    final metrics = widget.controller.position;
    final canScrollBackward = metrics.pixels > metrics.minScrollExtent + 0.5;
    final canScrollForward = metrics.pixels < metrics.maxScrollExtent - 0.5;
    if (mounted && (canScrollBackward != _canScrollBackward || canScrollForward != _canScrollForward)) {
      setState(() {
        _canScrollBackward = canScrollBackward;
        _canScrollForward = canScrollForward;
      });
    }
  }

  void _scrollByArrow({required bool forward}) {
    if (!widget.controller.hasClients) return;
    final metrics = widget.controller.position;
    final step = metrics.viewportDimension * 0.75;
    final target = (metrics.pixels + (forward ? step : -step))
        .clamp(metrics.minScrollExtent, metrics.maxScrollExtent)
        .toDouble();
    widget.controller.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final scrollView = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      controller: widget.controller,
      child: widget.child,
    );
    final content = Stack(
      children: [
        scrollView,
        if (_canScrollBackward)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                width: widget.fadeWidth,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: <Color>[surface, surface.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
        if (_canScrollForward)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                width: widget.fadeWidth,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: <Color>[surface, surface.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    if (!widget.showArrows) return content;

    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _StripArrowButton(
          icon: Icons.chevron_left,
          tooltip: 'Mois précédents',
          onPressed: _canScrollBackward ? () => _scrollByArrow(forward: false) : null,
          enabledColor: scheme.secondary,
          disabledColor: scheme.onSurface.withValues(alpha: 0.25),
        ),
        Expanded(child: content),
        _StripArrowButton(
          icon: Icons.chevron_right,
          tooltip: 'Mois suivants',
          onPressed: _canScrollForward ? () => _scrollByArrow(forward: true) : null,
          enabledColor: scheme.secondary,
          disabledColor: scheme.onSurface.withValues(alpha: 0.25),
        ),
      ],
    );
  }
}

class _StripArrowButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color enabledColor;
  final Color disabledColor;

  const _StripArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.enabledColor,
    required this.disabledColor,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? null : () {},
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon),
        iconSize: 24,
        color: enabledColor,
        disabledColor: disabledColor,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 40, height: 48),
        style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      ),
    );
  }
}
