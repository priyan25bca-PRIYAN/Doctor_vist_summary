class PatientModel {
  const PatientModel({this.name = '', this.email = '', this.phone = ''});

  final String name;
  final String email;
  final String phone;

  Map<String, Object?> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
  };

  factory PatientModel.fromJson(Map<String, dynamic> json) => PatientModel(
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
  );
}
