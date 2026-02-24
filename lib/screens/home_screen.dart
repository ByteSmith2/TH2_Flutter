import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/note_model.dart';
import '../services/storage_service.dart';
import '../widgets/note_card.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> notes = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    refresh();
  }

  // 🔥 Hàm reload dữ liệu (quan trọng cho Flutter Web)
  Future<void> refresh() async {
    notes = await StorageService.loadNotes();
    if (mounted) {
      setState(() {});
    }
  }

  List<Note> get filteredNotes {
    if (searchQuery.isEmpty) return notes;
    return notes
        .where(
          (note) =>
              note.title.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();
  }

  Future<void> deleteNote(Note note) async {
    notes.removeWhere((n) => n.id == note.id);
    await StorageService.saveNotes(notes);
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Note - Ngô Văn Hiến - 2351060444"),
      ),
      body: Column(
        children: [
          // 🔍 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Tìm kiếm...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),

          // 📌 DANH SÁCH
          Expanded(
            child: notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.note_alt, size: 80, color: Colors.grey),
                        SizedBox(height: 10),
                        Text(
                          "Bạn chưa có ghi chú nào, hãy tạo mới nhé!",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(8),
                    child: MasonryGridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      itemCount: filteredNotes.length,
                      itemBuilder: (context, index) {
                        final note = filteredNotes[index];

                        return Dismissible(
                          key: Key(note.id),
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text("Xác nhận"),
                                content: const Text(
                                  "Bạn có chắc chắn muốn xóa ghi chú này không?",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text("Hủy"),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text("OK"),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (_) async {
                            await deleteNote(note);
                          },
                          child: NoteCard(
                            note: note,
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(note: note),
                                ),
                              );

                              refresh(); // 🔥 QUAN TRỌNG
                            },
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),

      // ➕ FAB
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DetailScreen()),
          );

          refresh(); // 🔥 QUAN TRỌNG
        },
      ),
    );
  }
}
