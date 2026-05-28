import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../realtime/realtime_service.dart';

class RealtimeProvider extends ChangeNotifier {
  final RealtimeService _realtimeService = RealtimeService();

  RealtimeProvider() {
    _initAuthListener();
    _realtimeService.initializePublicSubscriptions();
  }

  void _initAuthListener() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        final userId = data.session!.user.id;
        _realtimeService.initializeUserSubscriptions(userId);
      } else {
        _realtimeService.clearUserSubscriptions();
      }
    });
  }

  @override
  void dispose() {
    _realtimeService.dispose();
    super.dispose();
  }
}
