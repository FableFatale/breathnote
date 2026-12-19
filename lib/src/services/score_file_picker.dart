import 'dart:convert';

import 'package:flutter/services.dart';

class PickedScoreFile {
  const PickedScoreFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  bool get isMidi {
    final lower = name.toLowerCase();
    return lower.endsWith('.mid') || lower.endsWith('.midi');
  }

  bool get isMusicXml {
    final lower = name.toLowerCase();
    return lower.endsWith('.xml') || lower.endsWith('.musicxml');
  }
}

enum FilePickStatus { success, cancelled, failure }

enum FilePickErrorCode {
  filePickerActive('file_picker_active'),
  filePickerUnavailable('file_picker_unavailable'),
  fileReadError('file_read_error'),
  pluginMissing('plugin_missing');

  const FilePickErrorCode(this.wireCode);

  final String wireCode;

  static FilePickErrorCode fromPlatformCode(String code) {
    return switch (code) {
      'file_picker_active' => FilePickErrorCode.filePickerActive,
      'file_picker_unavailable' => FilePickErrorCode.filePickerUnavailable,
      'file_read_error' => FilePickErrorCode.fileReadError,
      'plugin_missing' => FilePickErrorCode.pluginMissing,
      _ => FilePickErrorCode.fileReadError,
    };
  }
}

class FilePickResult<T> {
  const FilePickResult.success(T this.data)
    : status = FilePickStatus.success,
      errorCode = null,
      message = null;

  const FilePickResult.cancelled()
    : status = FilePickStatus.cancelled,
      data = null,
      errorCode = null,
      message = null;

  const FilePickResult.failure(
    FilePickErrorCode this.errorCode, {
    this.message,
  }) : status = FilePickStatus.failure,
       data = null;

  final FilePickStatus status;
  final T? data;
  final FilePickErrorCode? errorCode;
  final String? message;

  bool get isSuccess => status == FilePickStatus.success && data != null;
  bool get isCancelled => status == FilePickStatus.cancelled;
  bool get isFailure => status == FilePickStatus.failure;

  bool get isFileTooLarge {
    final msg = message?.toLowerCase() ?? '';
    return errorCode == FilePickErrorCode.fileReadError &&
        (msg.contains('2mb') || msg.contains('2 mb') || msg.contains('limit'));
  }
}

/// 通过 Android / iOS 原生系统文件选择器选取本地 MIDI / MusicXML / JSON 文件（零第三方依赖）。
class ScoreFilePickerService {
  const ScoreFilePickerService();

  static const _channel = MethodChannel('app.breathnote/file_picker');

  Future<FilePickResult<PickedScoreFile>> pickScoreFile() async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(
        'pickScoreFile',
      );
      if (raw == null) return const FilePickResult.cancelled();
      final name = raw['name'] as String? ?? 'imported.mid';
      final bytes = raw['bytes'];
      if (bytes is! Uint8List || bytes.isEmpty) {
        return const FilePickResult.failure(
          FilePickErrorCode.fileReadError,
          message: 'Selected file is empty.',
        );
      }
      return FilePickResult.success(PickedScoreFile(name: name, bytes: bytes));
    } on MissingPluginException {
      return const FilePickResult.failure(FilePickErrorCode.pluginMissing);
    } on PlatformException catch (error) {
      return FilePickResult.failure(
        FilePickErrorCode.fromPlatformCode(error.code),
        message: error.message,
      );
    }
  }

  Future<FilePickResult<String>> pickJsonBackupFile() async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>(
        'pickJsonFile',
      );
      if (raw == null) return const FilePickResult.cancelled();
      final bytes = raw['bytes'];
      if (bytes is! Uint8List || bytes.isEmpty) {
        return const FilePickResult.failure(
          FilePickErrorCode.fileReadError,
          message: 'Selected file is empty.',
        );
      }
      return FilePickResult.success(utf8.decode(bytes, allowMalformed: false));
    } on MissingPluginException {
      return const FilePickResult.failure(FilePickErrorCode.pluginMissing);
    } on PlatformException catch (error) {
      return FilePickResult.failure(
        FilePickErrorCode.fromPlatformCode(error.code),
        message: error.message,
      );
    } on FormatException {
      rethrow;
    }
  }
}
