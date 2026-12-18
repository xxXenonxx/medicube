import 'package:flutter/material.dart';
import 'package:medibook/models/doctor.dart';
import 'package:medibook/screens/appointments_screen.dart';
import 'package:medibook/screens/booking_screen.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../contract/services.dart';
import 'login_screen.dart';
import 'package:medibook/theme.dart';

class DoctorsScreen extends StatefulWidget{
  const DoctorsScreen ({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();

}

class _DoctorsScreenState extends State<DoctorsScreen>{
  late Future<List<Doctor>> _doctorsFuture;

  @override
  void initState() {
    super.initState();
    _doctorsFuture = ServiceScope.of(context).api.fetchDoctors();
  }

  void _retry() {
    setState(() {
      _doctorsFuture = ServiceScope.of(context).api.fetchDoctors();
    });
  }

  Future<void> _logout() async {
    await ServiceScope.of(context).auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context){
    final email = ServiceScope.of(context).auth.currentEmail;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;


    return Scaffold(
      appBar: AppBar(
        title: const Text('MediBook - Doctors'),
        actions: [
          IconButton(
              key: K.openAppointments,
             icon: Icon(Icons.calendar_month),
              onPressed: (){
                Navigator.push(context, MaterialPageRoute(builder: (_)=>const AppointmentsScreen(),),);

          },),
          IconButton( key: K.logout,
            icon: const Icon(Icons.logout),
            onPressed: _logout,),
        ],
      ),
      body: Padding(padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(
          'Hello, $email',
          key: K.greeting,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
          const SizedBox(height: 12),
          Expanded(child: FutureBuilder<List<Doctor>>(
            future: _doctorsFuture,
            builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
            child: CircularProgressIndicator(
            key: K.doctorsLoading,
            ),
          );
            }
            if (snapshot.hasError){
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Failed to load doctors: ${snapshot.error}',
                      key: K.doctorsError,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _retry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            final doctors = snapshot.data ?? [];

            if (doctors.isEmpty) {
              return const Center(child: Text('No doctors available.'));
            }

            final scrollController = ScrollController();

            return Scrollbar(
              controller: scrollController,
              thumbVisibility: true,
              child: ListView.builder(
                controller: scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: doctors.length,
                itemBuilder: (context, index) {
                  final doctor = doctors[index];
                  return Card(
                    key: K.doctorCard(doctor.id),
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingScreen(
                              doctorId: doctor.id,
                              doctorName: doctor.name,
                              city: doctor.city,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colorScheme.primary,
                              child: const Icon(Icons.person, color: Colors.white),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doctor.name,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    doctor.city,
                                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                  Text(
                                    doctor.phone,
                                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
            }
          ))


          ],
        ),
      ),
    );
  }
}
