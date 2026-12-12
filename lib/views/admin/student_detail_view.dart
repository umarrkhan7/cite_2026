import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_controller.dart';
import '../../models/profile_model.dart';
import '../../models/study_session_model.dart';
import '../../repo/profile_repo.dart';
import '../../repo/session_repo.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/snackbar_helper.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/section_header.dart';
import '../../widgets/session_tile.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_message.dart';
import '../../widgets/stat_card.dart';

/// Admin: one student's stats, sessions and activate / deactivate.
class StudentDetailView extends StatefulWidget {
  const StudentDetailView({super.key});

  @override
  State<StudentDetailView> createState() => _StudentDetailViewState();
}

class _StudentDetailViewState extends State<StudentDetailView> {
  late ProfileModel student = Get.arguments as ProfileModel;
  final _sessions = SessionRepo();
  final _profiles = ProfileRepo();
  List<StudySessionModel> _list = [];
  bool _loading = true, _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _list = await _sessions.forUser(student.id);
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggleActive() async {
    setState(() => _saving = true);
    try {
      await _profiles.setActive(student.id, !student.isActive);
      final rows = await _profiles.allProfiles();
      student = rows.firstWhere((p) => p.id == student.id);
      if (Get.isRegistered<AdminController>()) {
        Get.find<AdminController>().users.assignAll(rows);
      }
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = _list.where((s) => s.isCompleted).toList();
    final minutes = done.fold<int>(0, (s, e) => s + e.durationMinutes);
    final valueStyle = context.text.titleLarge?.copyWith(
      color: c.textPrimary,
      fontWeight: FontWeight.w800,
    );
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.studentDetails)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SoftCard(
              gradient: c.primaryGradient,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: c.onPrimary,
                    backgroundImage: student.avatarUrl == null
                        ? null
                        : NetworkImage(student.avatarUrl!),
                    child: student.avatarUrl != null
                        ? null
                        : Text(
                            (student.displayName.isEmpty
                                    ? student.email
                                    : student.displayName)[0]
                                .toUpperCase(),
                            style: TextStyle(
                              color: c.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                            ),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.displayName,
                          style: context.text.titleLarge?.copyWith(
                            color: c.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          student.email,
                          style: TextStyle(
                            color: c.onPrimary.withValues(alpha: 0.9),
                          ),
                        ),
                        if (!student.isActive)
                          Text(
                            AppStrings.deactivated,
                            style: TextStyle(
                              color: c.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.check_circle_rounded,
                    iconColor: c.accentSessions,
                    iconBg: c.accentSessionsBg,
                    value: Text('${done.length}', style: valueStyle),
                    label: AppStrings.completedSessions,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    icon: Icons.schedule_rounded,
                    iconColor: c.accentFocus,
                    iconBg: c.accentFocusBg,
                    value: Text('$minutes', style: valueStyle),
                    label: AppStrings.totalFocus,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    icon: Icons.star_rounded,
                    iconColor: c.accentStreak,
                    iconBg: c.accentStreakBg,
                    value: Text('${student.points}', style: valueStyle),
                    label: AppStrings.totalPoints,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: student.isActive ? c.error : c.success,
              ),
              onPressed: _saving ? null : _toggleActive,
              icon: Icon(
                student.isActive
                    ? Icons.block_rounded
                    : Icons.check_circle_rounded,
              ),
              label: Text(
                student.isActive ? AppStrings.deactivate : AppStrings.activate,
              ),
            ),
            const SizedBox(height: 16),
            const SectionHeader(AppStrings.history),
            if (_loading)
              const LoadingBlock()
            else if (_error != null)
              StateMessage(
                icon: Icons.cloud_off_rounded,
                message: _error!,
                isError: true,
                actionLabel: AppStrings.retry,
                onAction: _load,
              )
            else if (_list.isEmpty)
              const StateMessage(
                icon: Icons.timer_outlined,
                message: AppStrings.noSessionsYet,
              )
            else
              ..._list.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SessionTile(session: s),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
