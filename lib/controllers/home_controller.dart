import 'package:get/get.dart';

import '../models/note_model.dart';
import '../repo/auth_repo.dart';
import '../repo/notes_repo.dart';
import '../routes/app_routes.dart';
import '../utils/helpers/snackbar_helper.dart';

class HomeController extends GetxController {
  HomeController(this._authRepo, this._notesRepo);
  final AuthRepo _authRepo;
  final NotesRepo _notesRepo;

  final notes = <NoteModel>[].obs;
  final isLoading = false.obs;
  final error = RxnString();

  String get email => _authRepo.currentUser?.email ?? '';

  @override
  void onInit() {
    super.onInit();
    loadNotes();
  }

  Future<void> loadNotes() async {
    isLoading.value = true;
    error.value = null;
    try {
      notes.assignAll(await _notesRepo.fetchNotes());
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addNote(String title) async {
    if (title.trim().isEmpty) return;
    try {
      notes.insert(0, await _notesRepo.addNote(title.trim()));
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<void> deleteNote(NoteModel note) async {
    try {
      await _notesRepo.deleteNote(note.id);
      notes.remove(note);
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<void> logout() async {
    await _authRepo.signOut();
    Get.offAllNamed(Routes.login);
  }
}
