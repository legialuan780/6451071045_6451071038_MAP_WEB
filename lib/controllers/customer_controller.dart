import 'package:flutter/material.dart';
import '../data/services/customer_service.dart';
import '../data/models/customer_model.dart';

class CustomerController extends ChangeNotifier {
  final CustomerService _service = CustomerService();

  List<CustomerModel> _allCustomers = [];
  List<CustomerModel> _filtered = [];

  bool isLoading = false;
  int currentPage = 1;
  int rowsPerPage = 10;

  Map<String, int> orderCountMap = {};

  List<CustomerModel> get paginatedData {
    final start = (currentPage - 1) * rowsPerPage;
    final end = (start + rowsPerPage).clamp(0, _filtered.length);
    if (start >= _filtered.length) return [];
    return _filtered.sublist(start, end);
  }

  int get totalPages {
    if (_filtered.isEmpty) return 1;
    return (_filtered.length / rowsPerPage).ceil();
  }

  Future<void> fetchCustomers() async {
    isLoading = true;
    notifyListeners();

    try {
      final customers = await _service.getCustomers();
      _allCustomers = customers;
      _filtered = List.from(_allCustomers);

      // fetch order counts in parallel
      final counts = await Future.wait(_allCustomers.map((c) => _service.getOrdersCount(c.id)).toList());
      for (var i = 0; i < _allCustomers.length; i++) {
        orderCountMap[_allCustomers[i].id] = counts[i];
      }
    } catch (e) {
      // ignore or log
    }

    isLoading = false;
    notifyListeners();
  }

  void search(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) {
      _filtered = List.from(_allCustomers);
    } else {
      _filtered = _allCustomers.where((c) {
        final name = (c.firstName + c.lastName).toLowerCase();
        return name.contains(query) || c.email.toLowerCase().contains(query) || c.phone.toLowerCase().contains(query);
      }).toList();
    }
    currentPage = 1;
    notifyListeners();
  }

  void changePage(int page) {
    if (page < 1) page = 1;
    if (page > totalPages) page = totalPages;
    currentPage = page;
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> getOrders(String userId) async {
    return await _service.getOrdersOfUser(userId);
  }

  Future<void> delete(String id) async {
    await _service.deleteCustomer(id);
    _allCustomers.removeWhere((c) => c.id == id);
    _filtered.removeWhere((c) => c.id == id);
    orderCountMap.remove(id);
    if (currentPage > totalPages) currentPage = totalPages;
    notifyListeners();
  }
}

