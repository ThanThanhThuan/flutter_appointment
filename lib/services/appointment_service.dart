// lib/services/appointment_service.dart
import 'package:hive/hive.dart';
import '../models/appointment.dart';

class AppointmentService {
  static const _boxName = 'appointments';

  /// Lazily open the box (or use `await Hive.openBox<Appointment>(_boxName)` in `init`).
  Future<Box<Appointment>> get box async =>
      await Hive.openBox<Appointment>(_boxName);

  /// CRUD helpers – they are just thin wrappers so we keep the provider clean.
  Future<void> add(Appointment appt) async {
    final b = await box;
    await b.add(appt);
  }

  Future<void> update(int key, Appointment appt) async {
    final b = await box;
    await b.put(key, appt);
  }

  Future<void> delete(int key) async {
    final b = await box;
    await b.delete(key);
  }

  Future<List<Appointment>> getAll() async {
    final b = await box;
    return b.values.toList();
  }

  /// Stream that emits whenever **any** key in the box changes.
  Stream<BoxEvent> get changes async* {
    final b = await box;
    yield* b.watch();
  }
}
