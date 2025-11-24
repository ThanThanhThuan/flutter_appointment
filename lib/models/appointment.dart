// lib/models/appointment.dart
import 'package:hive/hive.dart';

part 'appointment.g.dart'; // <-- run `flutter packages pub run build_runner build`

@HiveType(typeId: 0)
class Appointment extends HiveObject {
  @HiveField(0)
  final String content;

  @HiveField(1)
  final DateTime dueDateTime;

  Appointment({required this.content, required this.dueDateTime});

  /// Useful helper to know if this appointment is already overdue.
  bool get isOverdue => dueDateTime.isBefore(DateTime.now());
}
