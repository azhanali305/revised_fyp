import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../core/lang_text_scale.dart';

/// A large, high-contrast dashboard tile with an icon + label.
/// Used for the main navigation grids on both dashboards.
///
/// [labelUrdu] is optional — pass it to show this tile's label in
/// whichever language is the current LangPreference (English or Urdu).
/// If omitted, the tile always shows [label], unaffected by preference.
class BigActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? labelUrdu;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  const BigActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.labelUrdu,
    this.color = AppColors.primary,
    this.background = AppColors.primaryLight,
  });

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    );

    final labelWidget = labelUrdu == null
        ? Text(
            label,
            textAlign: TextAlign.center,
            style: labelStyle,
          )
        : BilingualLine(
            label,
            labelUrdu!,
            style: labelStyle,
            textAlign: TextAlign.center,
            maxLines: 1,
          );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.divider),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F223142),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 34, color: color),
              ),
              const SizedBox(height: 14),
              labelWidget,
            ],
          ),
        ),
      ),
    );
  }
}

/// A full-width, extra-large primary call-to-action button.
/// Meant to be unmissable and easy to tap for patients.
///
/// [labelUrdu] is optional — pass it to show this button's label in
/// whichever language is the current LangPreference (English or Urdu).
class BigPrimaryButton extends StatelessWidget {
  final String label;
  final String? labelUrdu;
  final IconData? icon;
  final VoidCallback onTap;
  final Color color;
  final Color textColor;

  const BigPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.labelUrdu,
    this.icon,
    this.color = AppColors.accent,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final labelWidget = labelUrdu == null
        ? Text(label)
        : BilingualLine(
            label,
            labelUrdu!,
            textAlign: TextAlign.center,
            style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 15),
          );

    return SizedBox(
      width: double.infinity,
      // BilingualLine now renders a single line (English or Urdu, per
      // preference) rather than stacking both, so the original 72px
      // fits regardless of whether labelUrdu is supplied.
      height: 72,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 0,
          padding: EdgeInsets.zero,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 26),
              const SizedBox(width: 12),
            ],
            labelWidget,
          ],
        ),
      ),
    );
  }
}

/// Simple section title used to break up dashboards / list pages.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}

/// A rounded card wrapper with consistent padding/border used for list rows.
class AppListCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const AppListCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.divider),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A round icon-badge, e.g. for categories or avatars-without-photos.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final double size;

  const IconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.primary,
    this.background = AppColors.primaryLight,
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// A simple top app bar used consistently across inner pages, with a big
/// back button and optional trailing action (e.g. "+ Add").
///
/// [titleUrdu] is optional — pass it to show the title in whichever
/// language is the current LangPreference (English or Urdu). If
/// omitted, the title always shows [title].
class SimpleTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? titleUrdu;
  final Widget? trailing;
  final Color color;

  const SimpleTopBar({
    super.key,
    required this.title,
    this.titleUrdu,
    this.trailing,
    this.color = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: preferredSize.height,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 22),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: titleUrdu == null
          ? Text(title, style: TextStyle(color: color))
          : BilingualLine(
              title,
              titleUrdu!,
              style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700),
              maxLines: 1,
            ),
      actions: trailing == null
          ? null
          : [Padding(padding: const EdgeInsets.only(right: 12), child: trailing!)],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
