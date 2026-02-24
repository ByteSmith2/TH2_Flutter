import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';

class StorageService {
  static const String key = "notes";

  static Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> noteStrings = notes.map((note) => note.toJson()).toList();
    await prefs.setStringList(key, noteStrings);
  }

  static Future<List<Note>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? noteStrings = prefs.getStringList(key);

    if (noteStrings == null) return [];

    return noteStrings.map((noteString) => Note.fromJson(noteString)).toList();
  }
}
