import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../core/utils/shared_pref_keys.dart';

class VoiceCallLocalDataSource {
  final SharedPreferences prefs;

  VoiceCallLocalDataSource(this.prefs);

  Future<void> setRemoteUid(int remoteUid) async {
    await prefs.setInt(
      SharedPrefKeys.remoteUid,
      remoteUid,
    );
  }

  int getRemoteUid() {
    return prefs.getInt(SharedPrefKeys.remoteUid) ?? 0;
  }

  Future<void> clearRemoteUid() async {
    await prefs.remove(SharedPrefKeys.remoteUid);
  }
}