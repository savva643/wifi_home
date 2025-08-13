import 'package:flutter/material.dart';

class RouterMenuItem {
  final String title;
  final IconData icon;
  final List<RouterMenuItem>? children;
  final Widget? screen;

  const RouterMenuItem({
    required this.title,
    required this.icon,
    this.children,
    this.screen,
  });
}