// lang_text_scale.dart
//
// Place at: lib/core/lang_text_scale.dart
//
// SINGLE-LANGUAGE MODE: shows ONLY the current LangPreference's text
// (English or Urdu) — not both together anymore. Default is English
// until an explicit preference is saved (see
// lang_preference_repository.dart / Patient Registration).
//
// This is the one file that changed to switch the whole app over. Every
// screen already calls BilingualLine(en, ur, ...) directly, or uses
// SimpleTopBar(titleUrdu: ...) / BigActionTile(labelUrdu: ...) /
// BigPrimaryButton(labelUrdu: ...) — and those three all delegate to
// BilingualLine internally (see widgets/big_action_tile.dart). Since the
// call signature here hasn't changed, only what it renders, none of
// those ~20 screens need any edits.

import 'package:flutter/material.dart';

/// The two languages this app supports.
enum AppLang { en, ur }

/// Global language preference, exposed via InheritedNotifier so any widget
/// can listen to it and rebuild when it changes.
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

/// Put this once near the root of your app (wrapping runApp's child), so
/// any widget can read/listen to the preference via LangPreferenceScope.of.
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

/// Wraps English-language content. Renders [child] only when English is
/// the current preference; otherwise renders nothing (zero size).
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

/// Wraps Urdu-language content. Renders [child] — right-to-left, in the
/// Urdu font — only when Urdu is the current preference; otherwise
/// renders nothing (zero size).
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

/// Shows the English OR Urdu text for one piece of content — whichever is
/// the current LangPreference — instead of showing both. Default: English.
///
/// Same widget, same call signature (`BilingualLine(en, ur, ...)`), used
/// everywhere across the app (labels, headers, list rows, dialogs,
/// buttons). Only what it renders changed, not how it's called.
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

/// Legacy alias kept for any older call sites — same single-language
/// behavior as BilingualLine, just with a slightly different call shape
/// (named en/ur instead of positional).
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
