import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../utils/colors/app_colors.dart';
import '../../utils/strings/app_strings.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.home),
        actions: [
          IconButton(
            tooltip: AppStrings.logout,
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addNote),
      ),
      body: RefreshIndicator(
        onRefresh: controller.loadNotes,
        child: Obx(() {
          if (controller.isLoading.value && controller.notes.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.error.value != null) {
            return _Message(
              text: controller.error.value!,
              action: TextButton(
                onPressed: controller.loadNotes,
                child: const Text(AppStrings.retry),
              ),
            );
          }
          if (controller.notes.isEmpty) {
            return const _Message(text: AppStrings.noNotes);
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.notes.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              if (i == 0) {
                return Text(
                  '${AppStrings.welcome}, ${controller.email}',
                  style: const TextStyle(color: AppColors.textSecondary),
                );
              }
              final note = controller.notes[i - 1];
              return Card(
                child: ListTile(
                  title: Text(note.title),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
                    ),
                    onPressed: () => controller.deleteNote(note),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }

  void _showAddDialog() {
    final textCtrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text(AppStrings.addNote),
        content: TextField(controller: textCtrl, autofocus: true),
        actions: [
          TextButton(
            onPressed: () {
              controller.addNote(textCtrl.text);
              Get.back();
            },
            child: const Text(AppStrings.addNote),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    // ListView so pull-to-refresh still works on empty / error states.
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 120),
        Text(text, textAlign: TextAlign.center),
        ?action,
      ],
    );
  }
}
