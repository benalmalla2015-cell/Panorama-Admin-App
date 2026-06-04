import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'lib/services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: PanoramaFirebaseOptions.currentPlatform,
  );
  
  final firestore = FirebaseFirestore.instance;
  
  // Create test tour
  final tourRef = await firestore.collection('panorama').add({
    'title': 'متجر تجريبي',
    'titleEnglish': 'Test Store',
    'image': 'https://images.unsplash.com/photo-1554080353-a576cf803bda',
  });
  
  final tourId = tourRef.id;
  print('Created tour: $tourId');
  
  // Add scene 1
  final scene1Ref = await firestore
      .collection('panorama')
      .doc(tourId)
      .collection('panoramas')
      .add({
    'image': 'https://images.unsplash.com/photo-1554080353-a576cf803bda',
    'hotspots': [
      {
        'action': 'navigate',
        'latitude': 0.0,
        'longitude': 0.0,
        'target': '', // Will be updated after scene 2 is created
      },
      {
        'action': 'product',
        'latitude': 10.0,
        'longitude': 20.0,
        'productId': 1,
        'productName': 'عطر تجريبي 1',
      },
      {
        'action': 'product',
        'latitude': -10.0,
        'longitude': -20.0,
        'productId': 2,
        'productName': 'عطر تجريبي 2',
      },
    ],
  });
  
  final scene1Id = scene1Ref.id;
  print('Created scene 1: $scene1Id');
  
  // Add scene 2
  final scene2Ref = await firestore
      .collection('panorama')
      .doc(tourId)
      .collection('panoramas')
      .add({
    'image': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8',
    'hotspots': [
      {
        'action': 'navigate',
        'latitude': 0.0,
        'longitude': 0.0,
        'target': scene1Id,
      },
    ],
  });
  
  final scene2Id = scene2Ref.id;
  print('Created scene 2: $scene2Id');
  
  // Update scene 1 navigation target
  await firestore
      .collection('panorama')
      .doc(tourId)
      .collection('panoramas')
      .doc(scene1Id)
      .update({
    'hotspots': [
      {
        'action': 'navigate',
        'latitude': 0.0,
        'longitude': 0.0,
        'target': scene2Id,
      },
      {
        'action': 'product',
        'latitude': 10.0,
        'longitude': 20.0,
        'productId': 1,
        'productName': 'عطر تجريبي 1',
      },
      {
        'action': 'product',
        'latitude': -10.0,
        'longitude': -20.0,
        'productId': 2,
        'productName': 'عطر تجريبي 2',
      },
    ],
  });
  
  print('Test data added successfully!');
  print('Tour ID: $tourId');
  print('Scene 1 ID: $scene1Id');
  print('Scene 2 ID: $scene2Id');
}
