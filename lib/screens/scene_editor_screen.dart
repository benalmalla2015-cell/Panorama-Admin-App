import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:panorama_viewer/panorama_viewer.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/models.dart';
import '../services/firebase_service.dart';
import '../services/laravel_api.dart';
import '../widgets/delete_confirm_dialog.dart';

class SceneEditorScreen extends StatefulWidget {
  final PanoramaTour tour;
  const SceneEditorScreen({super.key, required this.tour});

  @override
  State<SceneEditorScreen> createState() => _SceneEditorScreenState();
}

class _SceneEditorScreenState extends State<SceneEditorScreen> {
  bool _loading = true;
  List<PanoramaScene> _scenes = [];
  int _currentIdx = 0;

  static const List<String> seededPanoramas = [
    'https://images.unsplash.com/photo-1554080353-a576cf803bda?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1441986300917-64674bd600d8?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1556761175-5973dc0f32e7?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1565514020176-03c9d6e4b7d4?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=1200&q=80',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final svc = context.read<PanoramaFirebaseService>();
    final scenes = await svc.getScenes(widget.tour.id);
    setState(() {
      _scenes = scenes;
      _loading = false;
    });
  }

  Future<void> _addScene() async {
    final urlCtrl = TextEditingController();
    String? selectedUrl;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDlg) => AlertDialog(
          title: const Text('إضافة مشهد جديد'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: urlCtrl,
                    decoration: const InputDecoration(
                      labelText: 'رابط صورة البانوراما',
                      hintText: 'https://example.com/panorama.jpg',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'اختر صورة بانوراما جاهزة للتجربة السريعة:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1.5,
                    ),
                    itemCount: seededPanoramas.length,
                    itemBuilder: (_, index) {
                      final url = seededPanoramas[index];
                      final isSelected = selectedUrl == url;
                      return InkWell(
                        onTap: () {
                          setStateDlg(() {
                            selectedUrl = url;
                            urlCtrl.text = url;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected ? kPrimary : Colors.grey.shade300,
                              width: isSelected ? 3 : 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              loadingBuilder: (_, child, progress) =>
                                  progress == null ? child : const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.broken_image, size: 24),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                final url = urlCtrl.text.trim();
                if (url.isEmpty) return;
                Navigator.pop(ctx);
                final svc = context.read<PanoramaFirebaseService>();
                await svc.addScene(widget.tour.id, url);
                _load();
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteScene(PanoramaScene s) async {
    final ok = await showDeleteConfirm(context,
        title: 'حذف المشهد', content: 'هل تريد حذف هذا المشهد وجميع نقاطه؟');
    if (!ok) return;
    setState(() => _loading = true);
    await context.read<PanoramaFirebaseService>().deleteScene(widget.tour.id, s.id);
    if (_currentIdx >= _scenes.length - 1) {
      _currentIdx = 0;
    }
    _load();
  }

  PanoramaScene get _currentScene =>
      _scenes.isEmpty ? PanoramaScene(id: '', image: '', hotspots: []) : _scenes[_currentIdx];

  void _addHotspot(HotspotAction action) {
    _showHotspotDialog(action, lat: 0, lon: 0);
  }

  void _editHotspot(PanoramaHotspot h, int idx) {
    _showHotspotDialog(h.action, lat: h.latitude, lon: h.longitude, existing: h, idx: idx);
  }

  Future<void> _showHotspotDialog(HotspotAction action,
      {required double lat, required double lon, PanoramaHotspot? existing, int? idx}) async {
    final latCtrl = TextEditingController(text: lat.toStringAsFixed(2));
    final lonCtrl = TextEditingController(text: lon.toStringAsFixed(2));
    String? targetId;
    int? productId;
    String? productName;

    if (existing != null) {
      targetId = existing.targetSceneId;
      productId = existing.productId;
      productName = existing.productName;
    }

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDlg) => AlertDialog(
          title: Text(action == HotspotAction.product ? 'إضافة منتج' : 'نقطة انتقال'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: latCtrl,
                      keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                      decoration: const InputDecoration(labelText: 'Latitude', isDense: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: lonCtrl,
                      keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                      decoration: const InputDecoration(labelText: 'Longitude', isDense: true),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.center_focus_strong, size: 18),
                    label: const Text('استخدم مركز الشاشة الحالي (0, 0)',
                        style: TextStyle(fontSize: 13)),
                    onPressed: () {
                      latCtrl.text = '0';
                      lonCtrl.text = '0';
                    },
                  ),
                ),
                const SizedBox(height: 8),
                if (action == HotspotAction.navigate) ...[
                  DropdownButtonFormField<String>(
                    hint: const Text('المشهد الهدف'),
                    initialValue: targetId,
                    items: _scenes
                        .where((s) => s.id != _currentScene.id)
                        .map((s) => DropdownMenuItem(value: s.id, child: Text('مشهد ${s.id.substring(0, s.id.length > 6 ? 6 : s.id.length)}')))
                        .toList(),
                    onChanged: (v) => setStateDlg(() => targetId = v),
                  ),
                ] else ...[
                  ListTile(
                    tileColor: Colors.grey.shade100,
                    title: Text(productName ?? 'اختر منتجاً'),
                    trailing: const Icon(Icons.search),
                    onTap: () async {
                      final result = await _pickProduct(ctx);
                      if (result != null) {
                        setStateDlg(() {
                          productId = int.tryParse(result['id'].toString());
                          productName = result['name']?.toString();
                        });
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
          actions: [
            if (idx != null)
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _deleteHotspot(idx);
                },
                child: const Text('حذف', style: TextStyle(color: Colors.red)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final latitude = double.tryParse(latCtrl.text) ?? 0;
                final longitude = double.tryParse(lonCtrl.text) ?? 0;
                PanoramaHotspot h;
                if (action == HotspotAction.navigate) {
                  h = PanoramaHotspot(
                    action: HotspotAction.navigate,
                    latitude: latitude,
                    longitude: longitude,
                    targetSceneId: targetId,
                  );
                } else {
                  h = PanoramaHotspot(
                    action: HotspotAction.product,
                    latitude: latitude,
                    longitude: longitude,
                    productId: productId,
                    productName: productName,
                  );
                }
                Navigator.pop(ctx);
                _saveHotspot(h, idx: idx);
              },
              child: Text(idx == null ? 'إضافة' : 'حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<String, dynamic>?> _pickProduct(BuildContext context) async {
    return await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ProductPickerSheet(),
    );
  }

  Future<void> _saveHotspot(PanoramaHotspot h, {int? idx}) async {
    final scene = _currentScene;
    final hotspots = [...scene.hotspots];
    if (idx != null) {
      hotspots[idx] = h;
    } else {
      hotspots.add(h);
    }
    await context.read<PanoramaFirebaseService>().updateHotspots(
      widget.tour.id, scene.id, hotspots,
    );
    _load();
  }

  Future<void> _deleteHotspot(int idx) async {
    final scene = _currentScene;
    final hotspots = [...scene.hotspots]..removeAt(idx);
    await context.read<PanoramaFirebaseService>().updateHotspots(
      widget.tour.id, scene.id, hotspots,
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.tour.title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _scenes.isEmpty
              ? _buildEmpty()
              : Column(
                  children: [
                    // Panorama viewer
                    Expanded(
                      child: Stack(
                        children: [
                          PanoramaViewer(
                            key: ValueKey(_currentScene.id),
                            animSpeed: 0.0,
                            sensorControl: SensorControl.none,
                            hotspots: _currentScene.hotspots.map((h) {
                              return Hotspot(
                                latitude: h.latitude,
                                longitude: h.longitude,
                                width: 50,
                                height: 50,
                                widget: GestureDetector(
                                  onTap: () => _editHotspot(h, _currentScene.hotspots.indexOf(h)),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: h.action == HotspotAction.product
                                          ? kPrimary.withValues(alpha: 0.92)
                                          : Colors.white.withValues(alpha: 0.92),
                                      shape: BoxShape.circle,
                                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 6)],
                                    ),
                                    child: Center(
                                      child: Icon(
                                        h.action == HotspotAction.product ? Icons.shopping_bag : Icons.arrow_forward,
                                        color: h.action == HotspotAction.product ? Colors.white : kPrimary,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                            child: Image.network(
                              _currentScene.image,
                              fit: BoxFit.cover,
                              loadingBuilder: (_, child, progress) => progress == null
                                  ? child
                                  : const Center(child: CircularProgressIndicator()),
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade800,
                                child: const Center(
                                  child: Icon(Icons.broken_image, color: Colors.white54, size: 48),
                                ),
                              ),
                            ),
                          ),
                          // Top toolbar
                          SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Wrap(
                                spacing: 8,
                                children: [
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.add_location_alt),
                                    label: const Text('انتقال'),
                                    onPressed: () => _addHotspot(HotspotAction.navigate),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: kPrimary,
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.add_shopping_cart),
                                    label: const Text('منتج'),
                                    onPressed: () => _addHotspot(HotspotAction.product),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: kPrimary,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Bottom panel: scenes + hotspots list
                    Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8)],
                      ),
                      child: Column(
                        children: [
                          // Scene thumbnails
                          SizedBox(
                            height: 80,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.all(8),
                              itemCount: _scenes.length + 1,
                              itemBuilder: (_, i) {
                                if (i == _scenes.length) {
                                  return InkWell(
                                    onTap: _addScene,
                                    child: Container(
                                      width: 80,
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: kPrimary),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Center(child: Icon(Icons.add, color: kPrimary)),
                                    ),
                                  );
                                }
                                final s = _scenes[i];
                                final selected = i == _currentIdx;
                                return InkWell(
                                  onTap: () => setState(() => _currentIdx = i),
                                  onLongPress: () => _deleteScene(s),
                                  child: Container(
                                    width: 80,
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: selected ? kPrimary : Colors.grey.shade300,
                                        width: selected ? 3 : 1,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      image: DecorationImage(
                                        image: CachedNetworkImageProvider(s.image),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    child: selected
                                        ? Container(
                                            decoration: BoxDecoration(
                                              color: kPrimary.withValues(alpha: 0.3),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Center(
                                                child: Icon(Icons.check_circle, color: Colors.white)),
                                          )
                                        : null,
                                  ),
                                );
                              },
                            ),
                          ),
                          const Divider(height: 1),
                          // Hotspots list
                          Expanded(
                            child: _currentScene.hotspots.isEmpty
                                ? const Center(
                                    child: Text('لا توجد نقاط. استخدم الأزرار أعلاه.',
                                        style: TextStyle(color: Colors.grey)))
                                : ListView.separated(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    itemCount: _currentScene.hotspots.length,
                                    separatorBuilder: (_, __) => const Divider(height: 1),
                                    itemBuilder: (_, i) {
                                      final h = _currentScene.hotspots[i];
                                      return ListTile(
                                        dense: true,
                                        leading: Icon(
                                          h.action == HotspotAction.product
                                              ? Icons.shopping_bag
                                              : Icons.arrow_forward,
                                          color: h.action == HotspotAction.product ? kPrimary : Colors.blue,
                                        ),
                                        title: Text(
                                          h.action == HotspotAction.product
                                              ? (h.productName ?? 'منتج #${h.productId}')
                                              : 'انتقال → ${h.targetSceneId?.substring(0, 6)}...',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        subtitle: Text('lat: ${h.latitude.toStringAsFixed(1)}  lon: ${h.longitude.toStringAsFixed(1)}'),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit, size: 20),
                                              onPressed: () => _editHotspot(h, i),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                              onPressed: () => _deleteHotspot(i),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
          const Text('لا توجد مشاهد في هذه الجولة', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.add_photo_alternate),
            label: const Text('إضافة مشهد'),
            onPressed: _addScene,
          ),
        ],
      ),
    );
  }
}

class _ProductPickerSheet extends StatefulWidget {
  const _ProductPickerSheet();
  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  final _ctrl = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _loading = false;
  Timer? _debounce;

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) {
      if (mounted) setState(() => _results = []);
      return;
    }
    setState(() => _loading = true);
    try {
      final api = context.read<LaravelApi>();
      _results = await api.searchProducts(q);
      print('Search completed with ${_results.length} results');
      if (_results.isEmpty) {
        print('No results found for query: $q');
      }
    } catch (e) {
      print('Search error in UI: $e');
      _results = [];
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) {
      _debounce?.cancel();
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _search(value);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                hintText: 'بحث عن منتج...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _search(_ctrl.text),
                ),
              ),
              onChanged: _onSearchChanged,
              onSubmitted: _search,
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          Expanded(
            child: _results.isEmpty && !_loading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          _ctrl.text.isEmpty ? 'أدخل كلمة للبحث' : 'لا توجد نتائج',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final p = _results[i];
                      return ListTile(
                        title: Text(p['name']?.toString() ?? ''),
                        subtitle: Text('ID: ${p['id']}'),
                        onTap: () => Navigator.pop(context, p),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
