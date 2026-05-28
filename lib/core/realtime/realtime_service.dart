import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/realtime_event.dart';
import 'realtime_channel_manager.dart';

class RealtimeService {
  static final RealtimeService _instance = RealtimeService._internal();
  factory RealtimeService() => _instance;
  RealtimeService._internal();

  final RealtimeChannelManager _channelManager = RealtimeChannelManager();
  final StreamController<RealtimeEvent> _eventController = StreamController<RealtimeEvent>.broadcast();

  Stream<RealtimeEvent> get eventStream => _eventController.stream;

  Future<void> initializeUserSubscriptions(String userId) async {
    await clearUserSubscriptions();

    final channel = _channelManager.createChannel('user_data_$userId');
    
    _listenToTable(channel, 'profiles', 'id', userId);
    _listenToTable(channel, 'cart_items', 'user_id', userId);
    _listenToTable(channel, 'wishlist_items', 'user_id', userId);
    _listenToTable(channel, 'orders', 'user_id', userId);

    channel.subscribe((status, [error]) {
      debugPrint('Realtime User Channel Status: $status');
    });
  }

  Future<void> initializePublicSubscriptions() async {
    final channel = _channelManager.createChannel('public_data');
    
    _listenToTable(channel, 'products', null, null);
    
    channel.subscribe((status, [error]) {
      debugPrint('Realtime Public Channel Status: $status');
    });
  }

  void _listenToTable(RealtimeChannel channel, String table, String? filterColumn, dynamic filterValue) {
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: table,
      filter: filterColumn != null ? PostgresChangeFilter(
        type: PostgresChangeFilterType.eq, 
        column: filterColumn, 
        value: filterValue
      ) : null,
      callback: (payload) {
        RealtimeEventType type;
        switch (payload.eventType) {
          case PostgresChangeEvent.insert:
            type = RealtimeEventType.insert;
            break;
          case PostgresChangeEvent.update:
            type = RealtimeEventType.update;
            break;
          case PostgresChangeEvent.delete:
            type = RealtimeEventType.delete;
            break;
          default:
            return;
        }

        _eventController.add(RealtimeEvent(
          type: type,
          table: table,
          oldRecord: payload.oldRecord,
          newRecord: payload.newRecord,
        ));
      },
    );
  }

  Future<void> clearUserSubscriptions() async {
    final toRemove = <String>[];
    for (final channelName in _channelManager.channelNames) {
      if (channelName.startsWith('user_data_')) {
        toRemove.add(channelName);
      }
    }
    for (final channelName in toRemove) {
      await _channelManager.removeChannel(channelName);
    }
  }

  Future<void> dispose() async {
    await _channelManager.removeAllChannels();
    await _eventController.close();
  }
}
