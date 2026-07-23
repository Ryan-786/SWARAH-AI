import 'emergency_event.dart';

class DispatchAction {
  const DispatchAction({
    required this.label,
    required this.url,
    required this.description,
    this.isAutomatic = false,
  });

  final String label;
  final String url;
  final String description;
  final bool isAutomatic;
}

class EmergencyDispatchPlan {
  const EmergencyDispatchPlan({
    required this.event,
    required this.actions,
    required this.shareMessage,
  });

  final EmergencyEvent event;
  final List<DispatchAction> actions;
  final String shareMessage;
}
