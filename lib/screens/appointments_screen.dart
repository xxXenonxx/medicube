import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() =>
      _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>{
  late Future<List<Appointment>> _appointmentsFuture;

  @override
  void initState(){
    super.initState();
    _appointmentsFuture = ServiceScope.of(context).store.getAll();
  }

  void _loadAppointments() {
    setState(() {
      _appointmentsFuture =
          ServiceScope.of(context).store.getAll();
    });
  }

  Future<void> _deleteAppointment(int id) async{
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete appointment?'),
          content: const Text(
            'Are you sure you want to delete this booking?',
          ),
          actions: [
            TextButton(
              key: K.cancelDelete,
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              key: K.confirmDelete,
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ServiceScope.of(context).store.delete(id);
      _loadAppointments();
    }
  }



  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text('My appointments'),
      ),
      body: FutureBuilder<List<Appointment>>(
        future: _appointmentsFuture,
        builder: (context, snapshot){
          if (snapshot.connectionState == ConnectionState.waiting){
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (snapshot.hasError){
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );



          }
          final appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return const Center(
              child: Text(
                'No bookings yet.',
                key: K.emptyAppointments
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
            final appointment = appointments[index];

            return Card(
              key: K.appointmentCard(appointment.id!),
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(
                appointment.patientName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Doctor: ${appointment.doctorName}'),
                  Text('Date: ${appointment.date}'),
                  Text('Time: ${appointment.time}'),
              ],
              ),
              trailing: IconButton(
                key: K.appointmentDelete(appointment.id!),
                icon: const Icon(
                  Icons.delete,
                  color: Colors.red,
                ),
                onPressed: () {
                  _deleteAppointment(appointment.id!);
                },
              ),
            ),
          );
        },
      );
          },
      ),
    );
  }
}
