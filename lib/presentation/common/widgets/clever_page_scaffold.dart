import 'package:flutter/material.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/utils/custom_snackbar.dart';
import 'clever_page_header.dart';

/// Shared page shell enforcing Clever's canonical layout:
/// pinned [CleverPageHeader], scroll-safe or flexible [body] with consistent
/// horizontal rhythm, and an optional pinned [bottomBar] protected by
/// `SafeArea(top: false)`.
class CleverPageScaffold extends StatelessWidget {
  final String title;
  final TextStyle? titleStyle;
  final Widget body;
  final VoidCallback? onClose;
  final bool? showBack;
  final Widget? headerTrailing;
  final Color? headerBackgroundColor;
  final Color? headerForegroundColor;
  final Object? headerHeroTag;
  final Color backgroundColor;
  final Widget? background;
  final bool scrollable;
  final EdgeInsetsGeometry contentPadding;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;
  final Widget? bottomBar;
  final EdgeInsetsGeometry bottomBarPadding;
  final BoxDecoration? bottomBarDecoration;
  final bool resizeToAvoidBottomInset;

  const CleverPageScaffold({
    super.key,
    required this.title,
    this.titleStyle,
    required this.body,
    this.onClose,
    this.showBack,
    this.headerTrailing,
    this.headerBackgroundColor,
    this.headerForegroundColor,
    this.headerHeroTag,
    this.backgroundColor = CleverColors.bgCanvas,
    this.background,
    this.scrollable = false,
    this.contentPadding = const EdgeInsets.fromLTRB(
      CleverSpacing.space24,
      CleverSpacing.space24,
      CleverSpacing.space24,
      CleverSpacing.space32,
    ),
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.onDrag,
    this.bottomBar,
    this.bottomBarPadding = const EdgeInsets.fromLTRB(
      CleverSpacing.space24,
      CleverSpacing.space12,
      CleverSpacing.space24,
      CleverSpacing.space16,
    ),
    this.bottomBarDecoration,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget header = CleverPageHeader(
      title: title,
      titleStyle: titleStyle,
      onClose: onClose,
      showBack: showBack,
      trailing: headerTrailing,
      backgroundColor: headerBackgroundColor,
      foregroundColor: headerForegroundColor,
    );

    if (headerHeroTag != null) {
      header = Hero(
        tag: headerHeroTag!,
        child: Material(type: MaterialType.transparency, child: header),
      );
    }

    Widget mainBody = body;
    if (scrollable) {
      final resolved = contentPadding.resolve(Directionality.of(context));
      final bottomSafe =
          bottomBar == null ? MediaQuery.paddingOf(context).bottom : 0.0;
      final effectivePadding = EdgeInsets.fromLTRB(
        resolved.left,
        resolved.top,
        resolved.right,
        resolved.bottom + bottomSafe,
      );
      mainBody = SingleChildScrollView(
        keyboardDismissBehavior: keyboardDismissBehavior,
        padding: effectivePadding,
        child: body,
      );
    }

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(child: mainBody),
        if (bottomBar != null)
          Container(
            decoration: bottomBarDecoration,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: bottomBarPadding,
                child: bottomBar!,
              ),
            ),
          ),
      ],
    );

    final Widget shellBody = bottomBar != null
        ? CleverToastInset(bottomOffset: 88, child: column)
        : column;

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: background != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                background!,
                shellBody,
              ],
            )
          : shellBody,
    );
  }
}
