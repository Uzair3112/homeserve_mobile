import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final Widget? bottomNavigationBar;
  final bool showBackButton;
  final Widget? leading;

  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.bottomNavigationBar,
    this.showBackButton = false,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title != null || showBackButton
          ? AppBar(
              title: Text(title ?? ''),
              actions: actions,
              automaticallyImplyLeading: showBackButton,
              leading: leading,
            )
          : null,
      body: body,
      bottomNavigationBar: bottomNavigationBar,
      backgroundColor: AppColors.bgPrimary,
    );
  }
}
