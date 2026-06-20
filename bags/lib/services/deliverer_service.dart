import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../config/constants.dart';

/// Service class for handling deliverer-related operations
/// Manages order assignments, delivery status updates, and retrieval of orders
class DelivererService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get orders that are ready for delivery (status = 'processing' or 'shipped')
  /// These are orders available for pickup by any deliverer
  Future<List<OrderModel>> getOrdersReadyForDelivery() async {
    try {
      final snapshot = await _firestore
          .collection(Collections.orders)
          .where('status', whereIn: ['processing', 'shipped'])
          .get();

      final orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
          .toList();
      orders.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return aTime.compareTo(bTime);
      });
      return orders;
    } catch (e) {
      debugPrint('Failed to fetch orders ready for delivery: $e');
      return [];
    }
  }

  /// Get orders assigned to a specific deliverer
  Future<List<OrderModel>> getAssignedOrders(String delivererId) async {
    try {
      final snapshot = await _firestore
          .collection(Collections.orders)
          .where('delivererId', isEqualTo: delivererId)
          .get();

      final orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
          .where((o) =>
              o.status == 'pending_pickup' || o.status == 'in_transit')
          .toList();
      orders.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return aTime.compareTo(bTime);
      });
      return orders;
    } catch (e) {
      debugPrint('Failed to fetch assigned orders: $e');
      return [];
    }
  }

  /// Get orders pending pickup for a deliverer (assigned but not yet picked up)
  Future<List<OrderModel>> getPendingPickupOrders(String delivererId) async {
    try {
      final snapshot = await _firestore
          .collection(Collections.orders)
          .where('delivererId', isEqualTo: delivererId)
          .where('status', isEqualTo: 'pending_pickup')
          .get();

      final orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
          .toList();
      orders.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return aTime.compareTo(bTime);
      });
      return orders;
    } catch (e) {
      debugPrint('Failed to fetch pending pickup orders: $e');
      return [];
    }
  }

  /// Get orders currently in transit for a deliverer
  Future<List<OrderModel>> getInTransitOrders(String delivererId) async {
    try {
      final snapshot = await _firestore
          .collection(Collections.orders)
          .where('delivererId', isEqualTo: delivererId)
          .where('status', isEqualTo: 'in_transit')
          .get();

      final orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
          .toList();
      orders.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return aTime.compareTo(bTime);
      });
      return orders;
    } catch (e) {
      debugPrint('Failed to fetch in-transit orders: $e');
      return [];
    }
  }

  /// Get completed deliveries for a deliverer
  Future<List<OrderModel>> getCompletedDeliveries(String delivererId,
      {DateTime? fromDate}) async {
    try {
      final snapshot = await _firestore
          .collection(Collections.orders)
          .where('delivererId', isEqualTo: delivererId)
          .where('status', isEqualTo: 'delivered')
          .get();

      var orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
          .toList();

      if (fromDate != null) {
        final fromTimestamp = Timestamp.fromDate(fromDate);
        orders = orders.where((o) {
          final deliveredAt = o.deliveredAt;
          if (deliveredAt == null) return false;
          return deliveredAt.compareTo(fromTimestamp) >= 0;
        }).toList();
      }

      orders.sort((a, b) {
        final aTime = a.deliveredAt?.millisecondsSinceEpoch ??
            a.createdAt?.millisecondsSinceEpoch ??
            0;
        final bTime = b.deliveredAt?.millisecondsSinceEpoch ??
            b.createdAt?.millisecondsSinceEpoch ??
            0;
        return bTime.compareTo(aTime); // descending
      });

      return orders;
    } catch (e) {
      debugPrint('Failed to fetch completed deliveries: $e');
      return [];
    }
  }

  /// Get today's completed deliveries for stats
  Future<List<OrderModel>> getTodayCompletedDeliveries(
      String delivererId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    return getCompletedDeliveries(delivererId, fromDate: startOfDay);
  }

  /// Assign a deliverer to an order (accept delivery)
  Future<void> assignDeliverer(String orderId, String delivererId) async {
    try {
      await _firestore.collection(Collections.orders).doc(orderId).update({
        'delivererId': delivererId,
        'status': 'pending_pickup',
        'assignedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to assign deliverer: $e');
    }
  }

  /// Update delivery status to in_transit (deliverer picked up the order)
  Future<void> markInTransit(String orderId) async {
    try {
      await _firestore.collection(Collections.orders).doc(orderId).update({
        'status': 'in_transit',
        'pickedUpAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to mark order in transit: $e');
    }
  }

  /// Mark order as delivered with optional delivery notes
  Future<void> markDelivered(String orderId, {String? deliveryNotes}) async {
    try {
      final Map<String, dynamic> updateData = {
        'status': 'delivered',
        'deliveredAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (deliveryNotes != null && deliveryNotes.isNotEmpty) {
        updateData['deliveryNotes'] = deliveryNotes;
      }

      await _firestore
          .collection(Collections.orders)
          .doc(orderId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to mark order as delivered: $e');
    }
  }

  /// Update delivery status with custom status
  Future<void> updateDeliveryStatus(String orderId, String status) async {
    try {
      await _firestore.collection(Collections.orders).doc(orderId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update delivery status: $e');
    }
  }

  /// Add delivery notes to an order
  Future<void> addDeliveryNotes(String orderId, String notes) async {
    try {
      await _firestore.collection(Collections.orders).doc(orderId).update({
        'deliveryNotes': notes,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add delivery notes: $e');
    }
  }

  /// Get a single order by ID
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final doc =
          await _firestore.collection(Collections.orders).doc(orderId).get();
      if (!doc.exists) return null;
      return OrderModel.fromMap(doc.data()!, doc.id);
    } catch (e) {
      throw Exception('Failed to fetch order: $e');
    }
  }

  /// Stream orders assigned to a deliverer for real-time updates
  /// Uses a single-field query to avoid composite index requirements
  Stream<List<OrderModel>> assignedOrdersStream(String delivererId) {
    return _firestore
        .collection(Collections.orders)
        .where('delivererId', isEqualTo: delivererId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .where((o) =>
                o.status == 'pending_pickup' || o.status == 'in_transit')
            .toList());
  }

  /// Stream orders ready for delivery (available for pickup)
  Stream<List<OrderModel>> ordersReadyForDeliveryStream() {
    return _firestore
        .collection(Collections.orders)
        .where('status', whereIn: ['processing', 'shipped'])
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}
