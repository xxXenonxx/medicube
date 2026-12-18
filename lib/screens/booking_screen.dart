import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medibook/contract/service_scope.dart';
import 'package:medibook/screens/appointments_screen.dart';
import '../contract/keys.dart';
import '../models/appointment.dart';
import '../utils/validators.dart';

class BookingScreen extends StatefulWidget {
  final int doctorId;
  final String doctorName;
  final String city;

  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>{
  final _formKey = GlobalKey<FormState>();

  final _patientController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  Future<void> _selectDate () async{
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (selected != null) {
      _dateController.text = DateFormat('yyyy-MM-dd').format(selected);
    }
  }

  Future<void> _selectTime () async{
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (selected !=null){
      final hour = selected.hour.toString().padLeft(2, '0');
      final minute = selected.minute.toString().padLeft(2, '0');

      _timeController.text = '$hour:$minute';
    }

  }
  bool _saving = false;
  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final services = ServiceScope.of(context);
      final email = services.auth.currentEmail;

      if (email == null) {
        throw Exception('No signed-in user');
      }

      final appointment = Appointment(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        patientName: _patientController.text.trim(),
        phone: _phoneController.text,
        date: _dateController.text,
        time: _timeController.text,
        userEmail: email,
      );

      await services.store.insert(appointment);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking saved')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AppointmentsScreen(),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  void dispose() {
    _patientController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context){
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                key: K.bookingDoctorCard,
                color: colorScheme.secondary,
                child: ListTile(
                  title: Text(
                    widget.doctorName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(widget.city),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: K.patientName,
                controller: _patientController,
                decoration: const InputDecoration(
                  labelText: 'Patient name',
                ),
                validator: validatePatientName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: K.phone,
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Patient phone',
                ),
                validator: validatePhone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: K.date,
                controller: _dateController,
                readOnly: true,
                onTap: _selectDate,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: validateDate,
              ),

              const SizedBox(height: 16),

              TextFormField(
                key: K.time,
                controller: _timeController,
                readOnly: true,
                onTap: _selectTime,
                decoration: const InputDecoration(
                  labelText: 'Time',
                  suffixIcon: Icon(Icons.access_time),
                ),
                validator: validateTime,
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                key: K.confirm,
                onPressed: _saving ? null : _confirmBooking,
                child: _saving
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text('Confirm booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
