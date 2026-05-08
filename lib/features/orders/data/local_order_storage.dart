import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/order.dart' as order_model;

class LocalOrderStorage {
  static const String _ordersKey = 'shoprite_orders';

  static Future<List<order_model.Order>> loadOrders(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_ordersKey}_$userId';
      final ordersJson = prefs.getString(key);
      if (ordersJson == null) {
        print('[LocalOrderStorage] No stored orders for user: $userId');
        return [];
      }
      final List<dynamic> decodedList = jsonDecode(ordersJson) as List<dynamic>;
      final orders = decodedList
          .map((item) => order_model.Order.fromJson(item as Map<String, dynamic>))
          .toList();
      print('[LocalOrderStorage] Loaded ${orders.length} orders for user: $userId');
      return orders;
    } catch (e) {
      print('[LocalOrderStorage] Error loading orders: $e');
      return [];
    }
  }

  static Future<void> saveOrders(String userId, List<order_model.Order> orders) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_ordersKey}_$userId';
      final ordersJson = jsonEncode(orders.map((order) => order.toJson()).toList());
      await prefs.setString(key, ordersJson);
      print('[LocalOrderStorage] Saved ${orders.length} orders for user: $userId');
    } catch (e) {
      print('[LocalOrderStorage] Error saving orders: $e');
    }
  }

  static Future<void> addOrder(String userId, order_model.Order order) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_ordersKey}_$userId';
      final ordersJson = prefs.getString(key);
      final List<dynamic> decodedList = ordersJson != null ? jsonDecode(ordersJson) as List<dynamic> : [];

      // Add new order at the beginning
      decodedList.insert(0, order.toJson());

      final updatedJson = jsonEncode(decodedList);
      await prefs.setString(key, updatedJson);
      print('[LocalOrderStorage] Added order: ${order.id}');
    } catch (e) {
      print('[LocalOrderStorage] Error adding order: $e');
    }
  }

  static Future<void> updateOrder(String userId, order_model.Order order) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_ordersKey}_$userId';
      final ordersJson = prefs.getString(key);
      if (ordersJson == null) return;

      final List<dynamic> decodedList = jsonDecode(ordersJson) as List<dynamic>;
      final index = decodedList.indexWhere((item) => (item as Map<String, dynamic>)['id'] == order.id);

      if (index != -1) {
        decodedList[index] = order.toJson();
        final updatedJson = jsonEncode(decodedList);
        await prefs.setString(key, updatedJson);
        print('[LocalOrderStorage] Updated order: ${order.id}');
      }
    } catch (e) {
      print('[LocalOrderStorage] Error updating order: $e');
    }
  }
}

