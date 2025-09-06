import 'package:flutter/material.dart';
import '../Modele/Note.dart';
import '../Modele/Database_manager.dart';

void main() {
  runApp(const TodoApp());
}

// Durée pour un éventuel "loading"
Duration get loadingTime => const Duration(milliseconds: 2000);

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TodoPage(),
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _controller = TextEditingController();
  final _db = DBHelper.instance;
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final rows = await _db.fetchNotes();
    setState(() {
      _notes = rows.map((e) => Note.fromMap(e)).toList();
      _loading = false;
    });
  }

  Future<void> _addNote() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    await _db.insertNote(text);
    _controller.clear();
    await _refresh();
  }

  Future<void> _editNote(Note note) async {
    final newText = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final editCtrl = TextEditingController(text: note.content);
        return AlertDialog(
          title: const Text('Modifier la note'),
          content: TextField(
            controller: editCtrl,
            decoration: const InputDecoration(
              hintText: 'Entrer la nouvelle note',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, editCtrl.text.trim()),
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (newText != null && newText.isNotEmpty) {
      await _db.updateNote(note.id!, newText);
      await _refresh();
    }
  }

  Future<void> _deleteNote(Note note) async {
    await _db.deleteNote(note.id!);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To do list'),
        backgroundColor: Colors.amber[300],
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText: 'Ajouter une note',
                          ),
                          onSubmitted: (_) => _addNote(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: _addNote,
                        tooltip: 'Ajouter',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _notes.isEmpty
                        ? const Center(
                            child: Text('Aucune note pour le moment'),
                          )
                        : ListView.separated(
                            itemCount: _notes.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final note = _notes[index];
                              return Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  title: Text(note.content),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        tooltip: 'Modifier',
                                        onPressed: () => _editNote(note),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete),
                                        tooltip: 'Supprimer',
                                        onPressed: () => _deleteNote(note),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
