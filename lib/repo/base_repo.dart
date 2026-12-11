import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';

/// Thrown by repositories with a message that is safe to show in the UI.
class AppException implements Exception {
  AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Shared helpers for every repository.
abstract class BaseRepo {
  SupabaseClient get db => SupabaseService.client;

  /// Runs a Supabase call and turns its errors into [AppException].
  Future<T> guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on AuthException catch (e) {
      throw AppException(e.message);
    } on PostgrestException catch (e) {
      throw AppException(e.message);
    } on StorageException catch (e) {
      throw AppException(e.message);
    } catch (e) {
      throw AppException(e.toString());
    }
  }
}
