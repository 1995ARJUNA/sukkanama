// GENERATED FILE - DO NOT MODIFY BY HAND
// ignore_for_file: prefer_const_constructors, constant_identifier_names

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for initializing Firebase.
///
/// For now this file contains Android options produced from the JSON you
/// provided. If you need multi-platform options (iOS, web, macOS, etc.)
/// run the FlutterFire CLI (`flutterfire configure`) to generate a full
/// `firebase_options.dart` for all platforms.

class DefaultFirebaseOptions {
  static FirebaseOptions get android {
    return const FirebaseOptions(
      apiKey: 'AIzaSyCDuoOjIYoQq8A6pVVe4LlaCvQKYrZNemo',
      appId: '1:492173817578:android:40b844a76ccf8af4a28993',
      messagingSenderId: '492173817578',
      projectId: 'studio-2495714306-79322',
      storageBucket: 'studio-2495714306-79322.firebasestorage.app',
    );
  }

  /// Return the correct [FirebaseOptions] for the current platform.
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions for web are not configured.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions for this platform are not configured.',
        );
    }
  }
}
