import 'package:flutter/services.dart';

class NativeChannelService {
  static const MethodChannel _exampleChannel = MethodChannel('com.example.channel/native');
  static const MethodChannel _firestoreChannel = MethodChannel('com.example/firestore');

  /// Method to fetch a value from the native side
  static Future<String> getNativeValue() async {
    try {
      final String result = await _exampleChannel.invokeMethod('getNativeValue');
      return result;
    } catch (e) {
      return 'Failed to get native value: $e';
    }
  }

  static Future<void> writeToFirestore(String collection, Map<String, dynamic> data) async {
    try {
      await _firestoreChannel.invokeMethod('writeToFirestore', {
        'collection': collection,
        'data': data,
      });
    } on PlatformException catch (e) {
      throw Exception("Failed to write to Firestore: ${e.message}");
    }
  }

  // Method to update a Firestore document
  static Future<void> updateDocument(
      String collection, String documentId, Map<String, dynamic> data) async {
    try {
      await _firestoreChannel.invokeMethod('updateDocument', {
        'collection': collection,
        'documentId': documentId,
        'data': data,
      });
    } on PlatformException catch (e) {
      throw Exception("Failed to update Firestore document: ${e.message}");
    }
  }
}
