
import 'package:agora_app/core/app_keys.dart';
import 'package:agora_app/feature/agora/domain/repositories/agora_uid_repository.dart';
import 'package:agora_app/feature/agora/domain/repositories/agora_token_repository.dart';
import 'package:agora_app/feature/voice_call/data/datasources/local/voice_call_local_data_source.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceCallService {
  final VoiceCallLocalDataSource _voiceCallLocalDataSource;
  final AgoraUidRepository _agoraUidRepository;
  final AgoraTokenRepository _agoraTokenRepository;

  VoiceCallService(
      this._voiceCallLocalDataSource,
      this._agoraUidRepository,
      this._agoraTokenRepository,
      );

  RtcEngine? _engine;
  int? _localAgoraUid;

  bool _isInitialized = false;
  bool _isJoining = false;
  bool _isJoined = false;

  RtcEngine get _activeEngine {
    final engine = _engine;

    if (engine == null || !_isInitialized) {
      throw StateError('Agora engine is not initialized.');
    }

    return engine;
  }

  // ---------------------------------------------------------------------------
  // Permissions
  // ---------------------------------------------------------------------------

  Future<void> requestPermissions() async {
    final status = await Permission.microphone.request();

    if (!status.isGranted) {
      throw Exception(
        'Microphone permission is required to make a call.',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Agora Initialization
  // ---------------------------------------------------------------------------

  Future<void> initializeAgoraVoiceSDK() async {
    if (_isInitialized) return;

    // Get the persistent Agora UID of the authenticated user.
    _localAgoraUid =
    await _agoraUidRepository.getOrCreateAgoraUid();

    debugPrint('My Agora UID: $_localAgoraUid');

    final engine = createAgoraRtcEngine();
    _engine = engine;

    try {
      await engine.initialize(
        RtcEngineContext(
          appId: AppKeys.appId,
          channelProfile:
          ChannelProfileType.channelProfileCommunication,
        ),
      );

      _isInitialized = true;

      await engine.enableAudio();

      // Use speakerphone as the default audio output.
      await engine.setDefaultAudioRouteToSpeakerphone(true);

      await engine.adjustPlaybackSignalVolume(100);

      setupEventHandlers();

      await engine.enableAudioVolumeIndication(
        interval: 500,
        smooth: 3,
        reportVad: true,
      );
    } catch (_) {
      await cleanupAgoraEngine();
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Channel
  // ---------------------------------------------------------------------------

  Future<void> joinChannel({
    required String channelName,
  }) async {
    if (_isJoined || _isJoining) {
      throw StateError('Already joining or connected to a channel.');
    }

    final uid = _localAgoraUid;

    if (uid == null) {
      throw StateError('Agora UID is not available.');
    }

    _isJoining = true;

    try {
      final token = await _agoraTokenRepository.generateToken(
        channelName,
      );

      await _activeEngine.joinChannel(
        token: token,
        channelId: channelName,
        options: const ChannelMediaOptions(
          autoSubscribeAudio: true,
          publishMicrophoneTrack: true,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
        uid: uid,
      );

      _isJoined = true;
    } catch (_) {
      _isJoining = false;
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Event Handlers
  // ---------------------------------------------------------------------------

  void setupEventHandlers() {
    _activeEngine.registerEventHandler(
      RtcEngineEventHandler(
        onAudioVolumeIndication: (
            RtcConnection connection,
            List<AudioVolumeInfo> speakers,
            int speakerNumber,
            int totalVolume,
            ) {
          for (final speaker in speakers) {
            debugPrint(
              'AUDIO VOLUME: uid=${speaker.uid}, '
                  'volume=${speaker.volume}',
            );
          }
        },

        onRemoteAudioStateChanged: (
            RtcConnection connection,
            int remoteUid,
            RemoteAudioState state,
            RemoteAudioStateReason reason,
            int elapsed,
            ) {
          debugPrint(
            'REMOTE AUDIO: uid=$remoteUid, '
                'state=$state, reason=$reason',
          );
        },

        onLocalAudioStateChanged: (
            RtcConnection connection,
            LocalAudioStreamState state,
            LocalAudioStreamReason reason,
            ) {
          debugPrint(
            'LOCAL AUDIO: state=$state, reason=$reason',
          );
        },

        onJoinChannelSuccess: (
            RtcConnection connection,
            int elapsed,
            ) {
          _isJoining = false;
          _isJoined = true;

          debugPrint(
            'Local user ${connection.localUid} joined successfully.',
          );
        },

        onUserJoined: (
            RtcConnection connection,
            int remoteUid,
            int elapsed,
            ) async {
          debugPrint('Remote user $remoteUid joined.');

          await _voiceCallLocalDataSource.setRemoteUid(
            remoteUid,
          );
        },

        onUserOffline: (
            RtcConnection connection,
            int remoteUid,
            UserOfflineReasonType reason,
            ) async {
          debugPrint('Remote user $remoteUid left.');

          await _voiceCallLocalDataSource.clearRemoteUid();
        },

        onLeaveChannel: (
            RtcConnection connection,
            RtcStats stats,
            ) {
          _isJoining = false;
          _isJoined = false;

          debugPrint('Local user left the channel.');
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Start Calling
  // ---------------------------------------------------------------------------

  Future<void> startVoiceCalling(String channelName) async {
    if (_isInitialized || _isJoining || _isJoined) {
      throw StateError('A voice call is already active.');
    }

    try {
      await requestPermissions();

      await initializeAgoraVoiceSDK();

      await joinChannel(
        channelName: channelName,
      );
    } catch (_) {
      await cleanupAgoraEngine();
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Cleanup
  // ---------------------------------------------------------------------------

  Future<void> cleanupAgoraEngine() async {
    final engine = _engine;

    if (engine == null) {
      await _voiceCallLocalDataSource.clearRemoteUid();
      return;
    }

    try {
      if (_isJoined || _isJoining) {
        await engine.leaveChannel();
      }
    } finally {
      try {
        if (_isInitialized) {
          await engine.release();
        }
      } finally {
        _engine = null;
        _localAgoraUid = null;

        _isInitialized = false;
        _isJoining = false;
        _isJoined = false;

        await _voiceCallLocalDataSource.clearRemoteUid();
      }
    }
  }
}
