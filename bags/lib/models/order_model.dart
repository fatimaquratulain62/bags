import 'package:cloud_firestore/cloud_firestore.dart';
import 'address_model.dart';

class OrderModel {
  final String id;
  final String userId;
  final String? userEmail;
  final String? userName;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double shippingCost;
  final double total;
  final AddressModel shippingAddress;
  final String status;
  final String? delivererId;
  final String? delivererName;
  final String? deliveryNotes;
  final Timestamp? assignedAt;
  final Timestamp? deliveredAt;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const OrderModel({
    required this.id,
    required this.userId,
    this.userEmail,
    this.userName,
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    required this.total,
    required this.shippingAddress,
    this.status = 'pending',
    this.delivererId,
    this.delivererName,
    this.deliveryNotes,
    this.assignedAt,
    this.deliveredAt,
    this.createdAt,
    this.updatedAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      userEmail: map['userEmail'],
      userName: map['userName'],
      items: List<Map<String, dynamic>>.from(map['items'] ?? []),
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      shippingCost: (map['shippingCost'] ?? 0).toDouble(),
      total: (map['total'] ?? 0).toDouble(),
      shippingAddress: AddressModel.fromMap(map['shippingAddress'] ?? {}),
      status: map['status'] ?? 'pending',
      delivererId: map['delivererId'],
      delivererName: map['delivererName'],
      deliveryNotes: map['deliveryNotes'],
      assignedAt: map['assignedAt'],
      deliveredAt: map['deliveredAt'],
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'userName': userName,
      'items': items,
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'total': total,
      'shippingAddress': shippingAddress.toMap(),
      'status': status,
      'delivererId': delivererId,
      'delivererName': delivererName,
      'deliveryNotes': deliveryNotes,
      'assignedAt': assignedAt,
      'deliveredAt': deliveredAt,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    String? userEmail,
    String? userName,
    List<Map<String, dynamic>>? items,
    double? subtotal,
    double? shippingCost,
    double? total,
    AddressModel? shippingAddress,
    String? status,
    String? delivererId,
    String? delivererName,
    String? deliveryNotes,
    Timestamp? assignedAt,
    Timestamp? deliveredAt,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      shippingCost: shippingCost ?? this.shippingCost,
      total: total ?? this.total,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      status: status ?? this.status,
      delivererId: delivererId ?? this.delivererId,
      delivererName: delivererName ?? this.delivererName,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      assignedAt: assignedAt ?? this.assignedAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get statusDisplayName {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'processing':
        return 'Processing';
      case 'shipped':
        return 'Shipped';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }
}
