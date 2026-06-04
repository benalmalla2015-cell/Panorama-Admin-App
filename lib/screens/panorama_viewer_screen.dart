import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:panorama_viewer/panorama_viewer.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/models.dart';
import '../services/firebase_service.dart';
import '../services/laravel_api.dart';

class PanoramaViewerScreen extends StatefulWidget {
  final PanoramaTour tour;
  const PanoramaViewerScreen({super.key, required this.tour});

  @override
  State<PanoramaViewerScreen> createState() => _PanoramaViewerScreenState();
}

class _PanoramaViewerScreenState extends State<PanoramaViewerScreen> {
  bool _loading = true;
  List<PanoramaScene> _scenes = [];
  int _currentIdx = 0;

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

  PanoramaScene get _currentScene =>
      _scenes.isEmpty ? PanoramaScene(id: '', image: '', hotspots: []) : _scenes[_currentIdx];

  void _handleHotspotTap(PanoramaHotspot hotspot) async {
    if (hotspot.action == HotspotAction.navigate && hotspot.targetSceneId != null) {
      final idx = _scenes.indexWhere((s) => s.id == hotspot.targetSceneId);
      if (idx != -1) {
        setState(() => _currentIdx = idx);
      }
    } else if (hotspot.action == HotspotAction.product && hotspot.productId != null) {
      await _showProductBottomSheet(hotspot);
    }
  }

  Future<void> _showProductBottomSheet(PanoramaHotspot hotspot) async {
    final api = context.read<LaravelApi>();
    final product = await api.getProduct(hotspot.productId!);
    
    if (!mounted || product == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductBottomSheet(product: product),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.tour.title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _scenes.isEmpty
              ? _buildEmpty()
              : Stack(
                  children: [
                    PanoramaViewer(
                      key: ValueKey(_currentScene.id),
                      animSpeed: 0.0,
                      hotspots: _currentScene.hotspots.map((h) {
                        return Hotspot(
                          latitude: h.latitude,
                          longitude: h.longitude,
                          width: 60,
                          height: 60,
                          widget: GestureDetector(
                            onTap: () => _handleHotspotTap(h),
                            child: Container(
                              decoration: BoxDecoration(
                                color: h.action == HotspotAction.product
                                    ? kPrimary.withValues(alpha: 0.9)
                                    : Colors.white.withValues(alpha: 0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  h.action == HotspotAction.product
                                      ? Icons.shopping_bag
                                      : Icons.arrow_forward,
                                  color: h.action == HotspotAction.product
                                      ? Colors.white
                                      : kPrimary,
                                  size: 28,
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
                            child: Icon(
                              Icons.broken_image,
                              color: Colors.white54,
                              size: 48,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Scene navigation indicator
                    if (_scenes.length > 1)
                      Positioned(
                        bottom: 20,
                        left: 20,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.threesixty, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'المشهد ${_currentIdx + 1} من ${_scenes.length}',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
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
        ],
      ),
    );
  }
}

class ProductBottomSheet extends StatelessWidget {
  final Map<String, dynamic> product;
  const ProductBottomSheet({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final name = product['name']?.toString() ?? '';
    final price = product['price']?.toString() ?? '0';
    final image = product['image']?.toString() ?? '';
    final description = product['details']?.toString() ?? product['description']?.toString() ?? '';
    final hasDiscount = product['discount'] != null && product['discount'] > 0;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product image
                  if (image.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: image,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          height: 200,
                          color: Colors.grey.shade200,
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          height: 200,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image, size: 48),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  // Product name
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Price
                  Row(
                    children: [
                      Text(
                        '$price ر.س',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: kPrimary,
                        ),
                      ),
                      if (hasDiscount) ...[
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'خصم',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Description
                  if (description.isNotEmpty)
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),
                  const SizedBox(height: 24),
                  // Coupon button if has discount
                  if (hasDiscount)
                    OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ كود القسيمة')),
                        );
                      },
                      icon: const Icon(Icons.local_offer),
                      label: const Text('نسخ كود القسيمة'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        side: BorderSide(color: kPrimary),
                      ),
                    ),
                  if (hasDiscount) const SizedBox(height: 12),
                  // Add to cart button
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تمت إضافة المنتج إلى السلة')),
                      );
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('إضافة إلى السلة'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Buy now button
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showCheckoutDialog(context);
                    },
                    icon: const Icon(Icons.flash_on),
                    label: const Text('الشراء الآن'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context) {
    final addressCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إتمام الطلب'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(
                  labelText: 'العنوان',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              const Text('طريقة الدفع', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('الدفع عند الاستلام'),
                leading: Radio<String>(
                  value: 'cod',
                  groupValue: 'cod',
                  onChanged: (_) {},
                ),
              ),
              ListTile(
                title: const Text('الدفع الإلكتروني'),
                leading: Radio<String>(
                  value: 'online',
                  groupValue: 'cod',
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 8),
                      Text('تم تأكيد الطلب'),
                    ],
                  ),
                  content: const Text('شكراً لك! سيتم التواصل معك قريباً.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('العودة للجولة'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('تأكيد الطلب'),
          ),
        ],
      ),
    );
  }
}
