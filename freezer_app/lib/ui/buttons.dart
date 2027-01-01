import 'package:freezer_app/ui/drawings.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Shrinks a little while pressed. Every button of the app is one of these.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.onPressed,
    required this.child,
    this.label,
    this.color = Colors.transparent,
    this.shape = const StadiumBorder(),
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget child;

  /// What a screen reader says, when the child's own text is not enough.
  final String? label;
  final Color color;
  final ShapeBorder shape;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      label: widget.label,
      child: AnimatedScale(
        scale: _pressed && !MediaQuery.disableAnimationsOf(context) ? .97 : 1,
        duration: const Duration(milliseconds: 140),
        curve: easeOut,
        child: Material(
          color: widget.color,
          shape: widget.shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onPressed,
            onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
            child: widget.label == null
                ? widget.child
                : ExcludeSemantics(child: widget.child),
          ),
        ),
      ),
    ),
  );
}

class PillButton extends StatelessWidget {
  const PillButton(
    this.text, {
    required this.onPressed,
    required this.color,
    this.textColor = Palette.night,
    this.height = 52,
    this.glyph,
    super.key,
  });

  final String text;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final double height;
  final Glyph? glyph;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    color: color,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            if (glyph case final glyph?) LineIcon(glyph, weight: 3),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyles.button.copyWith(
                  color: textColor,
                  fontSize: height < 60 ? 16 : 17,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class RoundButton extends StatelessWidget {
  const RoundButton(
    this.glyph, {
    required this.label,
    required this.onPressed,
    this.color = Colors.transparent,
    super.key,
  });

  final Glyph glyph;
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    label: label,
    color: color,
    child: SizedBox.square(
      dimension: 48,
      child: Center(child: LineIcon(glyph)),
    ),
  );
}
