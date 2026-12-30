class VisitModel {
  const VisitModel({
    required this.id,
    required this.patientName,
    required this.doctorName,
    required this.clinicName,
    required this.visitDate,
    required this.reason,
    required this.diagnosis,
    required this.instructions,
    required this.prescription,
    this.followUpDate,
    this.followUpCompleted = false,
  });

  final String id;
  final String patientName;
  final String doctorName;
  final String clinicName;
  final DateTime visitDate;
  final String reason;
  final String diagnosis;
  final String instructions;
  final String prescription;
  final DateTime? followUpDate;
  final bool followUpCompleted;

  VisitModel copyWith({
    String? id,
    String? patientName,
    String? doctorName,
    String? clinicName,
    DateTime? visitDate,
    String? reason,
    String? diagnosis,
    String? instructions,
    String? prescription,
    DateTime? followUpDate,
    bool? followUpCompleted,
    bool clearFollowUpDate = false,
  }) {
    return VisitModel(
      id: id ?? this.id,
      patientName: patientName ?? this.patientName,
      doctorName: doctorName ?? this.doctorName,
      clinicName: clinicName ?? this.clinicName,
      visitDate: visitDate ?? this.visitDate,
      reason: reason ?? this.reason,
      diagnosis: diagnosis ?? this.diagnosis,
      instructions: instructions ?? this.instructions,
      prescription: prescription ?? this.prescription,
      followUpDate: clearFollowUpDate
          ? null
          : followUpDate ?? this.followUpDate,
      followUpCompleted: followUpCompleted ?? this.followUpCompleted,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'patientName': patientName,
    'doctorName': doctorName,
    'clinicName': clinicName,
    'visitDate': visitDate.toIso8601String(),
    'reason': reason,
    'diagnosis': diagnosis,
    'instructions': instructions,
    'prescription': prescription,
    'followUpDate': followUpDate?.toIso8601String(),
    'followUpCompleted': followUpCompleted,
  };

  factory VisitModel.fromJson(Map<String, dynamic> json) => VisitModel(
    id: json['id'] as String,
    patientName: json['patientName'] as String,
    doctorName: json['doctorName'] as String,
    clinicName: json['clinicName'] as String,
    visitDate: DateTime.parse(json['visitDate'] as String),
    reason: json['reason'] as String,
    diagnosis: json['diagnosis'] as String,
    instructions: json['instructions'] as String,
    prescription: json['prescription'] as String,
    followUpDate: json['followUpDate'] == null
        ? null
        : DateTime.parse(json['followUpDate'] as String),
    followUpCompleted: json['followUpCompleted'] as bool? ?? false,
  );
}
