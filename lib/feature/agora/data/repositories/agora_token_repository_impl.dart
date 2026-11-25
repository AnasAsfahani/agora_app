import 'package:dio/dio.dart';

import '../../domain/repositories/agora_token_repository.dart';
import '../datasources/agora_token_remote_data_source.dart';

class AgoraTokenRepositoryImpl implements AgoraTokenRepository {
  final AgoraTokenRemoteDataSource _remoteDataSource;

  AgoraTokenRepositoryImpl(this._remoteDataSource);

  @override
  Future<String> generateToken(String channelName) async {
    try {
      return await _remoteDataSource.generateToken(channelName);
    } on DioException catch (e) {
      throw Exception(
        'Failed to generate Agora Token: ${e.message ?? e.type.name}',
      );
    } on FormatException catch (e) {
      throw Exception(
        'Invalid Agora Token response: ${e.message}',
      );
    }
  }
}