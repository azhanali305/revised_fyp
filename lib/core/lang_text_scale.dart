import 'package:flutter/material.dart';

enum AppLang { en, ur }

class LangPreference extends ChangeNotifier {
  LangPreference(this._lang);

  AppLang _lang;
  AppLang get lang => _lang;

  void setLang(AppLang lang) {
    if (_lang == lang) return;
    _lang = lang;
    notifyListeners();
  }

  void toggle() => setLang(_lang == AppLang.en ? AppLang.ur : AppLang.en);
}


class LangPreferenceScope extends InheritedNotifier<LangPreference> {
  const LangPreferenceScope({
    super.key,
    required LangPreference notifier,
    required super.child,
  }) : super(notifier: notifier);

  static LangPreference of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<LangPreferenceScope>();
    assert(scope != null, 'No LangPreferenceScope found in context');
    return scope!.notifier!;
  }
}

class EnglishText extends StatelessWidget {
  const EnglishText({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pref = LangPreferenceScope.of(context);
    if (pref.lang != AppLang.en) return const SizedBox.shrink();
    return child;
  }
}

class UrduText extends StatelessWidget {
  const UrduText({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pref = LangPreferenceScope.of(context);
    if (pref.lang != AppLang.ur) return const SizedBox.shrink();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontFamily: 'NotoNastaliqUrdu'),
        child: child,
      ),
    );
  }
}

class BilingualLine extends StatelessWidget {
  const BilingualLine(
    this.en,
    this.ur, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.wrap = false,
  });

  final String en;
  final String ur;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final pref = LangPreferenceScope.of(context);
    final isUrdu = pref.lang == AppLang.ur;
    final text = isUrdu ? ur : en;

    Widget line = Text(
      text,
      style: style,
      textAlign: textAlign,
      maxLines: wrap ? maxLines : (maxLines ?? 1),
      overflow: wrap ? TextOverflow.visible : TextOverflow.ellipsis,
      softWrap: wrap,
    );

    if (isUrdu) {
      line = Directionality(
        textDirection: TextDirection.rtl,
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontFamily: 'NotoNastaliqUrdu'),
          child: line,
        ),
      );
    }

    return line;
  }
}

class BilingualText extends StatelessWidget {
  const BilingualText({
    super.key,
    required this.en,
    required this.ur,
    this.style,
  });

  final String en;
  final String ur;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return BilingualLine(en, ur, style: style, wrap: true, maxLines: null);
  }
}
