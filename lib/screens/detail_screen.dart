import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/note_service.dart';

class DetailScreen extends StatefulWidget {
  final Note? note;

  const DetailScreen({super.key, this.note});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );

    _titleController.addListener(_onChanged);
    _contentController.addListener(_onChanged);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _onChanged() {
    setState(() => _hasChanges = true);
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a title')));
      return;
    }

    try {
      late Note savedNote;
      if (widget.note == null) {
        // Create new note
        savedNote = Note(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          content: content,
          createdAt: DateTime.now(),
        );
        await NoteService.addNote(savedNote);
      } else {
        // Update existing note
        savedNote = widget.note!.copyWith(title: title, content: content);
        await NoteService.updateNote(savedNote);
      }

      if (mounted) {
        Navigator.pop(context, savedNote);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving note: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_hasChanges) {
          // Auto-save khi back
          await _saveNote();
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () async {
              if (_hasChanges) {
                // Auto-save khi bấm back button
                await _saveNote();
              } else {
                if (mounted) Navigator.pop(context);
              }
            },
          ),
          title: Text(
            widget.note == null ? 'New Note' : 'Edit Note',
            style: const TextStyle(color: Colors.black87, fontSize: 18),
          ),
          centerTitle: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.check, color: Colors.green),
              onPressed: _saveNote,
              tooltip: 'Save Note',
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Title TextField
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    hintText: 'Title',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: null,
                ),
                const SizedBox(height: 16),
                // Content TextField
                TextField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    hintText: 'Start typing...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(fontSize: 16),
                  maxLines: null,
                  minLines: 10,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
