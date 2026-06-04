import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/models.dart';

class PanoramaFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDRR7LqYv8x4oO5tSkXDS24H_mAYJaWYo8',
    appId: '1:975439065475:android:39f4e43ce338f905a346b6',
    messagingSenderId: '975439065475',
    projectId: 'yanabieperfumes-cc2b2',
    storageBucket: 'yanabieperfumes-cc2b2.firebasestorage.app',
    authDomain: 'yanabieperfumes-cc2b2.firebaseapp.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDRR7LqYv8x4oO5tSkXDS24H_mAYJaWYo8',
    appId: '1:975439065475:ios:9903893d4e6a29a7a346b6',
    messagingSenderId: '975439065475',
    projectId: 'yanabieperfumes-cc2b2',
    storageBucket: 'yanabieperfumes-cc2b2.firebasestorage.app',
    iosBundleId: 'com.sixamtech.yanabie.panoramaAdminApp',
  );

  static FirebaseOptions get currentPlatform =>
      Platform.isIOS ? ios : android;
}

class PanoramaFirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _toursRef =>
      _firestore.collection('panorama');

  Future<List<PanoramaTour>> getTours() async {
    final s = await _toursRef.get();
    return s.docs.map((d) => PanoramaTour.fromMap(d.id, d.data())).toList();
  }

  Future<List<PanoramaScene>> getScenes(String tourId) async {
    final s = await _toursRef.doc(tourId).collection('panoramas').get();
    return s.docs.map((d) => PanoramaScene.fromMap(d.id, d.data())).toList();
  }

  Future<String> uploadImage(String path, File file) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);
      
      // Wait for upload to complete with snapshot events
      final snapshot = await uploadTask;
      
      // Verify upload succeeded
      if (snapshot.state == TaskState.success) {
        // Get download URL after successful upload
        final downloadUrl = await ref.getDownloadURL();
        print('Upload successful: $downloadUrl');
        return downloadUrl;
      } else if (snapshot.state == TaskState.error) {
        print('Upload failed with error');
        throw Exception('Upload failed with error');
      } else if (snapshot.state == TaskState.canceled) {
        print('Upload was canceled');
        throw Exception('Upload was canceled');
      } else {
        print('Upload failed: unexpected state ${snapshot.state}');
        throw Exception('Upload failed: unexpected state ${snapshot.state}');
      }
    } catch (e) {
      print('Upload exception: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<void> createTour(PanoramaTour tour) async {
    await _toursRef.doc(tour.id).set(tour.toMap());
  }

  Future<void> deleteTour(String tourId) async {
    final scenes = await _toursRef.doc(tourId).collection('panoramas').get();
    for (final d in scenes.docs) {
      await d.reference.delete();
    }
    await _toursRef.doc(tourId).delete();
  }

  Future<String?> addScene(String tourId, String image) async {
    final ref = await _toursRef.doc(tourId).collection('panoramas').add({
      'image': image,
      'hotspots': <Map<String, dynamic>>[],
    });
    return ref.id;
  }

  Future<void> deleteScene(String tourId, String sceneId) async {
    await _toursRef.doc(tourId).collection('panoramas').doc(sceneId).delete();
  }

  Future<void> updateHotspots(
      String tourId, String sceneId, List<PanoramaHotspot> hotspots) async {
    await _toursRef
        .doc(tourId)
        .collection('panoramas')
        .doc(sceneId)
        .update({'hotspots': hotspots.map((e) => e.toMap()).toList()});
  }
}
