import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/firebase_service.dart';
import '../services/laravel_api.dart';

class AddTourScreen extends StatefulWidget {
  const AddTourScreen({super.key});

  @override
  State<AddTourScreen> createState() => _AddTourScreenState();
}

class _AddTourScreenState extends State<AddTourScreen> {
  final _titleAr = TextEditingController();
  final _titleEn = TextEditingController();
  File? _cover;
  File? _firstScene;
  bool _saving = false;

  Future<void> _pick(bool cover) async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x == null) return;
    setState(() {
      if (cover) {
        _cover = File(x.path);
      } else {
        _firstScene = File(x.path);
      }
    });
  }

  Future<void> _save() async {
    if (_titleAr.text.trim().isEmpty || _cover == null || _firstScene == null) {
      _showError('أكمل جميع الحقول');
      return;
    }
    setState(() => _saving = true);
    try {
      final api = context.read<LaravelApi>();
      final firebaseSvc = context.read<PanoramaFirebaseService>();
      final tourId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // Upload images to Laravel server instead of Firebase Storage
      final coverUrl = await api.uploadImage(_cover!, filename: 'panorama_${tourId}_cover.jpg');
      final sceneUrl = await api.uploadImage(_firstScene!, filename: 'panorama_${tourId}_scene_${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      // Store tour data in Firestore (keeping Firebase for data storage)
      final tour = PanoramaTour(
        id: tourId,
        title: _titleAr.text.trim(),
        titleEnglish: _titleEn.text.trim(),
        image: coverUrl,
      );
      await firebaseSvc.createTour(tour);
      await firebaseSvc.addScene(tourId, sceneUrl);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) _showError('فشل الحفظ: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة جولة جديدة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleAr,
            decoration: const InputDecoration(
              labelText: 'العنوان بالعربية *',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleEn,
            decoration: const InputDecoration(
              labelText: 'العنوان بالإنجليزية',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          _pickTile('صورة الغلاف *', _cover, () => _pick(true)),
          const SizedBox(height: 8),
          _pickTile('صورة البانوراما الأولى 360° *', _firstScene, () => _pick(false)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('حفظ الجولة'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pickTile(String label, File? file, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(10),
          image: file != null
              ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
              : null,
        ),
        child: file == null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate, size: 36, color: Colors.grey.shade600),
                    const SizedBox(height: 6),
                    Text(label, style: TextStyle(color: Colors.grey.shade700)),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}
