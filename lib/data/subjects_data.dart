import 'package:flutter/material.dart';
import '../models/subject_model.dart';

/// Simple static data source for the Dashboard's subject list.
/// In a real app this would come from an API or database layer, but the
/// controller/service pattern used here means swapping this out later
/// would not require any UI changes.
class SubjectsData {
  static const List<SubjectModel> subjects = [
    SubjectModel(
      name: 'Mobile App Development',
      description:
          'Covers the fundamentals of building cross-platform mobile '
          'applications using Flutter and Dart, including widgets, state '
          'management, navigation, and working with device APIs.',
      schedule: 'Mon & Wed, 10:00 AM - 11:30 AM, Room 204',
      icon: Icons.phone_android,
      color: Colors.indigo,
    ),
    SubjectModel(
      name: 'Software Re-engineering',
      description:
          'Explores techniques for analyzing, restructuring, and '
          'modernizing legacy software systems, including reverse '
          'engineering, refactoring, and migration strategies.',
      schedule: 'Tue & Thu, 1:00 PM - 2:30 PM, Room 118',
      icon: Icons.build_circle,
      color: Colors.teal,
    ),
    SubjectModel(
      name: 'Management Information Systems (MIS)',
      description:
          'Introduces how organizations use information systems to '
          'support decision-making, coordination, and control, blending '
          'business processes with information technology.',
      schedule: 'Fri, 9:00 AM - 12:00 PM, Room 305',
      icon: Icons.insights,
      color: Colors.deepOrange,
    ),
  ];
}
