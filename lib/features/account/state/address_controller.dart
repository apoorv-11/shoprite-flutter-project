import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/network/network_status.dart';
import '../../auth/state/auth_controller.dart';
import '../data/address_repository.dart';
import '../domain/address.dart';

class AddressState {
  const AddressState({
    required this.addresses,
    required this.selectedId,
    required this.isLoading,
    required this.errorMessage,
  });

  final List<Address> addresses;
  final String? selectedId;
  final bool isLoading;
  final String? errorMessage;

  Address? get selectedAddress {
    if (selectedId == null) return null;
    for (final address in addresses) {
      if (address.id == selectedId) {
        return address;
      }
    }
    return null;
  }

  AddressState copyWith({
    List<Address>? addresses,
    String? selectedId,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AddressState(
      addresses: addresses ?? this.addresses,
      selectedId: selectedId ?? this.selectedId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository(firestore.FirebaseFirestore.instance);
});

final addressControllerProvider = StateNotifierProvider<AddressController, AddressState>((ref) {
  return AddressController(
    repository: ref.read(addressRepositoryProvider),
    firebaseReady: ref.read(firebaseReadyProvider),
    networkStatus: ref.read(networkStatusProvider).value ?? NetworkStatus.online,
    authState: ref.read(authControllerProvider),
  );
});

class AddressController extends StateNotifier<AddressState> {
  AddressController({
    required this.repository,
    required this.firebaseReady,
    required this.networkStatus,
    required this.authState,
  }) : super(const AddressState(addresses: [], selectedId: null, isLoading: false, errorMessage: null));

  final AddressRepository repository;
  final bool firebaseReady;
  final NetworkStatus networkStatus;
  final AuthState authState;

  Future<void> loadAddresses({String? userId}) async {
    final finalUserId = userId ?? authState.user?.id ?? 'local';
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.initialize(finalUserId);
      // Always fetch from Firestore (source of truth) with local fallback
      final addresses = await repository.fetchAddresses(userId: finalUserId);
      final selectedStillValid = addresses.any((address) => address.id == state.selectedId);
      final nextSelectedId = selectedStillValid
          ? state.selectedId
          : (addresses.isNotEmpty ? addresses.first.id : null);
      state = state.copyWith(
        addresses: addresses,
        selectedId: nextSelectedId,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, errorMessage: 'Unable to load addresses.');
    }
  }

  void select(String id) {
    state = state.copyWith(selectedId: id, errorMessage: null);
  }

  Future<void> add(Address address) async {
    final userId = authState.user?.id ?? 'local';
    // Set loading state
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      // Always persist to Firestore (source of truth)
      await repository.addAddress(userId: userId, address: address);
      state = state.copyWith(
        addresses: [address, ...state.addresses],
        selectedId: address.id,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to save address: $e');
      rethrow;
    }
  }

  Future<void> delete(String addressId) async {
    final userId = authState.user?.id ?? 'local';
    try {
      await repository.deleteAddress(userId: userId, addressId: addressId);
      final updatedAddresses = state.addresses.where((a) => a.id != addressId).toList();
      final newSelectedId = state.selectedId == addressId
          ? (updatedAddresses.isNotEmpty ? updatedAddresses.first.id : null)
          : state.selectedId;
      state = state.copyWith(addresses: updatedAddresses, selectedId: newSelectedId);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to delete address: $e');
      rethrow;
    }
  }
}
