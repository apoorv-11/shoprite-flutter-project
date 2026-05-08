import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

import '../domain/address.dart';
import 'local_address_storage.dart';

/// Repository for managing user addresses with Firestore persistence
/// Firestore is always the source of truth; local cache is fallback only
class AddressRepository {
  AddressRepository(this._firestore);

  final firestore.FirebaseFirestore _firestore;
  final List<Address> _localAddresses = [];
  String? _currentUserId;

  /// Initialize repository for a user
  Future<void> initialize(String userId) async {
    if (_currentUserId == userId) return;
    _currentUserId = userId;
    
    print('[AddressRepository] Initializing for user: $userId');

    // Try Firestore first for fresh data
    try {
      final addresses = await fetchAddressesFromFirestore(userId);
      _localAddresses
        ..clear()
        ..addAll(addresses);
      // Sync to local cache
      await LocalAddressStorage.saveAddresses(userId, addresses);
      print('[AddressRepository] Initialized with ${addresses.length} addresses from Firestore');
    } catch (e) {
      // Fall back to local cache if Firestore fails
      print('[AddressRepository] Failed to fetch from Firestore: $e, using local cache');
      final stored = await LocalAddressStorage.loadAddresses(userId);
      _localAddresses
        ..clear()
        ..addAll(stored);
    }
  }

  /// Fetch addresses from Firestore (source of truth)
  Future<List<Address>> fetchAddressesFromFirestore(String userId) async {
    print('[AddressRepository] Fetching addresses from Firestore for user: $userId');
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .orderBy('createdAt', descending: true)
        .get();

    print('[AddressRepository] Fetched ${snapshot.docs.length} addresses from Firestore');
    return snapshot.docs
        .map((doc) => Address.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  /// Fetch addresses with automatic retry and fallback strategy
  Future<List<Address>> fetchAddresses({
    required String userId,
    bool forceRemote = false,
  }) async {
    if (_currentUserId != userId) {
      await initialize(userId);
    }

    // Always try Firestore first (source of truth)
    try {
      final addresses = await fetchAddressesFromFirestore(userId);
      _localAddresses
        ..clear()
        ..addAll(addresses);
      // Keep local cache in sync
      await LocalAddressStorage.saveAddresses(userId, addresses);
      return addresses;
    } catch (e) {
      // Only fall back to local cache if Firestore fails
      return List.unmodifiable(_localAddresses);
    }
  }

  /// Add address to Firestore (persists immediately)
  Future<void> addAddress({
    required String userId,
    required Address address,
  }) async {
    if (_currentUserId != userId) {
      await initialize(userId);
    }

    // Validate userId
    if (userId == 'local') {
      throw Exception('User not authenticated. Cannot save address without login.');
    }

    // Always write to Firestore first (source of truth)
    try {
      print('[AddressRepository] Saving address to Firestore: userId=$userId, addressId=${address.id}');
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .doc(address.id)
          .set({
            ...address.toJson(),
            'createdAt': firestore.FieldValue.serverTimestamp(),
          });
      print('[AddressRepository] Address saved successfully to Firestore');
    } catch (e) {
      print('[AddressRepository] Error saving to Firestore: $e');
      throw Exception('Failed to save address: $e');
    }

    // Update local cache
    _localAddresses.insert(0, address);
    await LocalAddressStorage.addAddress(userId, address);
  }

  /// Delete address from Firestore and local cache
  Future<void> deleteAddress({
    required String userId,
    required String addressId,
  }) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete address from Firestore: $e');
    }

    _localAddresses.removeWhere((a) => a.id == addressId);
    await LocalAddressStorage.deleteAddress(userId, addressId);
  }

  /// Watch addresses in real-time from Firestore
  Stream<List<Address>> watchAddresses(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Address.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }
}

