import 'package:doctor_visit_summary/app.dart';
import 'package:doctor_visit_summary/models/patient_model.dart';
import 'package:doctor_visit_summary/models/visit_model.dart';
import 'package:doctor_visit_summary/services/storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('loads the dashboard and supports app navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const DoctorVisitSummaryApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('No visit summaries yet'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Your medical history'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Patient profile'), findsOneWidget);
  });

  testWidgets('visit form validates required information', (tester) async {
    await tester.pumpWidget(const DoctorVisitSummaryApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save visit'));
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();

    expect(find.text('Please select a date.'), findsOneWidget);
    expect(find.text('This field is required.'), findsNWidgets(7));
  });

  test('persists visits and patient profile through local storage', () async {
    final storage = StorageService();
    final visit = VisitModel(
      id: 'visit-1',
      patientName: 'Taylor Patient',
      doctorName: 'Dr. Example',
      clinicName: 'Community Clinic',
      visitDate: DateTime(2026, 5, 10),
      reason: 'Annual check-up',
      diagnosis: 'Healthy',
      instructions: 'Continue routine care',
      prescription: 'None',
      followUpDate: DateTime(2026, 11, 10),
    );
    const patient = PatientModel(
      name: 'Taylor Patient',
      email: 'taylor@example.com',
      phone: '5550100',
    );

    await storage.saveVisits([visit]);
    await storage.savePatient(patient);

    expect((await storage.loadVisits()).single.toJson(), visit.toJson());
    expect((await storage.loadPatient()).toJson(), patient.toJson());
  });

  testWidgets('uses the light Material 3 healthcare-blue theme', (
    tester,
  ) async {
    await tester.pumpWidget(const DoctorVisitSummaryApp());
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.useMaterial3, isTrue);
    expect(materialApp.theme?.colorScheme.primary, const Color(0xFF1565C0));
    expect(materialApp.theme?.brightness, Brightness.light);
  });
}
