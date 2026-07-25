import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_state.dart';
import '../../models/emergency_event.dart';
import '../../models/monitoring_state.dart';
import '../../models/safety_timer_state.dart';
import '../../services/ai_call_service.dart';
import '../../services/emergency_service.dart';
import '../../services/location_service.dart';
import '../../services/risk_zone_service.dart';
import '../../services/speech_detection_service.dart';
import '../../services/tts_service.dart';
import '../app_controller.dart';
import '../contacts/contacts_controller.dart';
import '../history/history_controller.dart';

final homeControllerProvider =
    NotifierProvider<HomeController, MonitoringState>(HomeController.new);

class HomeController extends Notifier<MonitoringState> {
  static const int _contactResponseWindowSeconds = 20;
  static const int _uiLockdownSeconds = 40;
  static const int _riskScanSeconds = 30;
  static const Duration _keywordEmergencyCooldown = Duration(seconds: 60);

  Timer? _countdownTimer;
  Timer? _safetyTimer;
  Timer? _contactResponseTimer;
  Timer? _lockdownTimer;
  Timer? _riskScanTimer;
  String? _lastRiskZoneId;
  DateTime? _lastRiskVoiceAlertAt;
  DateTime? _keywordEmergencyCooldownUntil;

  @override
  MonitoringState build() {
    ref.onDispose(() {
      _countdownTimer?.cancel();
      _safetyTimer?.cancel();
      _contactResponseTimer?.cancel();
      _lockdownTimer?.cancel();
      _riskScanTimer?.cancel();
      ref.read(speechDetectionServiceProvider).stopListening();
    });
    return MonitoringState.initial();
  }

  Future<void> initialize() async {
    final available = await ref
        .read(speechDetectionServiceProvider)
        .initialize();
    state = state.copyWith(
      isSpeechAvailable: available,
      statusLabel: available
          ? 'Voice monitoring ready'
          : 'Voice monitoring unavailable in this browser session',
    );
    _startRiskMonitoring();
  }

  Future<void> toggleListening() async {
    if (state.isListening) {
      await ref.read(speechDetectionServiceProvider).stopListening();
      state = state.copyWith(
        isListening: false,
        statusLabel: 'Listening paused',
      );
      return;
    }

    final appState =
        ref.read(appControllerProvider).value ?? AppState.initial();
    final started = await ref
        .read(speechDetectionServiceProvider)
        .startListening(
          keyword: appState.emergencyKeyword,
          onKeywordBurst: _handleKeywordBurst,
          onTranscript: (transcript) {
            state = state.copyWith(transcript: transcript);
          },
        );

    if (!started) {
      state = state.copyWith(
        isListening: false,
        statusLabel:
            'Microphone could not start. Allow mic access, then press Start Listening again.',
      );
      return;
    }

    state = state.copyWith(
      isListening: true,
      statusLabel: 'Listening for "${appState.emergencyKeyword}"',
    );
  }

  Future<void> simulateKeywordBurst(int count) async {
    await _handleKeywordBurst(1, 'Simulated keyword trigger');
  }

  Future<void> dispatchManualSos() async {
    await _dispatch(EmergencySeverity.manual, 'Manual SOS button');
  }

  Future<void> triggerShakeDemo() async {
    await _dispatch(EmergencySeverity.shake, 'Shake trigger demo');
  }

  Future<void> startSafetyTimer(int seconds) async {
    _safetyTimer?.cancel();
    state = state.copyWith(
      safetyTimer: SafetyTimerState(
        isActive: true,
        totalSeconds: seconds,
        remainingSeconds: seconds,
      ),
      statusLabel: 'Safety timer armed',
    );

    _safetyTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      final nextRemaining = state.safetyTimer.remainingSeconds - 1;
      if (nextRemaining <= 0) {
        timer.cancel();
        state = state.copyWith(safetyTimer: SafetyTimerState.inactive());
        await _dispatch(EmergencySeverity.timer, 'Safety timer expired');
        return;
      }

      state = state.copyWith(
        safetyTimer: state.safetyTimer.copyWith(
          remainingSeconds: nextRemaining,
        ),
      );
    });
  }

  void cancelSafetyTimer() {
    _safetyTimer?.cancel();
    state = state.copyWith(
      safetyTimer: SafetyTimerState.inactive(),
      statusLabel: 'Safety timer cancelled',
    );
  }

  void showFakeCall([String callerName = 'Mom']) {
    state = state.copyWith(showFakeCall: true, fakeCallerName: callerName);
  }

  void dismissFakeCall() {
    state = state.copyWith(showFakeCall: false);
  }

  void clearDispatchPlan() {
    state = state.copyWith(latestPlan: null);
  }

  void markContactResponded() {
    _contactResponseTimer?.cancel();
    state = state.copyWith(
      awaitingContactResponse: false,
      contactResponseSeconds: 0,
      statusLabel: 'Contact response received',
    );
  }

  Future<void> _handleKeywordBurst(int count, String transcript) async {
    final isSimulation = transcript.startsWith('Simulated keyword');
    final now = DateTime.now();

    if (state.isDispatching || state.awaitingContactResponse) {
      state = state.copyWith(transcript: transcript);
      return;
    }

    if (!isSimulation &&
        _keywordEmergencyCooldownUntil != null &&
        now.isBefore(_keywordEmergencyCooldownUntil!)) {
      state = state.copyWith(transcript: transcript);
      return;
    }

    if (!isSimulation) {
      _keywordEmergencyCooldownUntil = now.add(_keywordEmergencyCooldown);
      _countdownTimer?.cancel();
      state = state.copyWith(
        transcript: transcript,
        keywordBurstCount: 1,
        countdownSeconds: 0,
        statusLabel: 'Keyword heard once. Sending emergency message now...',
      );
      await ref.read(ttsServiceProvider).stop();
      await _dispatch(EmergencySeverity.contacts, 'Keyword heard once');
      return;
    }

    state = state.copyWith(
      transcript: transcript,
      keywordBurstCount: count,
      statusLabel: 'Keyword detected $count time${count == 1 ? '' : 's'}',
    );

    _countdownTimer?.cancel();
    state = state.copyWith(
      countdownSeconds: 0,
      statusLabel: 'Keyword heard once. Sending emergency message now...',
    );
    await _dispatch(EmergencySeverity.contacts, 'Keyword heard once');
  }

  Future<void> _dispatch(
    EmergencySeverity severity,
    String triggerSource,
  ) async {
    _countdownTimer?.cancel();
    await ref.read(ttsServiceProvider).stop();
    if (severity != EmergencySeverity.aiCall) {
      _startUiLockdown();
    }
    if (severity != EmergencySeverity.contacts) {
      _contactResponseTimer?.cancel();
    }
    state = state.copyWith(
      countdownSeconds: 0,
      isDispatching: true,
      awaitingContactResponse: false,
      contactResponseSeconds: 0,
      statusLabel: 'Preparing dispatch plan...',
    );

    final appState =
        ref.read(appControllerProvider).value ?? AppState.initial();
    final contacts = ref.read(contactsControllerProvider).value ?? const [];
    final plan = await ref
        .read(emergencyServiceProvider)
        .createPlan(
          severity: severity,
          triggerSource: triggerSource,
          appState: appState,
          contacts: contacts,
        );

    await ref.read(historyControllerProvider.notifier).addEvent(plan.event);
    await ref
        .read(appControllerProvider.notifier)
        .registerEmergency(plan.event);

    var nextStatusLabel = '${plan.event.actionLabel} ready';
    if (severity == EmergencySeverity.contacts) {
      final messageResult = await ref
          .read(aiCallServiceProvider)
          .sendEmergencyMessages(plan: plan, contacts: contacts);
      nextStatusLabel = messageResult.message;
    } else if (severity == EmergencySeverity.aiCall) {
      final callResult = await ref
          .read(aiCallServiceProvider)
          .placeEmergencyCalls(plan: plan, contacts: contacts);
      nextStatusLabel = callResult.message;
    }

    state = state.copyWith(
      isDispatching: false,
      isRecording: true,
      latestPlan: plan,
      keywordBurstCount: 0,
      statusLabel: nextStatusLabel,
    );
    unawaited(_speakDispatchStatus(severity, nextStatusLabel));

    if (severity == EmergencySeverity.contacts) {
      _startContactResponseWindow(previousStatus: nextStatusLabel);
    }
  }

  Future<void> _speakDispatchStatus(
    EmergencySeverity severity,
    String statusLabel,
  ) async {
    final tts = ref.read(ttsServiceProvider);
    if (severity == EmergencySeverity.contacts) {
      await tts.speak(
        'Emergency message sent to your contact. I am waiting twenty seconds for a response.',
      );
      return;
    }

    if (severity == EmergencySeverity.aiCall) {
      await tts.speak(
        'AI voice call has been sent to your emergency contact with your location.',
      );
      return;
    }

    await tts.speak(statusLabel);
  }

  void _startContactResponseWindow({required String previousStatus}) {
    _contactResponseTimer?.cancel();
    var remaining = _contactResponseWindowSeconds;
    state = state.copyWith(
      awaitingContactResponse: true,
      contactResponseSeconds: remaining,
      statusLabel: '$previousStatus Waiting 20s for contact response.',
    );

    _contactResponseTimer = Timer.periodic(const Duration(seconds: 1), (
      timer,
    ) async {
      remaining -= 1;
      if (remaining <= 0) {
        timer.cancel();
        state = state.copyWith(
          awaitingContactResponse: false,
          contactResponseSeconds: 0,
          statusLabel: 'No contact response. Preparing AI call...',
        );
        await _dispatch(
          EmergencySeverity.aiCall,
          'No contact response after keyword alert',
        );
        return;
      }

      state = state.copyWith(contactResponseSeconds: remaining);
    });
  }

  void _startUiLockdown() {
    if (state.isLockdownActive) {
      return;
    }

    _lockdownTimer?.cancel();
    var remaining = _uiLockdownSeconds;
    state = state.copyWith(lockdownSeconds: remaining);

    _lockdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remaining -= 1;
      if (remaining <= 0) {
        timer.cancel();
        state = state.copyWith(lockdownSeconds: 0);
        return;
      }

      state = state.copyWith(lockdownSeconds: remaining);
    });
  }

  void _startRiskMonitoring() {
    if (_riskScanTimer?.isActive == true) {
      state = state.copyWith(isRiskScanning: true);
      return;
    }

    _riskScanTimer?.cancel();
    state = state.copyWith(isRiskScanning: true);
    _scanRiskArea();
    _riskScanTimer = Timer.periodic(const Duration(seconds: _riskScanSeconds), (
      _,
    ) {
      _scanRiskArea();
    });
  }

  Future<void> _scanRiskArea() async {
    final location = await ref
        .read(locationServiceProvider)
        .getCurrentLocation();
    final zone = ref.read(riskZoneServiceProvider).analyze(location);

    if (zone == null) {
      _lastRiskZoneId = null;
      state = state.copyWith(
        isRiskScanning: true,
        riskWarningTitle: '',
        riskWarningBody: '',
        riskWarningLevel: '',
      );
      return;
    }

    final warningTitle = '${zone.level.label}: ${zone.name}';
    final warningBody = '${zone.reason} ${zone.advice}';
    state = state.copyWith(
      isRiskScanning: true,
      riskWarningTitle: warningTitle,
      riskWarningBody: warningBody,
      riskWarningLevel: zone.level.label,
    );

    if (_lastRiskZoneId != zone.id && zone.isHighRisk) {
      _lastRiskZoneId = zone.id;
      state = state.copyWith(
        statusLabel:
            'Safety warning: you are in ${zone.level.label.toLowerCase()}. Stay alert.',
      );
      if (state.isDispatching ||
          state.awaitingContactResponse ||
          state.isLockdownActive) {
        return;
      }
      await _speakRiskWarning(zone.level.label, zone.name);
    }
  }

  Future<void> _speakRiskWarning(String levelLabel, String zoneName) async {
    final now = DateTime.now();
    final lastAlert = _lastRiskVoiceAlertAt;
    if (lastAlert != null && now.difference(lastAlert).inMinutes < 30) {
      return;
    }

    _lastRiskVoiceAlertAt = now;
    await ref
        .read(ttsServiceProvider)
        .speak(
          'Safety alert. You are entering a $levelLabel. $zoneName. Please stay alert, avoid isolated areas, and keep Swarah AI active.',
        );
  }
}
