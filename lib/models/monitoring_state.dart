import 'emergency_dispatch_plan.dart';
import 'safety_timer_state.dart';

const Object _latestPlanUnset = Object();

class MonitoringState {
  const MonitoringState({
    required this.isListening,
    required this.isSpeechAvailable,
    required this.isDispatching,
    required this.isRecording,
    required this.showFakeCall,
    required this.transcript,
    required this.statusLabel,
    required this.keywordBurstCount,
    required this.countdownSeconds,
    required this.contactResponseSeconds,
    required this.awaitingContactResponse,
    required this.fakeCallerName,
    required this.safetyTimer,
    this.latestPlan,
  });

  final bool isListening;
  final bool isSpeechAvailable;
  final bool isDispatching;
  final bool isRecording;
  final bool showFakeCall;
  final String transcript;
  final String statusLabel;
  final int keywordBurstCount;
  final int countdownSeconds;
  final int contactResponseSeconds;
  final bool awaitingContactResponse;
  final String fakeCallerName;
  final SafetyTimerState safetyTimer;
  final EmergencyDispatchPlan? latestPlan;

  MonitoringState copyWith({
    bool? isListening,
    bool? isSpeechAvailable,
    bool? isDispatching,
    bool? isRecording,
    bool? showFakeCall,
    String? transcript,
    String? statusLabel,
    int? keywordBurstCount,
    int? countdownSeconds,
    int? contactResponseSeconds,
    bool? awaitingContactResponse,
    String? fakeCallerName,
    SafetyTimerState? safetyTimer,
    Object? latestPlan = _latestPlanUnset,
  }) {
    return MonitoringState(
      isListening: isListening ?? this.isListening,
      isSpeechAvailable: isSpeechAvailable ?? this.isSpeechAvailable,
      isDispatching: isDispatching ?? this.isDispatching,
      isRecording: isRecording ?? this.isRecording,
      showFakeCall: showFakeCall ?? this.showFakeCall,
      transcript: transcript ?? this.transcript,
      statusLabel: statusLabel ?? this.statusLabel,
      keywordBurstCount: keywordBurstCount ?? this.keywordBurstCount,
      countdownSeconds: countdownSeconds ?? this.countdownSeconds,
      contactResponseSeconds:
          contactResponseSeconds ?? this.contactResponseSeconds,
      awaitingContactResponse:
          awaitingContactResponse ?? this.awaitingContactResponse,
      fakeCallerName: fakeCallerName ?? this.fakeCallerName,
      safetyTimer: safetyTimer ?? this.safetyTimer,
      latestPlan: identical(latestPlan, _latestPlanUnset)
          ? this.latestPlan
          : latestPlan as EmergencyDispatchPlan?,
    );
  }

  factory MonitoringState.initial() {
    return MonitoringState(
      isListening: false,
      isSpeechAvailable: false,
      isDispatching: false,
      isRecording: false,
      showFakeCall: false,
      transcript: 'Keyword transcripts will appear here.',
      statusLabel: 'Safety mode standing by',
      keywordBurstCount: 0,
      countdownSeconds: 0,
      contactResponseSeconds: 0,
      awaitingContactResponse: false,
      fakeCallerName: 'Mom',
      safetyTimer: SafetyTimerState.inactive(),
    );
  }
}
