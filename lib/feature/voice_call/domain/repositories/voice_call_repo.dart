import 'package:agora_app/core/network/api_result.dart';

abstract class VoiceCallRepo {
  Future<ApiResult<void>> startVoiceCalling({
    required String channelName,
  });

  Future<ApiResult<void>> endVoiceCalling();
}