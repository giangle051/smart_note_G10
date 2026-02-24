import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class NoteService {
  static const String _storageKey = 'notes_storage';

  /// Save a list of Note objects to local storage
  static Future<void> saveNotes(List<Note> notes) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Encode List<Note> to JSON string
      final jsonString = jsonEncode(notes.map((e) => e.toJson()).toList());
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      throw Exception('Failed to save notes: $e');
    }
  }

  /// Load list of Note objects from local storage
  static Future<List<Note>> loadNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get JSON string from storage
      final jsonString = prefs.getString(_storageKey);

      // Return empty list if no data exists
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      // Decode JSON and map to List<Note>
      return (jsonDecode(jsonString) as List<dynamic>)
          .map((item) => Note.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load notes: $e');
    }
  }

  /// Delete a note by id and save updated list
  static Future<void> deleteNote(String id) async {
    try {
      // Load current notes
      final notes = await loadNotes();

      // Remove note with matching id
      notes.removeWhere((note) => note.id == id);

      // Save updated list
      await saveNotes(notes);
    } catch (e) {
      throw Exception('Failed to delete note: $e');
    }
  }

  /// Add a single note to the list
  static Future<void> addNote(Note note) async {
    try {
      final notes = await loadNotes();
      notes.add(note);
      await saveNotes(notes);
    } catch (e) {
      throw Exception('Failed to add note: $e');
    }
  }

  /// Update a note in the list
  static Future<void> updateNote(Note note) async {
    try {
      final notes = await loadNotes();
      final index = notes.indexWhere((n) => n.id == note.id);

      if (index != -1) {
        notes[index] = note;
        await saveNotes(notes);
      }
    } catch (e) {
      throw Exception('Failed to update note: $e');
    }
  }

  /// Clear all notes from storage
  static Future<void> clearAllNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (e) {
      throw Exception('Failed to clear notes: $e');
    }
  }
}
