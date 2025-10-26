import 'dart:io';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';

class GalleryPage extends StatelessWidget {
  final List<JournalEntry> entries;
  const GalleryPage({Key? key, required this.entries}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final imgs = entries.where((e) => e.imagePath != null).toList();
    if (imgs.isEmpty)
      return const Center(child: Text('Tidak ada foto di galeri'));
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: imgs.length,
      itemBuilder: (c, i) {
        final p = imgs[i].imagePath!;
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ImagePreview(imagePath: p)),
          ),
          child: Hero(
            tag: p,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(File(p), fit: BoxFit.cover),
            ),
          ),
        );
      },
    );
  }
}

class ImagePreview extends StatelessWidget {
  final String imagePath;
  const ImagePreview({Key? key, required this.imagePath}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preview Foto')),
      body: Center(
        child: Hero(tag: imagePath, child: Image.file(File(imagePath))),
      ),
    );
  }
}
