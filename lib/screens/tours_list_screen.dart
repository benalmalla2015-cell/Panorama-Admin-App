import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/models.dart';
import '../services/firebase_service.dart';
import '../widgets/delete_confirm_dialog.dart';
import 'add_tour_screen.dart';
import 'scene_editor_screen.dart';
import 'panorama_viewer_screen.dart';

class ToursListScreen extends StatefulWidget {
  const ToursListScreen({super.key});

  @override
  State<ToursListScreen> createState() => _ToursListScreenState();
}

class _ToursListScreenState extends State<ToursListScreen> {
  bool _loading = true;
  List<PanoramaTour> _tours = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final svc = context.read<PanoramaFirebaseService>();
    final tours = await svc.getTours();
    setState(() {
      _tours = tours;
      _loading = false;
    });
  }

  Future<void> _delete(PanoramaTour tour) async {
    final ok = await showDeleteConfirm(context,
        title: 'حذف الجولة',
        content: 'سيتم حذف "${tour.title}" وجميع مشاهدها. هل أنت متأكد؟');
    if (!ok) return;
    setState(() => _loading = true);
    await context.read<PanoramaFirebaseService>().deleteTour(tour.id);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('جولات البانوراما'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('جولة جديدة'),
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTourScreen()),
          );
          if (added == true) _load();
        },
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tours.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _tours.length,
                    itemBuilder: (_, i) => _TourCard(
                      tour: _tours[i],
                      onTap: () => _openTour(_tours[i]),
                      onDelete: () => _delete(_tours[i]),
                    ),
                  ),
                ),
    );
  }

  void _openTour(PanoramaTour tour) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SceneEditorScreen(tour: tour),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.threesixty, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text('لا توجد جولات', style: TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              final added = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTourScreen()),
              );
              if (added == true) _load();
            },
            child: const Text('إنشاء أول جولة'),
          ),
        ],
      ),
    );
  }
}

class _TourCard extends StatelessWidget {
  final PanoramaTour tour;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _TourCard({required this.tour, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: SizedBox(
        height: 130,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(14)),
              child: Image.network(
                tour.image,
                width: 130,
                height: 130,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 130,
                  height: 130,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tour.title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(tour.titleEnglish,
                        style: const TextStyle(fontSize: 13, color: Colors.grey)),
                    const Spacer(),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('إدارة', style: TextStyle(fontSize: 12)),
                          onPressed: onTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.visibility, size: 16),
                          label: const Text('عرض', style: TextStyle(fontSize: 12)),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => PanoramaViewerScreen(tour: tour)),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kPrimary,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
