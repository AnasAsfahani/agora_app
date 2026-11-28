import 'package:agora_app/feature/auth/data/datasources/remote/auth_remote_data_source.dart';
import 'package:agora_app/feature/auth/data/repositories/auth_repository_impl.dart';
import 'package:agora_app/feature/auth/domain/repositories/auth_repo.dart';
import 'package:agora_app/feature/voice_call/data/datasources/local/voice_call_local_data_source.dart';
import 'package:agora_app/feature/voice_call/data/datasources/remote/voice_call_service.dart';
import 'package:agora_app/feature/voice_call/data/repositories/voice_call_repo_impl.dart';
import 'package:agora_app/feature/voice_call/domain/repositories/voice_call_repo.dart';
import 'package:agora_app/feature/voice_call/presentation/cubit/voice_call_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get_it/get_it.dart';
import '../../feature/agora/data/datasources/agora_token_remote_data_source.dart';
import '../../feature/agora/data/datasources/agora_uid_remote_data_source.dart';
import '../../feature/agora/data/repositories/agora_token_repository_impl.dart';
import '../../feature/agora/data/repositories/agora_uid_repository_impl.dart';
import '../../feature/agora/domain/repositories/agora_token_repository.dart';
import '../../feature/agora/domain/repositories/agora_uid_repository.dart';
import '../../feature/auth/data/datasources/remote/user_remote_data_source.dart';
import '../../feature/auth/data/repositories/user_repo_impl.dart';
import '../../feature/auth/domain/repositories/user_repo.dart';
import '../../feature/auth/presentation/cubit/auth_cubit.dart';
import '../../feature/auth/presentation/cubit/contacts/contacts_cubit.dart';
import '../../feature/auth/presentation/cubit/user/user_cubit.dart';
import '../../feature/call/data/datasource/remote/call_remote_data_source.dart';
import '../../feature/call/data/repo/call_repository_impl.dart';
import '../../feature/call/domain/repo/call_repository.dart';
import '../../feature/call/presentation/cubit/call_cubit.dart';
import '../../feature/notification/data/data_source/notification_api_service.dart';
import '../../feature/notification/data/repos/notification_repository.dart';
import '../../feature/notification/data/repos/notification_repository_implementatio.dart';
import '../network/dio_factory.dart';

final getIt = GetIt.instance;

Future<void> setup() async {
  // ======================= CORE =======================

  final Dio dio = DioFactory.getDio();

  getIt.registerLazySingleton<Dio>(() => dio);

  final sharedPreferences = await SharedPreferences.getInstance();

  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // ======================= VOICE CALL =======================

  // Local Data Source
  getIt.registerLazySingleton<VoiceCallLocalDataSource>(
    () => VoiceCallLocalDataSource(getIt<SharedPreferences>()),
  );

  // Service
  getIt.registerLazySingleton<VoiceCallService>(
    () => VoiceCallService(getIt<VoiceCallLocalDataSource>() , getIt.get<AgoraUidRepository>() , getIt.get<AgoraTokenRepository>()),
  );

  // Repository
  getIt.registerLazySingleton<VoiceCallRepo>(
    () => VoiceCallRepoImpl(getIt<VoiceCallService>()),
  );

  // Cubit
  getIt.registerFactory<VoiceCallCubit>(
    () => VoiceCallCubit(getIt<VoiceCallRepo>()),
  );

  // ======================= AUTH =======================
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(getIt<FirebaseAuth>()),
  );

  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepositoryImpl(
      getIt<AuthRemoteDataSource>(),
      getIt<UserRepository>(),
    ),
  );

  getIt.registerFactory<AuthCubit>(() => AuthCubit(getIt<AuthRepo>()));

  // ==================== USER ====================

  getIt.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSource(getIt<FirebaseFirestore>()),
  );

  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(getIt<UserRemoteDataSource>()),
  );

  getIt.registerFactory<UserCubit>(
    () => UserCubit(getIt<AuthRepo>(), getIt<UserRepository>()),
  );


  // ==================== CONTACTS ====================


  getIt.registerFactory<ContactsCubit>(
        () => ContactsCubit(
      getIt<AuthRepo>(),
      getIt<UserRepository>(),
    ),
  );



  // ======================= AGORA =======================

// Remote Data Source
  getIt.registerLazySingleton<AgoraUidRemoteDataSource>(
        () => AgoraUidRemoteDataSource(
      getIt<Dio>(),
      getIt<FirebaseAuth>(),
    ),
  );

// Repository
  getIt.registerLazySingleton<AgoraUidRepository>(
        () => AgoraUidRepositoryImpl(
      getIt<AgoraUidRemoteDataSource>(),
    ),
  );

  // Token Remote Data Source
  getIt.registerLazySingleton<AgoraTokenRemoteDataSource>(
        () => AgoraTokenRemoteDataSource(
      getIt<Dio>(),
      getIt<FirebaseAuth>(),
    ),
  );

  // Token Repository
  getIt.registerLazySingleton<AgoraTokenRepository>(
        () => AgoraTokenRepositoryImpl(
      getIt<AgoraTokenRemoteDataSource>(),
    ),
  );

  // ======================= CALL =======================

  getIt.registerLazySingleton<CallRemoteDataSource>(
        () => CallRemoteDataSource(
      getIt<FirebaseFirestore>(),
      getIt<FirebaseAuth>(),
    ),
  );

  getIt.registerLazySingleton<CallRepository>(
        () => CallRepositoryImpl(
      getIt<CallRemoteDataSource>(),
    ),
  );

  // Cubit
  getIt.registerFactory<CallCubit>(
        () => CallCubit(
      getIt<CallRepository>(),
    ),
  );
  // ======================= NOTIFICATIONS =======================

  getIt.registerLazySingleton<NotificationsApiService>(
        () => NotificationsApiService(dio),
  );
  getIt.registerLazySingleton<NotificationRepository>(
        () => NotificationRepositoryImplementatio(
      notificationsApiService: getIt.get<NotificationsApiService>(),
    ),
  );
}




