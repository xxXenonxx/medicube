
class Doctor {

  final int id;
  final String name;
  final String city;
  final String phone;

  const Doctor({
    required this.id,
    required this.name,
    required this.city,
    required this.phone

});

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      city: (json['city'] as String?) ??
          (json['address'] is Map
              ? (json['address']['city'] as String? ?? '')
              : ''),
      phone: json['phone'] as String? ?? '',
    );
  }


}
