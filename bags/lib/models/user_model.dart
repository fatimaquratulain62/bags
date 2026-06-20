import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { customer, admin, deliverer }

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? phone;
  final UserRole role;
  final List<Map<String, dynamic>> addresses;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.phone,
    this.role = UserRole.customer,
    this.addresses = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      photoUrl: map['photoUrl'],
      phone: map['phone'],
      role: parseRole(map['role']),
      addresses: List<Map<String, dynamic>>.from(map['addresses'] ?? []),
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
    );
  }

  static UserRole parseRole(dynamic role) {
    if (role == null) return UserRole.customer;
    if (role is String) {
      switch (role.toLowerCase()) {
        case 'admin':
          return UserRole.admin;
        case 'deliverer':
          return UserRole.deliverer;
        default:
          return UserRole.customer;
      }
    }
    return UserRole.customer;
  }

  String get roleString {
    switch (role) {
      case UserRole.admin:
        return 'admin';
      case UserRole.deliverer:
        return 'deliverer';
      case UserRole.customer:
        return 'customer';
    }
  }

  bool get isAdmin => role == UserRole.admin;
  bool get isDeliverer => role == UserRole.deliverer;
  bool get isCustomer => role == UserRole.customer;

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'phone': phone,
      'role': roleString,
      'addresses': addresses,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
