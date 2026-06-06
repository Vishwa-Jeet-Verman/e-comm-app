import 'package:flutter/material.dart';

/// A simple body wrapper that applies the tri-colour gradient background
/// and standard padding. The persistent top bar is handled by [AppShell],
/// so no AppBar is rendered here.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,   // kept for semantic/debug purposes
    required this.child,
    this.bottomNavigationBar,
    this.floatingActionButton,
    // Legacy params accepted but ignored — top bar is now in AppShell
    this.leading,
    this.titleWidget,
    this.actions,
    this.showProfileAction = true,
    this.showDefaultActions = true,
    this.centerTitle = false,
  });

  final String title;
  final Widget child;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Widget? leading;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool showProfileAction;
  final bool showDefaultActions;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFEEDF), Color(0xFFFFFFFF), Color(0xFFE8F6E8)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
