import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class MediaStoreSaveResult {
  final String uri;
  final String displayPath;

  const MediaStoreSaveResult({
    required this.uri,
    required this.displayPath,
  });
}

/// Persists media attachments and exported CSV files to Android Scoped Storage
/// (`Downloads/RemoteWardFeedback/...`) via a native MediaStore MethodChannel.
class MediaStoreService {
  static const MethodChannel _channel =
      MethodChannel('com.remoteward.feedback/mediastore');

  Future<MediaStoreSaveResult> saveFileToDownloads({
    required String sourcePath,
    required String fileName,
    required String mimeType,
    required String subFolder,
  }) async {
    if (Platform.isAndroid) {
      try {
        final result = await _channel.invokeMapMethod<String, String>(
          'saveToDownloads',
          {
            'sourcePath': sourcePath,
            'fileName': fileName,
            'mimeType': mimeType,
            'subFolder': subFolder,
          },
        );
        if (result != null && result['uri'] != null) {
          return MediaStoreSaveResult(
            uri: result['uri']!,
            displayPath:
                result['displayPath'] ?? 'Downloads/RemoteWardFeedback/$subFolder/$fileName',
          );
        }
      } on PlatformException catch (e) {
        throw Exception('Scoped storage save failed: ${e.message}');
      }
    }

    // Non-Android fallback (e.g. desktop / test environments)
    final docsDir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(
      p.join(docsDir.path, 'RemoteWardFeedback', subFolder),
    );
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    final targetFile = File(p.join(targetDir.path, fileName));
    await File(sourcePath).copy(targetFile.path);
    return MediaStoreSaveResult(
      uri: targetFile.uri.toString(),
      displayPath: targetFile.path,
    );
  }
}
