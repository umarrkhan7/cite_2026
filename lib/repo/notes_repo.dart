import '../models/note_model.dart';
import '../utils/api/api_keys.dart';
import 'base_repo.dart';

/// Sample CRUD repository on the `notes` table (see supabase/schema.sql).
/// Copy this file for each new table.
class NotesRepo extends BaseRepo {
  Future<List<NoteModel>> fetchNotes() => guard(() async {
    final rows = await db
        .from(Tables.notes)
        .select()
        .order('created_at', ascending: false);
    return rows.map(NoteModel.fromJson).toList();
  });

  Future<NoteModel> addNote(String title) => guard(() async {
    final row = await db
        .from(Tables.notes)
        .insert({'title': title, 'user_id': db.auth.currentUser!.id})
        .select()
        .single();
    return NoteModel.fromJson(row);
  });

  Future<void> deleteNote(String id) =>
      guard(() => db.from(Tables.notes).delete().eq('id', id));
}
