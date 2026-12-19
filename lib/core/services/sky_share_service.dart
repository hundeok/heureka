import 'package:flutter/services.dart';

/// Bridge to the native share sheet for HEUREKA's Shareable Sky Poster Cards.
/// Returns `true` when the native share sheet presented the image, or `false`
/// when callers should fall back cleanly to clipboard copy.
class SkyShareService {
  const SkyShareService({
    this.shareChannel = const MethodChannel('com.heureka/share'),
  });

  final MethodChannel shareChannel;

  Future<bool> sharePosterImage({
    required Uint8List pngBytes,
    required String fileName,
    required String caption,
  }) async {
    try {
      final result = await shareChannel.invokeMethod<bool>(
        'shareImage',
        <String, Object>{
          'bytes': pngBytes,
          'fileName': fileName,
          'text': caption,
        },
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
