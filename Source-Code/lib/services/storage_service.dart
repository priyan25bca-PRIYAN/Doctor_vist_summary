import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/patient_model.dart';
import '../models/visit_model.dart';

class StorageService {
  static const _visitsKey = 'doctor_visit_summary.visits';
  static const _patientKey = 'doctor_visit_summary.patient';

  Future<List<VisitModel>> loadVisits() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_visitsKey);
    if (value == null || value.isEmpty) return [];
    final decoded = jsonDecode(value) as List<dynamic>;
    return decoded
        .map((item) => VisitModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveVisits(List<VisitModel> visits) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _visitsKey,
      jsonEncode(visits.map((visit) => visit.toJson()).toList()),
    );
    if (!saved) throw StateError('The browser did not save visit data.');
  }

  Future<PatientModel> loadPatient() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_patientKey);
    if (value == null || value.isEmpty) return const PatientModel();
    return PatientModel.fromJson(jsonDecode(value) as Map<String, dynamic>);
  }

  Future<void> savePatient(PatientModel patient) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _patientKey,
      jsonEncode(patient.toJson()),
    );
    if (!saved) throw StateError('The browser did not save profile data.');
  }
}
