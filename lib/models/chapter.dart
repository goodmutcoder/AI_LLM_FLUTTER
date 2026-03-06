import 'package:flutter/material.dart';

class Chapter {
  final String number;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> tags;
  final Widget Function() screenBuilder;

  const Chapter({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tags,
    required this.screenBuilder,
  });
}
