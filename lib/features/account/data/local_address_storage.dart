import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/address.dart';

class LocalAddressStorage {
  static const String _addressesKey = 'shoprite_addresses';

  static Future<List<Address>> loadAddresses(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_addressesKey}_$userId';
      final storedJson = prefs.getString(key);
      if (storedJson == null) {
        return [];
      }
      final List<dynamic> decodedList = jsonDecode(storedJson) as List<dynamic>;
      return decodedList
          .map((item) => Address.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveAddresses(String userId, List<Address> addresses) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_addressesKey}_$userId';
      final payload = jsonEncode(addresses.map((address) => address.toJson()).toList());
      await prefs.setString(key, payload);
    } catch (e) {
      // Swallow local storage failures to avoid blocking UI.
    }
  }

  static Future<void> addAddress(String userId, Address address) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_addressesKey}_$userId';
      final storedJson = prefs.getString(key);
      final List<dynamic> decodedList = storedJson != null ? jsonDecode(storedJson) as List<dynamic> : [];
      decodedList.insert(0, address.toJson());
      await prefs.setString(key, jsonEncode(decodedList));
    } catch (e) {
      // Swallow local storage failures to avoid blocking UI.
    }
  }

  static Future<void> deleteAddress(String userId, String addressId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_addressesKey}_$userId';
      final storedJson = prefs.getString(key);
      if (storedJson == null) return;
      final List<dynamic> decodedList = jsonDecode(storedJson) as List<dynamic>;
      decodedList.removeWhere((item) => (item as Map<String, dynamic>)['id'] == addressId);
      await prefs.setString(key, jsonEncode(decodedList));
    } catch (e) {
      // Swallow local storage failures to avoid blocking UI.
    }
  }
}

