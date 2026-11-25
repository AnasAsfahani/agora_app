import 'package:firebase_core/firebase_core.dart';

import '../../../../core/errors/error_model.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/repo/call_repository.dart';
import '../datasource/remote/call_remote_data_source.dart';
import '../model/call_model.dart';
import '../model/create_call_request_model.dart';

class CallRepositoryImpl implements CallRepository {
  final CallRemoteDataSource _remoteDataSource;

  CallRepositoryImpl(this._remoteDataSource);

  @override
  Future<ApiResult<String>> createCall(
      CreateCallRequestModel request,
      ) async {
    try {
      final callId = await _remoteDataSource.createCall(request);

      return ApiResult<String>.success(callId);
    } catch (error) {
      return ApiResult<String>.failure(_handleError(error));
    }
  }

  @override
  Stream<List<CallModel>> listenToIncomingCalls() {
    return _remoteDataSource.listenToIncomingCalls();
  }

  @override
  Stream<CallModel?> listenToCall(String callId) {
    return _remoteDataSource.listenToCall(callId);
  }

  @override
  Future<ApiResult<void>> acceptCall(String callId) async {
    try {
      await _remoteDataSource.acceptCall(callId);

      return const ApiResult<void>.success(null);
    } catch (error) {
      return ApiResult<void>.failure(_handleError(error));
    }
  }

  @override
  Future<ApiResult<void>> rejectCall(String callId) async {
    try {
      await _remoteDataSource.rejectCall(callId);

      return const ApiResult<void>.success(null);
    } catch (error) {
      return ApiResult<void>.failure(_handleError(error));
    }
  }

  @override
  Future<ApiResult<void>> endCall(String callId) async {
    try {
      await _remoteDataSource.endCall(callId);

      return const ApiResult<void>.success(null);
    } catch (error) {
      return ApiResult<void>.failure(_handleError(error));
    }
  }

  ErrorModel _handleError(dynamic error) {
    if (error is FirebaseException) {
      return ErrorModel(
        statusCode: _firebaseErrorStatusCode(error.code),
        message: error.message ?? error.code,
      );
    }

    return ApiErrorHandler.handle(error);
  }

  int _firebaseErrorStatusCode(String code) {
    switch (code) {
      case 'permission-denied':
        return 403;
      case 'unauthenticated':
        return 401;
      case 'not-found':
        return 404;
      case 'already-exists':
        return 409;
      case 'deadline-exceeded':
        return 408;
      case 'unavailable':
        return 503;
      case 'failed-precondition':
        return 400;
      default:
        return 1000;
    }
  }
}