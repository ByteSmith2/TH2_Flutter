import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../services/storage_service.dart';

class DetailScreen extends StatefulWidget {
  final Note? note;

  const DetailScreen({super.key, this.note});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late TextEditingController titleController;
  late TextEditingController contentController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.note?.title ?? "");
    contentController = TextEditingController(text: widget.note?.content ?? "");
  }

  Future<void> saveNote() async {
    if (titleController.text.trim().isEmpty &&
        contentController.text.trim().isEmpty) {
      return;
    }

    List<Note> notes = await StorageService.loadNotes();

    if (widget.note != null) {
      int index = notes.indexWhere((n) => n.id == widget.note!.id);
      notes[index] = Note(
        id: widget.note!.id,
        title: titleController.text,
        content: contentController.text,
        createdAt: DateTime.now(),
      );
    } else {
      notes.add(
        Note(
          id: DateTime.now().toString(),
          title: titleController.text,
          content: contentController.text,
          createdAt: DateTime.now(),
        ),
      );
    }

    await StorageService.saveNotes(notes);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await saveNote();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: "Tiêu đề",
                  border: InputBorder.none,
                ),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: contentController,
                  maxLines: null,
                  expands: true,
                  decoration: const InputDecoration(
                    hintText: "Nội dung...",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
