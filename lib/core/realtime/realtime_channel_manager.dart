import 'package:supabase_flutter/supabase_flutter.dart';

class RealtimeChannelManager {
  final SupabaseClient _client = Supabase.instance.client;
  final Map<String, RealtimeChannel> _channels = {};

  List<String> get channelNames => _channels.keys.toList();

  RealtimeChannel? getChannel(String name) => _channels[name];

  RealtimeChannel createChannel(String name) {
    if (_channels.containsKey(name)) {
      return _channels[name]!;
    }
    final channel = _client.channel(name);
    _channels[name] = channel;
    return channel;
  }

  Future<void> removeChannel(String name) async {
    final channel = _channels[name];
    if (channel != null) {
      await _client.removeChannel(channel);
      _channels.remove(name);
    }
  }

  Future<void> removeAllChannels() async {
    for (final channel in _channels.values) {
      await _client.removeChannel(channel);
    }
    _channels.clear();
  }
}
