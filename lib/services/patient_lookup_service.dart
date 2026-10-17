import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fyp_revised/services/patient_data_service.dart';

class PatientLookupService {
  static const maxPatientsPerCaregiver = 5;

  static Future<String?> getCurrentPatientId() async {
    final localActive = PatientDataService.getActivePatientId();
    if (localActive != null) return localActive;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    final query = await FirebaseFirestore.instance
        .collection('patients')
        .where('caregiverId', isEqualTo: uid)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return null;

    final patientId = query.docs.first.id;
    await PatientDataService.setActivePatient(patientId);
    return patientId;
  }

  static Future<List<Map<String, dynamic>>> getAllPatients() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];


  final query = await FirebaseFirestore.instance
      .collection('patients')
      .where('caregiverId', isEqualTo: uid)
      .get();


    return query.docs.map((d) => {'id': d.id, ...d.data()}).toList();

  }

  static Future<bool> hasReachedPatientLimit() async {
    final patients = await getAllPatients();
    return patients.length >= maxPatientsPerCaregiver;
  }
}