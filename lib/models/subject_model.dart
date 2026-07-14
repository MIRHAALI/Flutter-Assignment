import 'package:flutter/material.dart';

/// Plain data model representing a subject shown on the Dashboard and
/// passed to the Detail screen when tapped.
class SubjectModel {
  final String name;
  final String description;
  final String schedule;
  final IconData icon;
  final Color color;

  const SubjectModel({
    required this.name,
    required this.description,
    required this.schedule,
    required this.icon,
    required this.color,
  });
}
