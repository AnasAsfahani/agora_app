
import 'package:dio/dio.dart';
import '../../domain/repositories/agora_uid_repository.dart';
import '../datasources/agora_uid_remote_data_source.dart';

class AgoraUidRepositoryImpl implements AgoraUidRepository {
  final AgoraUidRemoteDataSource _remoteDataSource;

  AgoraUidRepositoryImpl(this._remoteDataSource);

  @override
  Future<int> getOrCreateAgoraUid() async {
    try {
      return await _remoteDataSource.getOrCreateAgoraUid();
    } on DioException catch (e) {
      throw Exception(
        'Failed to get Agora UID: ${e.message ?? e.message}',
      );
    } on FormatException catch (e) {
      throw Exception(
        'Invalid Agora UID response: ${e.message}',
      );
    }
  }
}
