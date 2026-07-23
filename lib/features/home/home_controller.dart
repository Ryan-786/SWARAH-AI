import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_state.dart';
import '../../models/emergency_event.dart';
import '../../models/monitoring_state.dart';
import '../../models/safety_timer_state.dart';
import '../../services/ai_call_service.dart';
import '../../services/emergency_service.dart';
import '../../services/speech_detection_service.dart';
import '../app_controller.dart';
import '../contacts/contacts_controller.dart';
import '../history/history_controller.dart';

final homeControllerProvider =
    NotifierProvider<HomeController, MonitoringState>(HomeController.new);

class HomeController extends Notifier<MonitoringState> {
  static const int _contactResponseWindowSeconds = 20;

  Timer? _countdownTimer;
  Timer? _safetyTimer;
  Timer? _contactResponseTimer;

  @override
  MonitoringState build() {
    ref.onDispose(() {
      _countdownTimer?.cancel();
      _safetyTimer?.cancel();
      _contactResponseTimer?.cancel();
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
    await _handleKeywordBurst(count, 'Simulated keyword burst #$count');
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
    state = state.copyWith(
      transcript: transcript,
      keywordBurstCount: count,
      statusLabel: 'Keyword detected $count time${count == 1 ? '' : 's'}',
    );

    if (count == 1) {
      _countdownTimer?.cancel();
      state = state.copyWith(
        countdownSeconds: 0,
        statusLabel: 'Keyword heard once. Sending emergency message now...',
      );
      await _dispatch(EmergencySeverity.contacts, 'Keyword heard once');
      return;
    }

    if (count == 2) {
      await _dispatch(EmergencySeverity.police, 'Keyword repeated twice');
      return;
    }

    await _dispatch(
      EmergencySeverity.ambulance,
      'Keyword repeated three times',
    );
  }

  Future<void> _dispatch(
    EmergencySeverity severity,
    String triggerSource,
  ) async {
    _countdownTimer?.cancel();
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

    if (severity == EmergencySeverity.contacts) {
      _startContactResponseWindow(previousStatus: nextStatusLabel);
    }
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
}
