// lib/providers/appointment_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/appointment.dart';
import '../services/appointment_service.dart';

class AppointmentProvider extends ChangeNotifier {
  final AppointmentService _svc = AppointmentService();

  // In‑memory copy of appointments (sorted by due time).
  List<Appointment> _appointments = [];
  List<Appointment> get appointments => List.unmodifiable(_appointments);

  // Keeps a Timer per appointment key – so we can cancel/reschedule.
  final Map<int, Timer> _timers = {};

  /// Init: load box, start listeners, schedule timers.
  Future<void> init() async {
    await _loadAll();
    _listenToBoxChanges();
  }

  /// Load everything from Hive once.
  Future<void> _loadAll() async {
    _appointments =
        (await _svc.getAll())
            .where((a) => !a.isOverdue) // we ignore past ones
            .toList()
          ..sort((a, b) => a.dueDateTime.compareTo(b.dueDateTime));

    // Cancel any existing timers (defensive).
    _timers.values.forEach((t) => t.cancel());
    _timers.clear();

    // Schedule timers for the next *n* appointments.
    for (final appt in _appointments) {
      _scheduleTimer(appt);
    }

    notifyListeners();
  }

  /// Listen for add/remove/update in the box.
  void _listenToBoxChanges() {
    _svc.changes.listen((event) async {
      // event.key is the Hive key, event.deleted is true if removed.
      if (event.deleted) {
        // Remove from list & cancel timer.
        _appointments.removeWhere((a) => a.key == event.key);
        _timers[event.key]?.cancel();
        _timers.remove(event.key);
      } else {
        // Grab the fresh object (added or updated).
        final b = await _svc.box;
        final appt = b.get(event.key) as Appointment;

        // Replace or add.
        _appointments.removeWhere((a) => a.key == event.key);
        _appointments.add(appt);

        // Reschedule.
        _timers[event.key]?.cancel();
        if (!appt.isOverdue) _scheduleTimer(appt);
      }

      // Keep sorted
      _appointments.sort((a, b) => a.dueDateTime.compareTo(b.dueDateTime));
      notifyListeners();
    });
  }

  /// Add a new appointment (public API)
  Future<void> add(String content, DateTime due) async {
    final appt = Appointment(content: content, dueDateTime: due);
    await _svc.add(appt);
  }

  /// Update an existing appointment
  Future<void> update(int key, Appointment updated) async {
    await _svc.update(key, updated);
  }

  /// Delete an appointment
  Future<void> delete(int key) async {
    await _svc.delete(key);
  }

  /// -----------------------------------------------------------------------
  ///  Timer Logic
  /// -----------------------------------------------------------------------

  /// Schedules a single one‑shot timer for the appointment.
  void _scheduleTimer(Appointment appt) {
    final now = DateTime.now();
    final delay = appt.dueDateTime.difference(now);
    if (delay.isNegative) return; // should have been filtered out

    final timer = Timer(delay, () => _onAppointmentDue(appt));
    _timers[appt.key] = timer;
  }

  /// Called when an appointment’s due time has arrived.
  void _onAppointmentDue(Appointment appt) {
    // 1️⃣ Do whatever you want here:
    //     - Show a local notification
    //     - Push a UI event
    //     - Mark it as "done"

    // Example: remove it automatically (optional)
    // _appointments.removeWhere((a) => a.key == appt.key);
    // _timers[appt.key]?.cancel();
    // _timers.remove(appt.key);
    // notifyListeners();

    // For demo we just fire a simple callback:
    _notifyDue(appt);
  }

  /// Example: a simple callback that listeners can subscribe to.
  final StreamController<Appointment> _dueStreamController =
      StreamController.broadcast();
  Stream<Appointment> get onDue => _dueStreamController.stream;

  void _notifyDue(Appointment appt) {
    _dueStreamController.add(appt);
  }

  @override
  void dispose() {
    _timers.values.forEach((t) => t.cancel());
    _dueStreamController.close();
    super.dispose();
  }
}
