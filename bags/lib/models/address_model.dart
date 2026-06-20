class AddressModel {
  final String name;
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;
  final String phone;

  const AddressModel({
    required this.name,
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    this.country = 'US',
    required this.phone,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      name: map['name'] ?? '',
      street: map['street'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      zipCode: map['zipCode'] ?? '',
      country: map['country'] ?? 'US',
      phone: map['phone'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'street': street,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
      'phone': phone,
    };
  }
}
