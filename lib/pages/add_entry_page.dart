import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class AddEntryPage extends StatefulWidget {
  final JournalEntry? existing;
  const AddEntryPage({Key? key, this.existing}) : super(key: key);
  @override
  State<AddEntryPage> createState() => _AddEntryPageState();
}

class _AddEntryPageState extends State<AddEntryPage> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime _selected = DateTime.now();
  String? _imagePath;
  final ImagePicker _picker = ImagePicker();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _titleCtrl.text = widget.existing!.title;
      _descCtrl.text = widget.existing!.description;
      _selected = widget.existing!.dateTime;
      _imagePath = widget.existing!.imagePath;
    }
  }

  Future<void> _pickImage() async {
    final x = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/${DateTime.now().millisecondsSinceEpoch}_${x.name}',
    );
    await file.writeAsBytes(bytes);
    setState(() => _imagePath = file.path);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selected,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null)
      setState(
        () => _selected = DateTime(
          d.year,
          d.month,
          d.day,
          _selected.hour,
          _selected.minute,
        ),
      );
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selected),
    );
    if (t != null)
      setState(
        () => _selected = DateTime(
          _selected.year,
          _selected.month,
          _selected.day,
          t.hour,
          t.minute,
        ),
      );
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Judul wajib diisi')));
      return;
    }
    setState(() => _saving = true);

    final id = widget.existing?.id ?? UniqueKey().toString();
    final entry = JournalEntry(
      id: id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      dateTime: _selected,
      imagePath: _imagePath,
    );

    Navigator.pop(context, entry);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'Tambah Catatan' : 'Edit Catatan',
        ),
        actions: [
          if (_imagePath != null)
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'remove') {
                  final f = File(_imagePath!);
                  if (await f.exists()) await f.delete();
                  setState(() => _imagePath = null);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'remove', child: Text('Hapus Foto')),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ListView(
            children: [
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Judul'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _descCtrl,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.date_range),
                    label: const Text('Pilih Tanggal'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time),
                    label: const Text('Pilih Waktu'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Waktu: ${_selected.day}/${_selected.month}/${_selected.year} ${_selected.hour.toString().padLeft(2, '0')}:${_selected.minute.toString().padLeft(2, '0')}',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (_imagePath != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(_imagePath!),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Icon(
                        Icons.image,
                        size: 36,
                        color: Colors.grey,
                      ),
                    ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Pilih Foto'),
                  ),
                  const SizedBox(width: 8),
                  if (_imagePath != null)
                    TextButton.icon(
                      onPressed: () async {
                        final f = File(_imagePath!);
                        if (await f.exists()) await f.delete();
                        setState(() => _imagePath = null);
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text('Hapus Foto'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: const Text('Simpan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
