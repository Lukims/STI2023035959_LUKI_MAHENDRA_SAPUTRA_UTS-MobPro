import 'dart:io';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../services/storage_service.dart';
import '../ui/custom_card.dart';
import '../ui/journal_tile.dart';
import 'add_entry_page.dart';
import 'gallery_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<JournalEntry> _entries = [];
  int _index = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _entries = await StorageService.loadEntries();
    setState(() => _loading = false);
  }

  Future<void> _save() async => StorageService.saveEntries(_entries);

  Future<void> _openForm([JournalEntry? existing]) async {
    final res = await Navigator.push<JournalEntry?>(
      context,
      MaterialPageRoute(builder: (_) => AddEntryPage(existing: existing)),
    );
    if (res != null) {
      setState(() {
        final i = _entries.indexWhere((e) => e.id == res.id);
        if (i >= 0)
          _entries[i] = res;
        else
          _entries.insert(0, res);
      });
      await _save();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Catatan tersimpan')));
    }
  }

  Future<void> _delete(JournalEntry e) async {
    if (e.imagePath != null) {
      final f = File(e.imagePath!);
      if (await f.exists()) await f.delete();
    }
    setState(() => _entries.removeWhere((el) => el.id == e.id));
    await _save();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Catatan dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildList(),
      Center(
        child: ElevatedButton.icon(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('Tambah'),
        ),
      ),
      GalleryPage(entries: _entries),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Journal'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'clear') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Hapus semua catatan?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  for (final en in _entries) {
                    if (en.imagePath != null) {
                      final f = File(en.imagePath!);
                      if (await f.exists()) await f.delete();
                    }
                  }
                  setState(() => _entries.clear());
                  await _save();
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'clear', child: Text('Hapus semua')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: pages[_index],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.edit), label: 'Tambah'),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_library),
            label: 'Galeri',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.note_add, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Belum ada catatan. Tekan + untuk menambah.'),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _entries.length,
      itemBuilder: (c, i) {
        final e = _entries[i];
        return CustomCard(
          child: JournalTile(
            entry: e,
            onTap: () => _openForm(e),
            onMenuSelected: (action) {
              if (action == 'edit') _openForm(e);
              if (action == 'delete') _confirmDelete(e);
            },
          ),
        );
      },
    );
  }

  void _confirmDelete(JournalEntry e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus catatan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) _delete(e);
  }
}
