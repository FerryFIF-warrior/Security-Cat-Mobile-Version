import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/clay.dart';
import '../../data/models.dart';

class Mascots {
  static const neutral = '01_standing_neutral';
  static const walking = '02_walking';
  static const running = '03_running';
  static const sitting = '04_sitting';
  static const lookingBack = '05_looking_back';
  static const greeting = '06_greeting';
  static const jumping = '07_jumping';
  static const stretching = '08_stretching';
  static const defensive = '09_angry_defensive';
  static const curious = '10_curious';
  static const surprised = '11_surprised';
  static const proud = '12_proud';
  static const relaxed = '13_relaxed';
  static const playing = '14_playing';
  static const alert = '15_alert';
  static const energetic = '16_happy_energetic';
}

class Mascot extends StatelessWidget {
  final String name;
  final double width;
  final double height;
  const Mascot(this.name, {super.key, this.width = 96, this.height = 88});

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/mascot/$name.svg',
    width: width,
    height: height,
  );
}

/// Scaffold with the clay gradient background and optional bottom navigation.
class ClayScaffold extends StatelessWidget {
  final Widget child;
  final Widget? bottomNav;
  final bool safeTop;
  const ClayScaffold({
    super.key,
    required this.child,
    this.bottomNav,
    this.safeTop = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ClayBackground(
        child: SafeArea(
          top: safeTop,
          bottom: bottomNav == null,
          child: child,
        ),
      ),
      bottomNavigationBar: bottomNav,
    );
  }
}

class ClayCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool accent;
  final bool inset;
  final Color? borderColor;
  final Gradient? gradient;
  const ClayCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(S.md),
    this.accent = false,
    this.inset = false,
    this.borderColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: inset ? c.inset : c.surface,
        gradient: gradient,
        border: Border.all(
          color: borderColor ?? (accent ? c.signalDeep : c.line),
          width: inset ? 2 : 3,
        ),
        borderRadius: BorderRadius.circular(inset ? R.inset : R.card),
        boxShadow: inset ? null : c.cardShadow,
      ),
      child: child,
    );
  }
}

enum ClayButtonVariant { primary, secondary, cta, ghost, danger }

class ClayButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final ClayButtonVariant variant;
  final bool block;
  final bool loading;
  final bool showSuffix;
  final String prefix;
  final String suffix;
  final bool compact;

  const ClayButton(
    this.label, {
    super.key,
    this.onPressed,
    this.variant = ClayButtonVariant.primary,
    this.block = false,
    this.loading = false,
    this.showSuffix = true,
    this.prefix = '>',
    this.suffix = '>>>',
    this.compact = false,
  });

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final disabled = widget.onPressed == null || widget.loading;
    final (bg, border, key, text) = switch (widget.variant) {
      ClayButtonVariant.primary => (Clay.accent, Clay.accentDeep, Clay.accentDeep, Clay.accentInk),
      ClayButtonVariant.secondary => (Clay.accent2, Clay.accent2Deep, Clay.accent2Deep, Clay.accentInk),
      ClayButtonVariant.cta => (Clay.accent3, Clay.accent3Deep, Clay.accent3Deep, Clay.accentInk),
      ClayButtonVariant.ghost => (c.surface, c.line, c.shadowKey, c.ink),
      ClayButtonVariant.danger => (c.surface, Clay.danger, Clay.dangerDeep, c.dangerText),
    };
    final fill = disabled && !widget.loading ? c.inset : bg;
    final line = disabled && !widget.loading ? c.line : border;
    final labelColor = disabled && !widget.loading ? c.muted : text;

    final label = Text(
      widget.label.toUpperCase(),
      textAlign: TextAlign.center,
      style: AppText.label(widget.compact ? 12 : 15, labelColor, spacing: 0.9),
    );

    return Semantics(
      button: true,
      enabled: !disabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: disabled ? null : (_) => setState(() => _down = true),
        onTapUp: disabled ? null : (_) => setState(() => _down = false),
        onTapCancel: disabled ? null : () => setState(() => _down = false),
        onTap: disabled ? null : widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          width: widget.block ? double.infinity : null,
          height: widget.compact ? 44 : 52,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: widget.compact ? 12 : 16),
          transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
          decoration: BoxDecoration(
            color: fill,
            border: Border.all(color: line, width: 2.5),
            borderRadius: BorderRadius.circular(R.button),
            boxShadow: disabled && !widget.loading
                ? null
                : [
                    BoxShadow(color: key, offset: Offset(0, _down ? 2 : 5), blurRadius: 0),
                    BoxShadow(
                      color: c.shadow,
                      offset: const Offset(0, 10),
                      blurRadius: 22,
                      spreadRadius: -6,
                    ),
                  ],
          ),
          child: widget.block
              ? Row(
                  children: [
                    Text(widget.prefix, style: AppText.label(15, labelColor)),
                    Expanded(child: Center(child: widget.loading ? TypingDots(color: labelColor) : label)),
                    if (widget.showSuffix)
                      Text(widget.suffix, style: AppText.label(15, labelColor)),
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.prefix, style: AppText.label(15, labelColor)),
                    const SizedBox(width: S.xs),
                    widget.loading ? TypingDots(color: labelColor) : label,
                    if (widget.showSuffix) const SizedBox(width: S.xs),
                    if (widget.showSuffix)
                      Text(widget.suffix, style: AppText.label(15, labelColor)),
                  ],
                ),
        ),
      ),
    );
  }
}

class ClayChip extends StatelessWidget {
  final String label;
  final bool fill;
  final Color? color;
  final double tint;
  final VoidCallback? onTap;
  const ClayChip(
    this.label, {
    super.key,
    this.fill = false,
    this.color,
    this.tint = .18,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final bg = fill
        ? c.ink
        : color == null
        ? c.inset
        : Color.alphaBlend(color!.withValues(alpha: tint), c.surface);
    final border = fill ? c.ink : (color ?? c.line);
    final ink = fill ? c.paper : (color == null ? c.muted : c.ink);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border, width: 2),
          borderRadius: BorderRadius.circular(R.pill),
        ),
        child: Text(
          label.toUpperCase(),
          style: AppText.label(10, ink, spacing: 1.0),
        ),
      ),
    );
  }
}

class DifficultyTag extends StatelessWidget {
  final Difficulty difficulty;
  const DifficultyTag(this.difficulty, {super.key});

  @override
  Widget build(BuildContext context) => ClayChip(
    difficulty.label,
    color: difficulty.color,
    tint: difficulty == Difficulty.advanced ? .26 : (difficulty == Difficulty.intermediate ? .14 : .18),
  );
}

class SegmentedBar extends StatelessWidget {
  final double value; // 0..1
  final Color color;
  final int segments;
  final double height;
  const SegmentedBar({
    super.key,
    required this.value,
    this.color = Clay.accent,
    this.segments = 10,
    this.height = 14,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final on = (value.clamp(0, 1) * segments).round();
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.inset,
        borderRadius: BorderRadius.circular(R.pill),
      ),
      child: Row(
        children: [
          for (var i = 0; i < segments; i++)
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: i < on ? color : c.line,
                  borderRadius: BorderRadius.circular(R.pill),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ProgressLine extends StatelessWidget {
  final String label;
  final String valueText;
  final double value;
  final Color color;
  const ProgressLine({
    super.key,
    required this.label,
    required this.valueText,
    required this.value,
    this.color = Clay.accent3,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label.toUpperCase(), style: AppText.label(10, c.muted))),
            Text(valueText, style: AppText.label(12, c.ink)),
          ],
        ),
        const SizedBox(height: S.xs),
        SegmentedBar(value: value, color: color),
      ],
    );
  }
}

class ClayFilter extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;
  const ClayFilter({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final ink = color ?? c.ink;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? ink : c.inset,
          border: Border.all(
            color: selected ? (color == null ? c.ink : color!.withValues(alpha: .65)) : c.line,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(R.pill),
        ),
        child: Text(
          label.toUpperCase(),
          style: AppText.label(
            10,
            selected ? (color == null ? c.paper : Clay.accentInk) : c.muted,
          ),
        ),
      ),
    );
  }
}

class ClayDivider extends StatelessWidget {
  final String ornament;
  const ClayDivider({super.key, this.ornament = '◆ ✦ ★'});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Row(
      children: [
        Expanded(child: CustomPaint(painter: _DashedLinePainter(c.line))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: S.sm),
          child: Text(ornament, style: AppText.label(10, c.muted)),
        ),
        Expanded(child: CustomPaint(painter: _DashedLinePainter(c.line))),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  _DashedLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    const dash = 5.0;
    const gap = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 1), Offset(math.min(x + dash, size.width), 1), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class ClayField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? error;
  final bool obscure;
  final Widget? trailing;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool readOnly;

  const ClayField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.obscure = false,
    this.trailing,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
    this.enabled = true,
    this.textInputAction,
    this.focusNode,
    this.autofocus = false,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppText.label(10, c.muted, spacing: 1.2)),
        const SizedBox(height: S.xxs + 2),
        TextField(
          controller: controller,
          obscureText: obscure,
          enabled: enabled,
          maxLines: obscure ? 1 : maxLines,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          focusNode: focusNode,
          autofocus: autofocus,
          readOnly: readOnly,
          onChanged: onChanged,
          style: AppText.body(15, enabled ? c.ink : c.muted),
          cursorColor: c.signal,
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            hintStyle: AppText.body(14, c.muted),
            filled: true,
            fillColor: c.inset,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            suffixIcon: trailing == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: S.xs),
                    child: trailing,
                  ),
            suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(R.field),
              borderSide: BorderSide(color: error != null ? Clay.danger : c.line, width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(R.field),
              borderSide: BorderSide(color: error != null ? Clay.danger : c.line, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(R.field),
              borderSide: BorderSide(color: c.signal, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(R.field),
              borderSide: BorderSide(color: c.line, width: 2),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(error!.toUpperCase(), style: AppText.label(10, c.dangerText)),
        ] else if (helper != null) ...[
          const SizedBox(height: 6),
          Text(helper!.toUpperCase(), style: AppText.label(10, c.muted)),
        ],
      ],
    );
  }
}

/// Page header: chip + pixel heading + subtitle + optional trailing action.
class ScreenHead extends StatelessWidget {
  final String? chip;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const ScreenHead({
    super.key,
    this.chip,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (chip != null) ClayChip(chip!),
              if (chip != null) const SizedBox(height: S.sm),
              Text(title, style: AppText.head(23, c.ink)),
              if (subtitle != null) ...[
                const SizedBox(height: S.xxs + 2),
                Text(subtitle!, style: AppText.label(10, c.muted)),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class SectionHead extends StatelessWidget {
  final String label;
  final String? trailing;
  final Widget? trailingWidget;
  const SectionHead(this.label, {super.key, this.trailing, this.trailingWidget});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Row(
      children: [
        Expanded(child: Text(label.toUpperCase(), style: AppText.label(10, c.muted, spacing: 1.2))),
        if (trailing != null) Text(trailing!, style: AppText.label(10, c.muted)),
        ?trailingWidget,
      ],
    );
  }
}

class TopBack extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  const TopBack({super.key, required this.label, required this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Row(
      children: [
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: S.sm),
            child: Text('< ${label.toUpperCase()}', style: AppText.label(10, c.signal, spacing: 1.2)),
          ),
        ),
        const Spacer(),
        ?trailing,
      ],
    );
  }
}

class OfflineBanner extends StatelessWidget {
  final String text;
  const OfflineBanner(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: S.sm, vertical: S.xs),
      decoration: BoxDecoration(
        color: Color.alphaBlend(Clay.danger.withValues(alpha: .1), c.surface),
        border: Border.all(color: Clay.danger, width: 2),
        borderRadius: BorderRadius.circular(R.pill),
      ),
      child: Row(
        children: [
          Mascot(Mascots.alert, width: 26, height: 24),
          const SizedBox(width: S.xs),
          Expanded(child: Text(text.toUpperCase(), style: AppText.label(9, c.dangerText))),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title;
  final String body;
  final String mascot;
  final Widget? action;
  const EmptyState({
    super.key,
    this.title = 'No data yet, Hero!',
    required this.body,
    this.mascot = Mascots.lookingBack,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return ClayCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Mascot(mascot, width: 54, height: 50),
          const SizedBox(width: S.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title.toUpperCase(), style: AppText.label(11, c.ink)),
                const SizedBox(height: S.xxs),
                Text(body, style: AppText.body(13, c.muted)),
                if (action != null) ...[const SizedBox(height: S.sm), action!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  final String value;
  final String label;
  const StatTile({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: S.sm, horizontal: S.xs),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(value, style: AppText.display(15, c.ink)),
          const SizedBox(height: S.xxs),
          Text(label.toUpperCase(), style: AppText.label(9, c.muted)),
        ],
      ),
    );
  }
}

class TypingDots extends StatefulWidget {
  final Color? color;
  const TypingDots({super.key, this.color});

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Clay.of(context).muted;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Opacity(
              opacity: .35 + .65 * _wave(i),
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  double _wave(int index) {
    final t = (_controller.value * 3 - index).remainder(3);
    if (t < 0) return .2;
    return (math.sin(t / 3 * math.pi * 2) + 1) / 2;
  }
}

class CodeBox extends StatelessWidget {
  final String title;
  final String code;
  final bool safe;
  final bool small;
  const CodeBox({
    super.key,
    required this.title,
    required this.code,
    this.safe = false,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final borderColor = safe ? c.signalDeep : Clay.danger;
    return Container(
      decoration: BoxDecoration(
        color: c.codeBg,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(R.inset),
        boxShadow: c.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: S.sm, vertical: 7),
            decoration: BoxDecoration(
              color: c.codeHead,
              border: Border(bottom: BorderSide(color: borderColor, width: 1)),
            ),
            child: Text(
              title.toUpperCase(),
              style: AppText.label(9, safe ? const Color(0xFF7FE6F2) : const Color(0xFFFF8FAB), spacing: 1.1),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(small ? S.xs : S.sm),
            child: Text(code, style: AppText.mono(small ? 11 : 12.5, c.codeInk)),
          ),
        ],
      ),
    );
  }
}

class PickCard extends StatelessWidget {
  final Widget child;
  final bool selected;
  final VoidCallback? onTap;
  final Color? accent;
  const PickCard({
    super.key,
    required this.child,
    this.selected = false,
    this.onTap,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final color = accent ?? c.signalDeep;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(S.sm),
        decoration: BoxDecoration(
          color: selected ? c.surface : c.inset,
          border: Border.all(color: selected ? color : c.line, width: 2),
          borderRadius: BorderRadius.circular(R.inset),
          boxShadow: selected
              ? [BoxShadow(color: c.signal.withValues(alpha: .25), blurRadius: 16, offset: const Offset(0, 6))]
              : null,
        ),
        child: child,
      ),
    );
  }
}

class ClayBadgeTile extends StatelessWidget {
  final BadgeItem badge;
  final VoidCallback? onTap;
  const ClayBadgeTile({super.key, required this.badge, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final earned = badge.earned;
    final lime = badge.lime;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: S.sm, horizontal: S.xs),
        decoration: BoxDecoration(
          color: earned
              ? Color.alphaBlend((lime ? Clay.accent3 : Clay.accent).withValues(alpha: .14), c.surface)
              : c.inset,
          border: Border.all(
            color: earned
                ? (lime ? Clay.accent3.withValues(alpha: .8) : Clay.accent.withValues(alpha: .65))
                : c.line,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: earned
              ? [BoxShadow(color: (lime ? Clay.accent3 : Clay.accent).withValues(alpha: .22), blurRadius: 14, offset: const Offset(0, 6))]
              : null,
        ),
        child: Opacity(
          opacity: earned ? 1 : .72,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (earned)
                Text(badge.glyph, style: AppText.display(16, lime ? Clay.accent3Deep : Clay.accentDeep))
              else
                PixelIcon(PixelSprites.lock, size: 22, color: c.muted),
              const SizedBox(height: S.xs),
              Text(
                badge.name.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label(9, earned ? c.ink : c.muted),
              ),
              const SizedBox(height: 2),
              Text(
                badge.shortTrigger.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label(8, c.muted, spacing: .6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PixelSprites {
  static const home = [[4,1,4,1],[3,2,6,1],[2,3,8,1],[3,4,6,3],[3,7,2,4],[7,7,2,4]];
  static const materi = [[2,2,1,8],[4,1,6,10]];
  static const simulasi = [[3,1,6,7],[4,8,4,2],[5,10,2,1]];
  static const ai = [[2,2,8,6],[3,8,3,1],[3,9,2,1]];
  static const profil = [[4,1,4,4],[4,6,4,1],[3,7,6,1],[2,8,8,2]];
  static const gear = [[5,0,2,2],[5,10,2,2],[0,5,2,2],[10,5,2,2],[2,2,8,1],[2,9,8,1],[2,3,1,6],[9,3,1,6],[1,1,1,1],[10,1,1,1],[1,10,1,1],[10,10,1,1],[5,5,2,2]];
  static const trash = [[2,2,8,1],[4,1,4,1],[3,4,6,7],[4,5,1,5],[7,5,1,5]];
  static const close = [[2,2,1,1],[3,3,1,1],[4,4,1,1],[5,5,2,2],[7,4,1,1],[8,3,1,1],[9,2,1,1],[7,7,1,1],[8,8,1,1],[9,9,1,1],[4,7,1,1],[3,8,1,1],[2,9,1,1]];
  static const search = [[3,2,5,1],[2,3,1,4],[8,3,1,4],[3,7,5,1],[9,8,1,1],[10,9,1,1],[11,10,1,1],[12,11,2,2]];
  static const lock = [[4,1,4,1],[3,2,1,3],[8,2,1,3],[2,5,8,6]];
  static const mail = [[1,3,10,1],[1,4,1,6],[10,4,1,6],[1,9,10,1],[2,4,1,1],[3,5,1,1],[4,6,1,1],[5,7,2,1],[7,6,1,1],[8,5,1,1],[9,4,1,1]];
  static const target = [[4,1,4,1],[3,2,1,3],[8,2,1,3],[2,5,8,6]];
  static const code = [[3,1,6,1],[2,2,8,1],[2,3,8,1],[2,5,8,1],[2,6,8,1],[2,8,8,1],[3,9,6,1]];
  static const key = [[2,1,3,1],[1,2,1,3],[5,2,1,3],[2,5,3,1],[6,3,5,1],[9,4,1,2],[11,4,1,2]];
  static const eye = [[2,7,12,1],[4,5,2,1],[10,5,2,1],[3,6,1,1],[12,6,1,1],[7,6,2,3]];
  static const shield = [[5,1,2,1],[3,2,6,1],[3,3,6,5],[4,8,4,1],[5,9,2,1]];
  static const crown = [[2,3,2,1],[5,3,2,1],[8,3,2,1],[2,4,1,3],[9,4,1,3],[3,6,6,2]];

  static const tabs = {
    'home': home,
    'materi': materi,
    'simulasi': simulasi,
    'ai': ai,
    'profil': profil,
  };

  static const simIcons = {
    'phishing': mail,
    'bruteforce': target,
    'sqli': code,
    'authattack': key,
  };
}

class PixelIcon extends StatelessWidget {
  final List<List<int>> rects;
  final double size;
  final Color color;
  const PixelIcon(this.rects, {super.key, this.size = 24, required this.color});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _PixelPainter(rects, color)),
  );
}

class _PixelPainter extends CustomPainter {
  final List<List<int>> rects;
  final Color color;
  _PixelPainter(this.rects, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 12, size.height / 12);
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (final r in rects) {
      canvas.drawRect(Rect.fromLTWH(r[0].toDouble(), r[1].toDouble(), r[2].toDouble(), r[3].toDouble()), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PixelPainter oldDelegate) =>
      oldDelegate.rects != rects || oldDelegate.color != color;
}

/// Confirmation dialog in clay style. Returns true when confirmed.
Future<bool> showClayDialog(
  BuildContext context, {
  required String title,
  required String body,
  String confirmLabel = 'YA',
  String cancelLabel = 'BATAL',
  bool danger = true,
  String? eyebrow,
  bool showCancel = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x730B1220),
    builder: (context) {
      final c = Clay.of(context);
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: S.lg),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border.all(color: c.line, width: 2),
            borderRadius: BorderRadius.circular(R.dialog),
            boxShadow: [BoxShadow(color: c.shadow, blurRadius: 46, offset: const Offset(0, 24))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) Text(eyebrow.toUpperCase(), style: AppText.label(9, c.muted)),
              if (eyebrow != null) const SizedBox(height: S.xs),
              Text(title, style: AppText.head(17, c.ink)),
              const SizedBox(height: S.xs),
              Text(body, style: AppText.body(13, c.muted)),
              const SizedBox(height: S.lg),
              if (showCancel)
                Row(
                  children: [
                    Expanded(
                      child: ClayButton(
                        cancelLabel,
                        variant: ClayButtonVariant.ghost,
                        showSuffix: false,
                        prefix: '<',
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: S.xs),
                    Expanded(
                      child: ClayButton(
                        confirmLabel,
                        variant: danger ? ClayButtonVariant.danger : ClayButtonVariant.primary,
                        showSuffix: false,
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                    ),
                  ],
                )
              else
                ClayButton(
                  confirmLabel,
                  variant: danger ? ClayButtonVariant.danger : ClayButtonVariant.primary,
                  block: true,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
