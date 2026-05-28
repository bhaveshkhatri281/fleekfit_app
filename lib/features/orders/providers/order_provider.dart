import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/repositories/order_repository.dart';
import '../../../core/realtime/realtime_service.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _repo = OrderRepository();

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  StreamSubscription? _realtimeSub;

  OrderProvider() {
    _initAuthListener();
    _initRealtimeListener();
  }

  void _initRealtimeListener() {
    _realtimeSub = RealtimeService().eventStream.listen((event) {
      if (event.table == 'orders') {
        fetchOrders();
      }
    });
  }

  void _initAuthListener() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        fetchOrders();
      } else {
        _orders = [];
        notifyListeners();
      }
    });
  }

  Future<void> fetchOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _orders = await _repo.getOrders();
    
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _realtimeSub?.cancel();
    super.dispose();
  }
}
