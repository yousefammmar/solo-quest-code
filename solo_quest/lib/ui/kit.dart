import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'theme.dart';

const kOutline = 1.75;

extension L10nX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}

/// Instant press, 125 ms release. Reports itself as a button.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, required this.onTap, this.onLongPress, this.label, this.selected, this.checked, this.scale = .97, this.minSize = 0});
  final Widget child;
  final VoidCallback? onTap, onLongPress;
  final String? label;
  final bool? selected, checked;
  final double scale, minSize;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (mounted && v != _down) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      button: widget.checked == null,
      enabled: widget.onTap != null,
      selected: widget.selected,
      checked: widget.checked,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: widget.label != null ? widget.onTap : null,
      child: FocusableActionDetector(
        enabled: widget.onTap != null,
        mouseCursor: SystemMouseCursors.click,
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call())},
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onTapDown: widget.onTap == null ? null : (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: widget.minSize, minHeight: widget.minSize),
            child: AnimatedScale(
              scale: _down && !still ? widget.scale : 1,
              duration: Duration(milliseconds: _down ? 0 : 125),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Ink-outlined card with a soft offset shadow.
class InkCard extends StatelessWidget {
  const InkCard({super.key, required this.child, this.color, this.padding = const EdgeInsets.all(14), this.radius = 20, this.onTap, this.onLongPress, this.border, this.label, this.selected, this.clip = false});
  final Widget child;
  final Color? color, border;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap, onLongPress;
  final String? label;
  final bool? selected;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final box = Container(
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: color ?? t.card,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [BoxShadow(color: t.shadow, offset: const Offset(0, 3))],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border ?? t.outline, width: selected == true ? 3 : kOutline),
      ),
      child: child,
    );
    return onTap == null ? box : Pressable(onTap: onTap, onLongPress: onLongPress, label: label, selected: selected, child: box);
  }
}

enum Tone { yellow, plain, soft, danger }

class PillButton extends StatelessWidget {
  const PillButton(this.text, {super.key, required this.onTap, this.tone = Tone.yellow, this.icon, this.height = 50, this.busy = false});
  final String text;
  final VoidCallback? onTap;
  final Tone tone;
  final String? icon;
  final double height;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final (bg, fg) = switch (tone) {
      Tone.yellow => (Tokens.yellow, Tokens.onYellow),
      Tone.plain => (t.card, t.ink),
      Tone.soft => (t.soft, t.ink),
      Tone.danger => (t.danger, t.ink),
    };
    return Opacity(
      opacity: onTap == null && !busy ? .5 : 1,
      child: Pressable(
        onTap: busy ? null : onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: height),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: t.dark && tone == Tone.yellow ? Tokens.yellow : t.outline, width: 2.2),
          ),
          child: busy
              ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[InkIcon(icon!, size: 20, color: fg, width: 2.4), const SizedBox(width: 8)],
                    Flexible(child: Text(text, textAlign: TextAlign.center, style: context.h(16, c: fg))),
                  ],
                ),
        ),
      ),
    );
  }
}

class LinkButton extends StatelessWidget {
  const LinkButton(this.text, {super.key, required this.onTap, this.size = 14, this.minSize = 48});
  final String text;
  final VoidCallback? onTap;
  final double size, minSize;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    minSize: minSize,
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(text, textAlign: TextAlign.center, style: context.b(size, c: context.t.link, w: 800)),
    ),
  );
}

class RoundButton extends StatelessWidget {
  const RoundButton(this.icon, {super.key, required this.onTap, required this.label, this.color, this.fg, this.size = 46, this.badge = false, this.iconSize = 22});
  final String icon, label;
  final VoidCallback? onTap;
  final Color? color, fg;
  final double size, iconSize;
  final bool badge;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Pressable(
      onTap: onTap,
      label: label,
      scale: .92,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color ?? t.card,
          shape: BoxShape.circle,
          border: Border.all(color: t.dark && color == Tokens.yellow ? Tokens.yellow : t.outline, width: 2),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InkIcon(icon, size: iconSize, width: 2.4, color: color == Tokens.yellow ? Tokens.onYellow : fg ?? t.ink),
            if (badge)
              PositionedDirectional(
                top: 9,
                end: 10,
                child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFFFF5566), shape: BoxShape.circle)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Segmented pills: one row at normal text sizes, wrapping when large.
class Pills<T> extends StatelessWidget {
  const Pills({super.key, required this.items, required this.value, required this.onChanged, this.height = 44, this.fontSize = 13.5});
  final Map<T, String> items;
  final T? value;
  final ValueChanged<T> onChanged;
  final double height, fontSize;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget pill(MapEntry<T, String> e) {
      final on = e.key == value;
      return Pressable(
        onTap: () => onChanged(e.key),
        selected: on,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: BoxConstraints(minHeight: height),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: on ? t.chip : t.card,
            borderRadius: BorderRadius.circular(height / 2),
            border: Border.all(color: on ? t.chip : t.outline, width: kOutline),
          ),
          child: Text(
            e.value,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: context.b(fontSize, w: 800, c: on ? t.onChip : t.ink, height: 1.15),
          ),
        ),
      );
    }

    final big = MediaQuery.textScalerOf(context).scale(10) > 13;
    if (big && items.length > 2) {
      return LayoutBuilder(
        builder: (_, c) => Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [for (final e in items.entries) SizedBox(width: (c.maxWidth - 7) / 2, child: pill(e))],
        ),
      );
    }
    return Row(
      children: [
        for (final (i, e) in items.entries.indexed) ...[
          if (i > 0) SizedBox(width: items.length > 4 ? 5 : 7),
          Expanded(flex: items.length > 4 ? 10 + e.value.length * 2 : 1, child: pill(e)),
        ],
      ],
    );
  }
}

/// Outlined pill bar. Eases to its true value.
class ProgressPill extends StatelessWidget {
  const ProgressPill(this.value, {super.key, this.color, this.height = 12, this.label});
  final double value, height;
  final Color? color;
  final String? label;
  @override
  Widget build(BuildContext context) {
    final t = context.t, v = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    return Semantics(
      label: label,
      value: '${(v * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: v),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        builder: (_, x, _) => CustomPaint(
          size: Size(double.infinity, height),
          painter: _BarPainter(x, color ?? t.primary, t.track, t.outline, Directionality.of(context) == TextDirection.rtl),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.v, this.fill, this.track, this.line, this.rtl);
  final double v;
  final Color fill, track, line;
  final bool rtl;
  @override
  void paint(Canvas c, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.height / 2));
    c.drawRRect(r, Paint()..color = track);
    if (v > 0) {
      c.save();
      c.clipRRect(r);
      final w = (s.width * v).clamp(s.height * .7, s.width);
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(rtl ? s.width - w : 0, 0, w, s.height), Radius.circular(s.height / 2)),
        Paint()..color = fill,
      );
      c.restore();
    }
    c.drawRRect(
      r.deflate(kOutline / 2),
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = kOutline,
    );
  }

  @override
  bool shouldRepaint(_BarPainter o) => o.v != v || o.fill != fill || o.track != track || o.line != line || o.rtl != rtl;
}

/// The round tick. The check pops within 150 ms.
class CheckDot extends StatelessWidget {
  const CheckDot(this.on, {super.key, required this.onTap, required this.label, this.size = 32});
  final bool on;
  final VoidCallback? onTap;
  final String label;
  final double size;
  @override
  Widget build(BuildContext context) {
    final t = context.t, still = MediaQuery.disableAnimationsOf(context);
    return Pressable(
      onTap: onTap,
      checked: on,
      label: label,
      scale: .88,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: on ? Tokens.yellow : t.card,
              shape: BoxShape.circle,
              border: Border.all(color: t.dark ? (on ? Tokens.yellow : t.ink) : t.ink, width: 2.2),
            ),
            child: AnimatedScale(
              scale: on ? 1 : 0,
              duration: Duration(milliseconds: still ? 0 : 150),
              curve: Curves.easeOutBack,
              child: InkIcon('check', size: size * .62, width: 3, color: Tokens.onYellow),
            ),
          ),
        ),
      ),
    );
  }
}

class InkSwitch extends StatelessWidget {
  const InkSwitch(this.on, {super.key, required this.onChanged, required this.label});
  final bool on;
  final ValueChanged<bool>? onChanged;
  final String label;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Semantics(
      toggled: on,
      label: label,
      enabled: onChanged != null,
      excludeSemantics: true,
      onTap: onChanged == null ? null : () => onChanged!(!on),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!on),
        child: Opacity(
          opacity: onChanged == null ? .45 : 1,
          child: SizedBox(
            width: 52,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 48,
                height: 28,
                padding: const EdgeInsets.all(2),
                alignment: on ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: on ? t.primary : (t.dark ? t.track : const Color(0xFFCFD6E4)),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.outline, width: kOutline),
                ),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.dark ? Colors.white : t.outline, width: kOutline),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.color, this.fg, this.size = 11.5});
  final String text;
  final Color? color, fg;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
    decoration: BoxDecoration(color: color ?? context.t.soft, borderRadius: BorderRadius.circular(10)),
    child: Text(
      text,
      style: context.b(size, w: 800, c: fg ?? (color == Tokens.yellow ? Tokens.onYellow : context.t.ink)),
    ),
  );
}

class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.size = 32});
  final String icon;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: context.t.soft, borderRadius: BorderRadius.circular(size * .32)),
    child: InkIcon(icon, size: size * .56),
  );
}

class Section extends StatelessWidget {
  const Section(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 7),
    child: Row(
      children: [
        Expanded(child: Semantics(container: true, header: true, child: Text(text, style: context.h(16, w: 500)))),
        ?trailing,
      ],
    ),
  );
}

/// Rows separated by hairlines inside one card.
class RowsCard extends StatelessWidget {
  const RowsCard(this.children, {super.key, this.color});
  final List<Widget> children;
  final Color? color;
  @override
  Widget build(BuildContext context) => InkCard(
    color: color,
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (final (i, w) in children.indexed) ...[
          if (i > 0) Divider(height: 1.5, thickness: 1.5, color: context.t.divider),
          w,
        ],
      ],
    ),
  );
}

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.title, this.sub, this.icon, this.leading, this.trailing, this.value, this.onTap, this.minHeight = 54});
  final String title;
  final String? sub, icon, value;
  final Widget? leading, trailing;
  final VoidCallback? onTap;
  final double minHeight;
  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(13, 6, 12, 6),
        child: Row(
          children: [
            if (leading != null || icon != null) ...[leading ?? IconTile(icon!), const SizedBox(width: 11)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // A switch already says this title itself.
                  ExcludeSemantics(excluding: trailing is InkSwitch, child: Text(title, style: context.b(14.5, w: 800))),
                  if (sub != null) Text(sub!, style: context.b(12.5, c: context.t.muted)),
                ],
              ),
            ),
            if (value != null)
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: Text(value!, textAlign: TextAlign.end, style: context.b(13, c: context.t.link, w: 800)),
                ),
              ),
            if (onTap != null && trailing == null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 2),
                child: InkIcon('next', size: 14, color: context.t.link, width: 3),
              ),
            ?trailing,
          ],
        ),
      ),
    );
    return onTap == null ? MergeSemantics(child: row) : Pressable(onTap: onTap, scale: .985, child: row);
  }
}

class Field extends StatelessWidget {
  const Field({super.key, required this.label, this.controller, this.hint, this.onTap, this.text, this.lines = 1, this.keyboard, this.onChanged, this.maxLength = 200, this.error, this.fieldKey});
  final String label;
  final String? hint, text, error;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final int lines, maxLength;
  final TextInputType? keyboard;
  final ValueChanged<String>? onChanged;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final box = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: error == null ? t.outline : const Color(0xFFD63D4E), width: error == null ? kOutline : 2.4),
      ),
      child: onTap != null
          ? Text(text ?? hint ?? '', style: context.b(14.5, c: text == null ? t.muted : t.ink))
          : TextField(
              key: fieldKey,
              controller: controller,
              onChanged: onChanged,
              keyboardType: keyboard,
              minLines: lines,
              maxLines: lines == 1 ? 1 : lines + 4,
              maxLength: maxLength,
              style: context.b(14.5),
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                counterText: '',
                hintText: hint,
                hintStyle: context.b(14.5, c: t.muted, w: 600),
              ),
            ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 3),
            // The box below already says the label.
            child: ExcludeSemantics(child: Text(label, style: context.b(12.5, w: 800))),
          ),
          onTap == null ? Semantics(label: label, child: box) : Pressable(onTap: onTap, label: '$label, ${text ?? hint ?? ''}', scale: .985, child: box),
          if (error != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6, top: 3),
              child: Semantics(
                liveRegion: true,
                child: Text(error!, style: context.b(12.5, c: t.dark ? const Color(0xFFFF9AA5) : const Color(0xFFB4213A), w: 800)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Outlined bar chart for a week.
class WeekBars extends StatelessWidget {
  const WeekBars({super.key, required this.values, required this.labels, required this.color, this.height = 62, this.unit = '', this.lastSoft = false});
  final List<int> values;
  final List<String> labels;
  final Color color;
  final double height;
  final String unit;
  final bool lastSoft;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final top = values.fold(1, (a, b) => b > a ? b : a);
    return InkCard(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, v) in values.indexed)
            Expanded(
              child: Semantics(
                label: '${labels[i]}: $v $unit',
                excludeSemantics: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: v / top),
                      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      builder: (_, x, _) => Container(
                        width: 25,
                        height: v == 0 ? 3 : 8 + (height - 8) * x,
                        decoration: BoxDecoration(
                          color: v == 0 ? t.track : (lastSoft && i == values.length - 1 ? t.soft : color),
                          border: v == 0 ? null : Border.all(color: t.outline, width: kOutline),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(2)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(child: Text(labels[i], style: context.b(10.5, w: 800))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile(this.value, this.label, {super.key});
  final String value, label;
  @override
  Widget build(BuildContext context) => InkCard(
    radius: 18,
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
    child: Column(
      children: [
        FittedBox(child: Text(value, style: context.h(20, w: 700))),
        Text(label, textAlign: TextAlign.center, style: context.b(11.5, w: 800)),
      ],
    ),
  );
}

/// Equal widths and equal heights, however long one label is.
Widget tiles(List<Widget> w, {double gap = 8}) => IntrinsicHeight(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, x) in w.indexed) ...[if (i > 0) SizedBox(width: gap), Expanded(child: x)],
    ],
  ),
);

/// Isolated left to right, so Arabic does not move the plus sign.
String xpText(int n) => '\u2066+$n XP\u2069';

class SpeechBubble extends StatelessWidget {
  const SpeechBubble(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 152),
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: const BorderRadiusDirectional.only(
        topStart: Radius.circular(14),
        topEnd: Radius.circular(14),
        bottomEnd: Radius.circular(14),
        bottomStart: Radius.circular(3),
      ),
      border: Border.all(color: const Color(0xFF17121F), width: 2),
    ),
    child: Text(text, style: context.b(12.5, w: 800, c: const Color(0xFF17121F), height: 1.2)),
  );
}

/// Shared page frame: header, scrolling body, optional pinned bottom.
class QuestPage extends StatelessWidget {
  const QuestPage({super.key, required this.title, this.subtitle, this.trailing, this.children = const [], this.back = true, this.root = false, this.bottom, this.onBack, this.color, this.inShell = true, this.onRefresh, this.controller});
  final String title;
  final String? subtitle;
  final Widget? trailing, bottom;
  final List<Widget> children;

  /// Destination pages have large titles and no back button.
  final bool back, root, inShell;
  final VoidCallback? onBack;
  final Color? color;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget list = ListView(
      controller: controller,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom != null ? 16 : (inShell ? 100 : 28)),
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 14, top: root ? 6 : 0),
          child: Row(
            children: [
              if (back && !root) ...[
                RoundButton('back', size: 44, iconSize: 20, label: context.l.back, onTap: onBack ?? () => goBack(context)),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(container: true, header: true, child: Text(title, style: context.h(root ? 27 : 22, w: 600, height: context.arabic ? 1.35 : 1.1))),
                    if (subtitle != null) Text(subtitle!, style: context.b(root ? 13 : 12.5, c: t.muted)),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
        ...children,
      ],
    );
    if (onRefresh != null) list = RefreshIndicator(onRefresh: onRefresh!, color: t.link, child: list);
    return Scaffold(
      backgroundColor: color ?? t.bg,
      body: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.only(top: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: bottom == null
                ? list
                : Column(
                    children: [
                      Expanded(child: list),
                      SafeArea(top: false, minimum: const EdgeInsets.only(bottom: 14), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: bottom)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

void goBack(BuildContext context) => context.canPop() ? context.pop() : context.go('/home');

void toast(BuildContext context, String text, {String? action, VoidCallback? onAction}) {
  final m = ScaffoldMessenger.maybeOf(context);
  m
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 4),
        persist: false,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 92),
        action: action == null ? null : SnackBarAction(label: action, onPressed: onAction!),
      ),
    );
}

/// Bottom sheet in the outlined style of design page 9.
Future<T?> openSheet<T>(BuildContext context, Widget Function(BuildContext) child, {Widget? peek}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  backgroundColor: Colors.transparent,
  barrierColor: context.t.dark ? const Color(0x99000000) : const Color(0x73182341),
  builder: (c) {
    final t = c.t;
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 40, bottom: MediaQuery.viewInsetsOf(c).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (peek != null) Align(alignment: const AlignmentDirectional(.7, 0), child: peek),
          Flexible(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 600),
              decoration: BoxDecoration(
                color: t.bg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
                border: Border.all(color: t.outline, width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 4),
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(color: t.dark ? t.muted : t.outline, borderRadius: BorderRadius.circular(3)),
                  ),
                  Flexible(child: child(c)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  },
);

/// A titled list of choices. Resolves to the picked value.
Future<T?> choose<T>(BuildContext context, String title, Map<T, String> options, T? current, {String? note}) => openSheet<T>(
  context,
  (c) => ListView(
    shrinkWrap: true,
    padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
    children: [
      Text(title, style: c.h(20)),
      const SizedBox(height: 10),
      if (note != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(note, style: c.b(13, c: c.t.muted))),
      RowsCard([
        for (final e in options.entries)
          InfoRow(
            title: e.value,
            onTap: () => Navigator.pop(c, e.key),
            trailing: e.key == current ? InkIcon('check', size: 18, color: c.t.link, width: 3, label: c.l.selected) : const SizedBox(width: 18),
          ),
      ]),
    ],
  ),
);

Future<bool> confirm(BuildContext context, String title, String body, String action, {bool danger = false}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, textAlign: TextAlign.center, style: c.h(20)),
              const SizedBox(height: 8),
              Text(body, textAlign: TextAlign.center, style: c.b(14, c: c.t.muted)),
              const SizedBox(height: 18),
              PillButton(action, tone: danger ? Tone.danger : Tone.yellow, onTap: () => Navigator.pop(c, true)),
              LinkButton(c.l.cancel, onTap: () => Navigator.pop(c, false)),
            ],
          ),
        ),
      ),
    ) ??
    false;

Future<int?> pickMinute(BuildContext context, int? initial) async {
  final m = initial ?? 9 * 60;
  final r = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: m ~/ 60 % 24, minute: m % 60),
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true), child: child!),
  );
  return r == null ? null : r.hour * 60 + r.minute;
}

Future<int?> askNumber(BuildContext context, String title, int initial, {int min = 1, int max = 100000, String? unit}) async {
  final c = TextEditingController(text: '$initial');
  return openSheet<int>(
    context,
    (s) => StatefulBuilder(
      builder: (s, set) {
        final v = int.tryParse(c.text.trim());
        final ok = v != null && v >= min && v <= max;
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: s.h(20)),
              const SizedBox(height: 10),
              Field(
                label: unit ?? title,
                controller: c,
                keyboard: const TextInputType.numberWithOptions(signed: true),
                onChanged: (_) => set(() {}),
                error: ok ? null : s.l.numberRange(min, max),
              ),
              PillButton(s.l.save, onTap: ok ? () => Navigator.pop(s, v) : null),
            ],
          ),
        );
      },
    ),
  );
}
