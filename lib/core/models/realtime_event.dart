enum RealtimeEventType { insert, update, delete }

class RealtimeEvent {
  final RealtimeEventType type;
  final String table;
  final Map<String, dynamic> oldRecord;
  final Map<String, dynamic> newRecord;

  RealtimeEvent({
    required this.type,
    required this.table,
    required this.oldRecord,
    required this.newRecord,
  });
}
