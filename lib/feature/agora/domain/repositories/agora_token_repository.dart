abstract class AgoraTokenRepository {
  Future<String> generateToken(String channelName);
}