import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/date_time_formatter.dart';
import '../features/app_controller.dart';
import '../features/contacts/contacts_controller.dart';
import '../features/home/home_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/app_secondary_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/fake_call_dialog.dart';
import '../widgets/glass_panel.dart';
import '../widgets/metric_card.dart';
import '../widgets/section_title.dart';
import '../widgets/sos_pulse_button.dart';
import '../widgets/status_chip.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static const routePath = '/home';

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _timerController = TextEditingController(
    text: '120',
  );
  final TextEditingController _fakeCallerController = TextEditingController(
    text: 'Mom',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(homeControllerProvider.notifier).initialize();
    });
  }

  @override
  void dispose() {
    _timerController.dispose();
    _fakeCallerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark
        ? AppColors.softWhite.withValues(alpha: 0.72)
        : AppColors.mutedText;
    final appState = ref.watch(appControllerProvider).valueOrNull;
    final contacts =
        ref.watch(contactsControllerProvider).valueOrNull ?? const [];
    final monitor = ref.watch(homeControllerProvider);

    ref.listen(homeControllerProvider, (previous, next) {
      if (next.showFakeCall && previous?.showFakeCall != true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showDialog<void>(
            context: context,
            builder: (_) => FakeCallDialog(
              callerName: next.fakeCallerName,
              onDismiss: () =>
                  ref.read(homeControllerProvider.notifier).dismissFakeCall(),
            ),
          );
        });
      }
    });

    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          ignoring: monitor.isLockdownActive,
          child: AppPageScaffold(
            title: 'Safety Dashboard',
            subtitle:
                'Voice status, SOS dispatch, timers, and quick safety actions in one premium control room.',
            actions: [
              IconButton(
                tooltip: 'Map',
                onPressed: () => context.push('/maps'),
                icon: const Icon(Icons.map_rounded),
              ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassPanel(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 900;
                      final mainPanel = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle(
                            title: 'Active protection',
                            subtitle:
                                'A web-safe adaptation of live safety monitoring and emergency dispatch.',
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              StatusChip(
                                label: monitor.isListening ? 'Listening' : 'Paused',
                                color: monitor.isListening
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                              StatusChip(
                                label: appState?.isOwnerVerified == true
                                    ? 'Voice Verified'
                                    : 'Verification Pending',
                                color: appState?.isOwnerVerified == true
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                              StatusChip(
                                label: contacts.isNotEmpty
                                    ? '${contacts.length} Contacts Connected'
                                    : 'No Contacts Yet',
                                color: contacts.isNotEmpty
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            monitor.statusLabel,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Keyword: "${appState?.emergencyKeyword ?? 'Red Rose'}"',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(color: mutedColor),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: AppPrimaryButton(
                                  label: monitor.isListening
                                      ? 'Pause Listening'
                                      : 'Start Listening',
                                  icon: monitor.isListening
                                      ? Icons.pause_circle
                                      : Icons.mic,
                                  onPressed: () {
                                    ref
                                        .read(
                                          homeControllerProvider.notifier,
                                        )
                                        .toggleListening();
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppSecondaryButton(
                                  label: 'Profile',
                                  icon: Icons.person_rounded,
                                  onPressed: () => context.push('/profile'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Live transcript',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            monitor.transcript,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: mutedColor),
                          ),
                        ],
                      );

                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: mainPanel),
                            const SizedBox(width: 24),
                            Center(
                              child: SosPulseButton(
                                onPressed: () => ref
                                    .read(homeControllerProvider.notifier)
                                    .dispatchManualSos(),
                              ),
                            ),
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          mainPanel,
                          const SizedBox(height: 24),
                          Center(
                            child: SosPulseButton(
                              onPressed: () => ref
                                  .read(homeControllerProvider.notifier)
                                  .dispatchManualSos(),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (monitor.hasRiskWarning) ...[
                  const SizedBox(height: 18),
                  GlassPanel(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.danger,
                          size: 30,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                monitor.riskWarningTitle,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: AppColors.danger,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(monitor.riskWarningBody),
                              const SizedBox(height: 8),
                              Text(
                                'Alert only: this warns the user to stay careful. It does not trigger SOS unless the keyword or SOS button is used.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: mutedColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                GlassPanel(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.map_rounded,
                        color: AppColors.olive,
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Red Area Alert System',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Checks your live location against configured high-risk regions and warns you to stay alert if you enter a red area.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: mutedColor),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                AppPrimaryButton(
                                  label: 'Open Risk Map',
                                  icon: Icons.shield_rounded,
                                  onPressed: () => context.push('/maps'),
                                ),
                                AppSecondaryButton(
                                  label: monitor.isRiskScanning
                                      ? 'Always Scanning'
                                      : 'Starting Scanner',
                                  icon: monitor.isRiskScanning
                                      ? Icons.radar_rounded
                                      : Icons.sync_rounded,
                                  onPressed: null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (monitor.countdownSeconds > 0) ...[
                  const SizedBox(height: 18),
                  GlassPanel(
                    child: Row(
                      children: [
                        const Icon(Icons.timer_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Dispatching to emergency contacts in ${monitor.countdownSeconds} seconds.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (monitor.awaitingContactResponse) ...[
                  const SizedBox(height: 18),
                  GlassPanel(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(Icons.contact_support_rounded),
                        SizedBox(
                          width: 640,
                          child: Text(
                            'Waiting ${monitor.contactResponseSeconds}s for a contact response before Swarah sends an AI voice call.',
                          ),
                        ),
                        SizedBox(
                          width: 230,
                          child: AppSecondaryButton(
                            label: 'Contact Responded',
                            icon: Icons.check_circle_rounded,
                            onPressed: () => ref
                                .read(homeControllerProvider.notifier)
                                .markContactResponded(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Total SOS',
                        value: '${appState?.totalSosTriggered ?? 0}',
                        icon: Icons.sos_rounded,
                        caption: 'All manual and automatic dispatches.',
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Last Voice Match',
                        value:
                            '${((appState?.lastVoiceMatchScore ?? 0) * 100).toStringAsFixed(0)}%',
                        icon: Icons.record_voice_over_rounded,
                        caption: 'Latest verification confidence.',
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Last Emergency',
                        value: appState?.lastEmergencyAt == null
                            ? 'Never'
                            : DateTimeFormatter.time(
                                appState!.lastEmergencyAt!,
                              ),
                        icon: Icons.event_available_rounded,
                        caption: 'Most recent dispatch time.',
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Safety Timer',
                        value: monitor.safetyTimer.isActive
                            ? '${monitor.safetyTimer.remainingSeconds}s'
                            : 'Inactive',
                        icon: Icons.hourglass_top_rounded,
                        caption: 'Arms a timed emergency workflow.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SectionTitle(
                  title: 'Quick actions',
                  subtitle:
                      'Simulate multi-trigger workflows, fake calls, and timed safety routines.',
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: 360,
                      child: GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Keyword burst simulation',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                AppSecondaryButton(
                                  label: 'Test Keyword',
                                  icon: Icons.looks_one_rounded,
                                  onPressed: () => ref
                                      .read(homeControllerProvider.notifier)
                                      .simulateKeywordBurst(1),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 360,
                      child: GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Safety timer',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Seconds until trigger',
                              controller: _timerController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.timer_rounded,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: AppPrimaryButton(
                                    label: 'Arm Timer',
                                    onPressed: () {
                                      final seconds =
                                          int.tryParse(_timerController.text) ??
                                          120;
                                      ref
                                          .read(homeControllerProvider.notifier)
                                          .startSafetyTimer(seconds);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AppSecondaryButton(
                                    label: 'Cancel',
                                    onPressed: () => ref
                                        .read(homeControllerProvider.notifier)
                                        .cancelSafetyTimer(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 360,
                      child: GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Discreet escape tools',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Fake caller name',
                              controller: _fakeCallerController,
                              prefixIcon: Icons.call_rounded,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: AppPrimaryButton(
                                    label: 'Fake Call',
                                    onPressed: () => ref
                                        .read(homeControllerProvider.notifier)
                                        .showFakeCall(
                                          _fakeCallerController.text
                                                  .trim()
                                                  .isEmpty
                                              ? 'Mom'
                                              : _fakeCallerController.text
                                                    .trim(),
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AppSecondaryButton(
                                    label: 'Shake Demo',
                                    onPressed: () => ref
                                        .read(homeControllerProvider.notifier)
                                        .triggerShakeDemo(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (monitor.latestPlan != null) ...[
                  const SizedBox(height: 28),
                  const SectionTitle(
                    title: 'Prepared dispatch plan',
                    subtitle:
                        'Swarah AI prepares every urgent contact, message, and AI-call action in one place.',
                  ),
                  const SizedBox(height: 16),
                  GlassPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          monitor.latestPlan!.event.actionLabel,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text(monitor.latestPlan!.shareMessage),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: monitor.latestPlan!.actions
                              .map(
                                (action) => action.isAutomatic
                                    ? Tooltip(
                                        message: action.description,
                                        child: Chip(
                                          avatar: const Icon(
                                            Icons.cloud_done_rounded,
                                            size: 18,
                                          ),
                                          label: Text(action.label),
                                        ),
                                      )
                                    : FilledButton.tonalIcon(
                                        onPressed: () async {
                                          final uri = Uri.tryParse(action.url);
                                          if (uri != null) {
                                            await launchUrl(
                                              uri,
                                              webOnlyWindowName: '_blank',
                                            );
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.open_in_new_rounded,
                                        ),
                                        label: Text(action.label),
                                      ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (monitor.isLockdownActive)
          _HomeLockdownOverlay(seconds: monitor.lockdownSeconds),
      ],
    );
  }
}

class _HomeLockdownOverlay extends StatelessWidget {
  const _HomeLockdownOverlay({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ModalBarrier(
          dismissible: false,
          color: AppColors.midnight.withValues(alpha: 0.86),
        ),
        Center(
          child: Container(
            width: 360,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.cream.withValues(alpha: 0.98),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 36,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_clock_rounded,
                  size: 50,
                  color: AppColors.olive,
                ),
                const SizedBox(height: 16),
                Text(
                  'Emergency lockdown active',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Controls are frozen while Swarah AI completes emergency dispatch.',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
                ),
                const SizedBox(height: 22),
                Text(
                  '${seconds}s',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: AppColors.olive,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
