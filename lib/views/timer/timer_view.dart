import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/timer_controller.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/soft_card.dart';

class TimerView extends GetView<TimerController> {
  const TimerView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      bottom: false,
      child: Obx(() {
        final st = controller.status.value;
        final active = controller.isActive;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Text(
              AppStrings.focusTimer,
              style: context.text.headlineSmall?.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            // ---- Duration picker ----
            Text(
              AppStrings.chooseDuration,
              style: TextStyle(color: c.textSecondary),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final m in TimerController.durations)
                  _DurationChip(
                    label: '$m ${AppStrings.minutes}',
                    selected: controller.selectedMinutes.value == m,
                    enabled: !active,
                    onTap: () => controller.selectDuration(m),
                  ),
                _DurationChip(
                  label:
                      ![
                        ...TimerController.durations,
                        TimerController.demoDuration,
                      ].contains(controller.selectedMinutes.value)
                      ? '${controller.selectedMinutes.value} ${AppStrings.minutes}'
                      : AppStrings.custom,
                  selected: ![
                    ...TimerController.durations,
                    TimerController.demoDuration,
                  ].contains(controller.selectedMinutes.value),
                  enabled: !active,
                  onTap: _customDialog,
                ),
                _DurationChip(
                  label: AppStrings.demoMinute,
                  selected:
                      controller.selectedMinutes.value ==
                      TimerController.demoDuration,
                  enabled: !active,
                  onTap: () =>
                      controller.selectDuration(TimerController.demoDuration),
                ),
              ],
            ),
            const SizedBox(height: 28),
            // ---- Big countdown ----
            Center(
              child: Container(
                width: 270,
                height: 270,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.card,
                  boxShadow: c.softShadow,
                ),
                padding: const EdgeInsets.all(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: controller.progress,
                      strokeWidth: 14,
                      strokeCap: StrokeCap.round,
                      backgroundColor: c.cardAlt,
                      color: c.primary,
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            controller.clock,
                            style: context.text.displayMedium?.copyWith(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(switch (st) {
                            TimerStatus.running => AppStrings.focusing,
                            TimerStatus.paused => AppStrings.paused,
                            TimerStatus.finishing => '...',
                            TimerStatus.idle => AppStrings.readyToFocus,
                          }, style: TextStyle(color: c.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            if (!active)
              SoftCard(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: TextField(
                  controller: controller.titleCtrl,
                  maxLength: 60,
                  decoration: InputDecoration(
                    hintText: AppStrings.sessionTitleHint,
                    counterText: '',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    prefixIcon: Icon(
                      Icons.edit_note_rounded,
                      color: c.textMuted,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            // ---- Controls ----
            if (st == TimerStatus.idle)
              ElevatedButton.icon(
                onPressed: controller.isBusy.value ? null : controller.start,
                icon: controller.isBusy.value
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.onPrimary,
                        ),
                      )
                    : const Icon(Icons.play_arrow_rounded),
                label: const Text(AppStrings.start),
              )
            else if (st == TimerStatus.finishing)
              Center(child: CircularProgressIndicator(color: c.primary))
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        shape: const StadiumBorder(),
                        foregroundColor: c.error,
                        side: BorderSide(color: c.error),
                      ),
                      onPressed: () => _confirmGiveUp(),
                      icon: const Icon(Icons.close_rounded),
                      label: const Text(AppStrings.giveUp),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: st == TimerStatus.running
                          ? controller.pause
                          : controller.resume,
                      icon: Icon(
                        st == TimerStatus.running
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        st == TimerStatus.running
                            ? AppStrings.pause
                            : AppStrings.resume,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        );
      }),
    );
  }

  void _customDialog() {
    final ctrl = TextEditingController();
    final key = GlobalKey<FormState>();
    Get.dialog(
      AlertDialog(
        title: const Text(AppStrings.custom),
        content: Form(
          key: key,
          child: TextFormField(
            controller: ctrl,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: AppStrings.customMinutes,
            ),
            validator: (v) {
              final n = int.tryParse(v?.trim() ?? '');
              return (n == null || n < 1 || n > 240)
                  ? AppStrings.invalidMinutes
                  : null;
            },
          ),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text(AppStrings.no)),
          TextButton(
            onPressed: () {
              if (!(key.currentState?.validate() ?? false)) return;
              controller.setCustom(int.parse(ctrl.text.trim()));
              Get.back();
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
  }

  void _confirmGiveUp() {
    Get.dialog(
      AlertDialog(
        content: const Text(AppStrings.giveUpConfirm),
        actions: [
          TextButton(onPressed: Get.back, child: const Text(AppStrings.no)),
          TextButton(
            onPressed: () {
              Get.back();
              controller.giveUp();
            },
            child: const Text(AppStrings.yes),
          ),
        ],
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Opacity(
      opacity: enabled || selected ? 1 : 0.5,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            gradient: selected ? c.primaryGradient : null,
            color: selected ? null : c.card,
            borderRadius: BorderRadius.circular(16),
            boxShadow: selected ? c.primaryGlow : c.softShadow,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? c.onPrimary : c.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
