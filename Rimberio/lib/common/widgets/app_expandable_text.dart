// intl, exported by easy_localization, has its own TextDirection
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:service_provider/core/const/app_color.dart';

/// Long text cut to [maxLines] with a tappable "View More" / "View Less".
///
/// The text is measured first so the link is never eaten by the ellipsis,
/// and it is dropped completely when the text already fits.
class AppExpandableText extends StatefulWidget {
  const AppExpandableText({
    super.key,
    required this.text,
    required this.isExpanded,
    required this.onToggle,
    required this.style,
    this.maxLines = 7,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final bool isExpanded;
  final VoidCallback onToggle;
  final TextStyle style;
  final int maxLines;
  final TextAlign textAlign;

  @override
  State<AppExpandableText> createState() => _AppExpandableTextState();
}

class _AppExpandableTextState extends State<AppExpandableText> {
  late final TapGestureRecognizer _recognizer;

  @override
  void initState() {
    super.initState();
    _recognizer = TapGestureRecognizer()..onTap = () => widget.onToggle();
  }

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  bool _fitsInMaxLines({
    required String body,
    required InlineSpan? link,
    required double maxWidth,
    required TextDirection direction,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        style: widget.style,
        children: [
          TextSpan(text: body),
          if (link != null) link,
        ],
      ),
      maxLines: widget.maxLines,
      textAlign: widget.textAlign,
      textDirection: direction,
    );
    painter.layout(maxWidth: maxWidth);
    final fits = !painter.didExceedMaxLines;
    painter.dispose();
    return fits;
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text.trim();
    if (text.isEmpty) {
      return const SizedBox.shrink();
    }

    final linkStyle = widget.style.copyWith(color: AppColor.secondaryColor_400);
    final linkLabel = widget.isExpanded ? 'View Less'.tr() : 'View More'.tr();

    return LayoutBuilder(
      builder: (context, constraints) {
        final direction = Directionality.of(context);

        Widget withLink(String body) {
          return RichText(
            textAlign: widget.textAlign,
            textDirection: direction,
            text: TextSpan(
              style: widget.style,
              children: [
                TextSpan(text: body),
                TextSpan(
                  text: linkLabel,
                  style: linkStyle,
                  recognizer: _recognizer,
                ),
              ],
            ),
          );
        }

        if (widget.isExpanded) {
          return withLink('$text ');
        }

        final measuredLink = TextSpan(text: linkLabel, style: linkStyle);
        if (_fitsInMaxLines(
          body: '$text ',
          link: measuredLink,
          maxWidth: constraints.maxWidth,
          direction: direction,
        )) {
          return withLink('$text ');
        }

        // Longest cut that still leaves room for the link on the last line
        final characters = text.characters;
        int low = 0;
        int high = characters.length;
        int best = 0;
        while (low <= high) {
          final middle = (low + high) ~/ 2;
          final candidate = '${characters.take(middle)}... ';
          if (_fitsInMaxLines(
            body: candidate,
            link: measuredLink,
            maxWidth: constraints.maxWidth,
            direction: direction,
          )) {
            best = middle;
            low = middle + 1;
          } else {
            high = middle - 1;
          }
        }

        return withLink('${characters.take(best).toString().trimRight()}... ');
      },
    );
  }
}
