import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/profile/models/address_model.dart';

/// Repository for address-related Supabase queries.
class AddressRepository {
  final SupabaseClient _client = Supabase.instance.client;

  static const _table = 'addresses';

  /// Fetch all addresses for the current user.
  Future<List<AddressModel>> getAddresses() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final data = await _client
          .from(_table)
          .select()
          .eq('user_id', userId)
          .order('is_default', ascending: false)
          .order('created_at', ascending: false);

      return (data as List).map((e) => AddressModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('AddressRepository.getAddresses error: $e');
      return [];
    }
  }

  /// Add a new address.
  Future<AddressModel?> addAddress(AddressModel address) async {
    try {
      final data = await _client
          .from(_table)
          .insert(address.toJson())
          .select()
          .single();

      return AddressModel.fromJson(data);
    } catch (e) {
      debugPrint('AddressRepository.addAddress error: $e');
      return null;
    }
  }

  /// Update an address.
  Future<AddressModel?> updateAddress(
      String id, Map<String, dynamic> updates) async {
    try {
      final data = await _client
          .from(_table)
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return AddressModel.fromJson(data);
    } catch (e) {
      debugPrint('AddressRepository.updateAddress error: $e');
      return null;
    }
  }

  /// Delete an address.
  Future<bool> deleteAddress(String id) async {
    try {
      await _client.from(_table).delete().eq('id', id);
      return true;
    } catch (e) {
      debugPrint('AddressRepository.deleteAddress error: $e');
      return false;
    }
  }
}
