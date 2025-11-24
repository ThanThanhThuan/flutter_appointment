// pages/appointments_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../models/appointment.dart';

class AppointmentsPage extends StatelessWidget {
  const AppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();

    // Optional: listen to the “due” stream for real‑time events
    provider.onDue.listen((appt) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('💬 “${appt.content}” is now due!'),
          backgroundColor: Colors.orangeAccent,
        ),
      );
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Upcoming Appointments')),
      body: ListView.builder(
        itemCount: provider.appointments.length,
        itemBuilder: (_, i) {
          final appt = provider.appointments[i];
          return ListTile(
            title: Text(appt.content),
            subtitle: Text(
              'Due: ${appt.dueDateTime.toLocal()}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => provider.delete(appt.key),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAddDialog(context),
      ),
    );
  }

  void _showAddDialog(BuildContext ctx) {
    final contentController = TextEditingController();
    DateTime? due;

    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('New Appointment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: contentController,
              decoration: const InputDecoration(labelText: 'What?'),
            ),
            TextButton(
              child: const Text('Pick due time'),
              onPressed: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: now.add(const Duration(days: 1)),
                  firstDate: now,
                  lastDate: DateTime(now.year + 10),
                );
                if (picked == null) return;
                final time = await showTimePicker(
                  context: ctx,
                  initialTime: TimeOfDay.now(),
                );
                if (time == null) return;
                due = DateTime(
                  picked.year,
                  picked.month,
                  picked.day,
                  time.hour,
                  time.minute,
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            child: const Text('Add'),
            onPressed: () {
              if (contentController.text.isEmpty || due == null) return;
              ctx.read<AppointmentProvider>().add(contentController.text, due!);
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }
}
