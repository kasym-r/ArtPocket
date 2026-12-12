import 'dart:typed_data';

import 'package:artpocket/data/models/artwork.dart';
import 'package:dio/dio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

const _channelId = 'artwork_of_the_day';
const _title = 'Artwork of the day';
const _icon = 'ic_notification';
const _imageWidth = 600;

/// The same id every day, so a new notification replaces the old one.
const _notificationId = 1;

/// Shows notifications. Tests replace it with a fake.
abstract interface class NotificationService {
  /// Must be called once before the other methods.
  Future<void> initialize();

  /// Asks for the permission that Android 13+ requires. True: allowed.
  Future<bool> requestPermission();

  /// Shows the artwork of the day.
  Future<void> showArtwork(Artwork artwork);
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService(this._dio);

  final Dio _dio;
  final _plugin = FlutterLocalNotificationsPlugin();

  @override
  Future<void> initialize() => _plugin.initialize(
    const InitializationSettings(android: AndroidInitializationSettings(_icon)),
  );

  @override
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> showArtwork(Artwork artwork) async {
    final text = artwork.artistName.isEmpty
        ? artwork.title
        : '${artwork.title} by ${artwork.artistName}';
    final image = await _downloadImage(artwork);
    await _plugin.show(
      _notificationId,
      _title,
      text,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _title,
          styleInformation: image == null
              ? BigTextStyleInformation(text)
              : BigPictureStyleInformation(image, summaryText: text),
          largeIcon: image,
        ),
      ),
    );
  }

  /// Null if there is no image or it cannot be loaded: then the notification
  /// shows only text.
  Future<ByteArrayAndroidBitmap?> _downloadImage(Artwork artwork) async {
    final url = artwork.imageUrl(_imageWidth);
    if (url == null) return null;
    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      return bytes == null
          ? null
          : ByteArrayAndroidBitmap(Uint8List.fromList(bytes));
    } on DioException {
      return null;
    }
  }
}
