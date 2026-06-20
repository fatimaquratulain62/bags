import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/deliverer_service.dart';

/// Delivery statistics for the dashboard
class DeliveryStats {
  final int pendingPickup;
  final int inTransit;
  final int completedToday;

  const DeliveryStats({
    this.pendingPickup = 0,
    this.inTransit = 0,
    this.completedToday = 0,
  });

  int get totalActive => pendingPickup + inTransit;
}

/// ViewModel for managing deliverer state and operations
/// Follows MVVM pattern with ChangeNotifier for reactive updates
class DelivererViewModel extends ChangeNotifier {
  final DelivererService _delivererService;
  String? _delivererId;
  StreamSubscription? _assignedOrdersSubscription;
  StreamSubscription? _availableOrdersSubscription;

  // State
  List<OrderModel> _assignedOrders = [];
  List<OrderModel> _availableOrders = [];
  List<OrderModel> _completedDeliveries = [];
  DeliveryStats _stats = const DeliveryStats();
  bool _isLoading = false;
  String? _errorMessage;
  OrderModel? _selectedOrder;

  DelivererViewModel(this._delivererService);

  // Getters
  List<OrderModel> get assignedOrders => _assignedOrders;
  List<OrderModel> get availableOrders => _availableOrders;
  List<OrderModel> get completedDeliveries => _completedDeliveries;
  DeliveryStats get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  OrderModel? get selectedOrder => _selectedOrder;

  /// Get pending pickup orders from assigned orders
  List<OrderModel> get pendingPickupOrders =>
      _assignedOrders.where((o) => o.status == 'pending_pickup').toList();

  /// Get in-transit orders from assigned orders
  List<OrderModel> get inTransitOrders =>
      _assignedOrders.where((o) => o.status == 'in_transit').toList();

  /// Initialize the viewmodel with deliverer ID
  void initialize(String? delivererId) {
    if (_delivererId == delivererId) return;
    _delivererId = delivererId;
    _cancelSubscriptions();

    if (delivererId != null) {
      _startListening();
      loadCompletedDeliveries();
    } else {
      _clearState();
    }
  }

  void _clearState() {
    _assignedOrders = [];
    _availableOrders = [];
    _completedDeliveries = [];
    _stats = const DeliveryStats();
    _selectedOrder = null;
    notifyListeners();
  }

  void _startListening() {
    if (_delivererId == null) return;

    _isLoading = true;
    notifyListeners();

    // Listen to assigned orders
    _assignedOrdersSubscription =
        _delivererService.assignedOrdersStream(_delivererId!).listen(
      (orders) {
        _assignedOrders = orders;
        _updateStats();
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Assigned orders stream error: $e');
        // Fallback to non-streaming query
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
        loadAssignedOrders();
      },
    );

    // Listen to available orders
    _availableOrdersSubscription =
        _delivererService.ordersReadyForDeliveryStream().listen(
      (orders) {
        _availableOrders = orders;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Available orders stream error: $e');
        // Fallback to non-streaming query
        loadAvailableOrders();
      },
    );
  }

  void _cancelSubscriptions() {
    _assignedOrdersSubscription?.cancel();
    _availableOrdersSubscription?.cancel();
  }

  void _updateStats() async {
    if (_delivererId == null) return;

    try {
      final completedToday =
          await _delivererService.getTodayCompletedDeliveries(_delivererId!);
      _stats = DeliveryStats(
        pendingPickup: pendingPickupOrders.length,
        inTransit: inTransitOrders.length,
        completedToday: completedToday.length,
      );
      notifyListeners();
    } catch (e) {
      // Stats update failure is non-critical, log but don't show error
      debugPrint('Failed to update stats: $e');
    }
  }

  /// Load assigned orders (non-streaming fallback)
  Future<void> loadAssignedOrders() async {
    if (_delivererId == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _assignedOrders =
          await _delivererService.getAssignedOrders(_delivererId!);
      _updateStats();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load available orders for pickup
  Future<void> loadAvailableOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _availableOrders = await _delivererService.getOrdersReadyForDelivery();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load completed deliveries
  Future<void> loadCompletedDeliveries() async {
    if (_delivererId == null) return;

    try {
      _completedDeliveries =
          await _delivererService.getCompletedDeliveries(_delivererId!);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Accept a delivery assignment
  Future<bool> acceptDelivery(String orderId) async {
    if (_delivererId == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _delivererService.assignDeliverer(orderId, _delivererId!);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Mark order as in transit (picked up)
  Future<bool> markInTransit(String orderId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _delivererService.markInTransit(orderId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Mark order as delivered
  Future<bool> markDelivered(String orderId, {String? deliveryNotes}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _delivererService.markDelivered(orderId,
          deliveryNotes: deliveryNotes);
      await loadCompletedDeliveries(); // Refresh completed list
      _updateStats();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update delivery status
  Future<bool> updateDeliveryStatus(String orderId, String status) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _delivererService.updateDeliveryStatus(orderId, status);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load a specific order for detail view
  Future<void> loadOrderDetails(String orderId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedOrder = await _delivererService.getOrderById(orderId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear selected order
  void clearSelectedOrder() {
    _selectedOrder = null;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Refresh all data
  Future<void> refresh() async {
    await Future.wait([
      loadAssignedOrders(),
      loadAvailableOrders(),
      loadCompletedDeliveries(),
    ]);
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}
