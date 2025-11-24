// main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'providers/appointment_provider.dart';
import 'models/appointment.dart';
import 'pages/appointments_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hive setup
  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  Hive.registerAdapter(AppointmentAdapter()); // generated code

  // Run app
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final p = AppointmentProvider();
        p.init(); // load data + start timers
        return p;
      },
      child: MaterialApp(
        title: 'Appointments',
        theme: ThemeData(primarySwatch: Colors.teal),
        home: const AppointmentsPage(),
      ),
    );
  }
}
