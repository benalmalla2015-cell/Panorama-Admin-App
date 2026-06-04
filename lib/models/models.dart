enum HotspotAction { navigate, product }

class PanoramaHotspot {
  final HotspotAction action;
  final double latitude;
  final double longitude;
  final String? targetSceneId;
  final int? productId;
  final String? productName;

  PanoramaHotspot({
    required this.action,
    required this.latitude,
    required this.longitude,
    this.targetSceneId,
    this.productId,
    this.productName,
  });

  factory PanoramaHotspot.fromMap(Map<String, dynamic> m) {
    return PanoramaHotspot(
      action: (m['action']?.toString() ?? 'navigate') == 'product'
          ? HotspotAction.product
          : HotspotAction.navigate,
      latitude: (m['latitude'] ?? 0).toDouble(),
      longitude: (m['longitude'] ?? 0).toDouble(),
      targetSceneId: m['target']?.toString(),
      productId:
          m['productId'] != null ? int.tryParse(m['productId'].toString()) : null,
      productName: m['productName']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'action': action == HotspotAction.product ? 'product' : 'navigate',
        'latitude': latitude,
        'longitude': longitude,
        if (action == HotspotAction.navigate && targetSceneId != null)
          'target': targetSceneId,
        if (action == HotspotAction.product && productId != null)
          'productId': productId,
        if (action == HotspotAction.product && productName != null)
          'productName': productName,
      };
}

class PanoramaScene {
  final String id;
  final String image;
  final List<PanoramaHotspot> hotspots;

  PanoramaScene({required this.id, required this.image, required this.hotspots});

  factory PanoramaScene.fromMap(String id, Map<String, dynamic> m) {
    final raw = (m['hotspots'] as List?) ?? const [];
    return PanoramaScene(
      id: id,
      image: (m['image'] ?? '').toString(),
      hotspots: raw
          .whereType<Map>()
          .map((e) => PanoramaHotspot.fromMap(e.cast<String, dynamic>()))
          .toList(),
    );
  }
}

class PanoramaTour {
  final String id;
  final String title;
  final String titleEnglish;
  final String image;
  final String? blur;

  PanoramaTour({
    required this.id,
    required this.title,
    required this.titleEnglish,
    required this.image,
    this.blur,
  });

  factory PanoramaTour.fromMap(String id, Map<String, dynamic> m) {
    return PanoramaTour(
      id: id,
      title: (m['title'] ?? '').toString(),
      titleEnglish: (m['titleEnglish'] ?? '').toString(),
      image: (m['image'] ?? '').toString(),
      blur: m['blur']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'titleEnglish': titleEnglish,
        'image': image,
        if (blur != null) 'blur': blur,
        'id': id,
      };
}
