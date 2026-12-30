import 'package:flutter/material.dart';

/// A full-screen form with one button that stays at the bottom.
class FullScreenForm extends StatelessWidget {
  const FullScreenForm({
    super.key,
    required this.title,
    required this.children,
    required this.button,
  });

  final String title;
  final List<Widget> children;
  final Widget button;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0B111C),
    appBar: AppBar(
      backgroundColor: const Color(0xFF101725),
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(padding: const EdgeInsets.all(12), child: button),
      ),
    ),
  );
}
