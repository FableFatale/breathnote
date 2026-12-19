import 'package:flutter/services.dart';

enum ShareStatus { success, cancelled, failure }

enum ShareErrorCode {
  invalidPayload('invalid_payload'),
  shareError('share_error'),
  pluginMissing('plugin_missing');

  const ShareErrorCode(this.wireCode);

  final String wireCode;

  static ShareErrorCode fromPlatformCode(String code) {
    return switch (code) {
      'invalid_image' || 'invalid_file' => ShareErrorCode.invalidPayload,
      'plugin_missing' => ShareErrorCode.pluginMissing,
      _ => ShareErrorCode.shareError,
    };
  }
}

class ShareResult {
  const ShareResult.success()
    : status = ShareStatus.success,
      errorCode = null,
      message = null;

  const ShareResult.cancelled()
    : status = ShareStatus.cancelled,
      errorCode = null,
      message = null;

  const ShareResult.failure(
    ShareErrorCode this.errorCode, {
    this.message,
  }) : status = ShareStatus.failure;

  final ShareStatus status;
  final ShareErrorCode? errorCode;
  final String? message;

  bool get isSuccess => status == ShareStatus.success;
  bool get isCancelled => status == ShareStatus.cancelled;
  bool get isFailure => status == ShareStatus.failure;
}

class ShareService {
  const ShareService();

  static const _channel = MethodChannel('app.breathnote/share');

  Future<ShareResult> sharePngImage({
    required Uint8List bytes,
    required String fileName,
    String? text,
    String? subject,
  }) async {
    if (bytes.isEmpty) {
      return const ShareResult.failure(ShareErrorCode.invalidPayload);
    }
    try {
      final shared = await _channel.invokeMethod<bool>('shareImage', {
        'bytes': bytes,
        'fileName': fileName,
        'text': ?text,
        'subject': ?subject,
      });
      return shared == true
          ? const ShareResult.success()
          : const ShareResult.cancelled();
    } on MissingPluginException {
      return const ShareResult.failure(ShareErrorCode.pluginMissing);
    } on PlatformException catch (error) {
      return ShareResult.failure(
        ShareErrorCode.fromPlatformCode(error.code),
        message: error.message,
      );
    }
  }

  Future<ShareResult> shareJsonBackup({
    required String content,
    required String fileName,
    String? subject,
  }) async {
    if (content.isEmpty) {
      return const ShareResult.failure(ShareErrorCode.invalidPayload);
    }
    try {
      final shared = await _channel.invokeMethod<bool>('shareTextFile', {
        'content': content,
        'fileName': fileName,
        'mimeType': 'application/json',
        'subject': ?subject,
      });
      return shared == true
          ? const ShareResult.success()
          : const ShareResult.cancelled();
    } on MissingPluginException {
      return const ShareResult.failure(ShareErrorCode.pluginMissing);
    } on PlatformException catch (error) {
      return ShareResult.failure(
        ShareErrorCode.fromPlatformCode(error.code),
        message: error.message,
      );
    }
  }
}
