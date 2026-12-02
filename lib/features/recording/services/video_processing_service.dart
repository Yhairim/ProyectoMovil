import 'dart:async';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_min_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/return_code.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:proyecto/features/events/models/event_model.dart';

typedef ProcessingProgress = void Function(double progress, int stage);

class VideoProcessingCancelled implements Exception {
  const VideoProcessingCancelled();
}

class VideoProcessingService {
  int? _activeSessionId;

  Future<File> process({
    required File source,
    required EventModel event,
    required ProcessingProgress onProgress,
  }) async {
    if (!await source.exists() || await source.length() == 0) {
      throw const FileSystemException('No se encontró el video grabado.');
    }

    final probeSession = await FFprobeKit.getMediaInformation(source.path);
    final information = probeSession.getMediaInformation();
    if (information == null) {
      throw const FormatException('No se pudo leer el video grabado.');
    }
    final videoStreams = information
        .getStreams()
        .where((stream) => stream.getType() == 'video')
        .toList();
    final videoStream = videoStreams.isEmpty ? null : videoStreams.first;
    final duration = double.tryParse(information.getDuration() ?? '');
    var width = videoStream?.getWidth() ?? 0;
    var height = videoStream?.getHeight() ?? 0;
    if (width <= 0 || height <= 0 || duration == null || duration <= 0) {
      throw const FormatException('El video grabado no se puede procesar.');
    }
    final rotation =
        videoStream?.getNumberProperty('rotation')?.round() ??
        int.tryParse(videoStream?.getStringProperty('rotate') ?? '') ??
        0;
    if (rotation.abs() == 90 || rotation.abs() == 270) {
      final oldWidth = width;
      width = height;
      height = oldWidth;
    }
    if (width.isOdd) width--;
    if (height.isOdd) height--;

    final documents = await getApplicationDocumentsDirectory();
    final outputDirectory = Directory(p.join(documents.path, 'edited_videos'));
    await outputDirectory.create(recursive: true);
    final output = File(
      p.join(
        outputDirectory.path,
        'crazyphoto_${DateTime.now().millisecondsSinceEpoch}.mp4',
      ),
    );

    final args = <String>['-y', '-i', source.path];
    final filters = <String>[];
    final hasOverlay = _assetConfigured(event.overlayPath);
    final hasMusic = _assetConfigured(event.musicPath);
    var nextInput = 1;

    if (hasOverlay) {
      final overlayPath = event.overlayPath!;
      _requireAsset(overlayPath, 'overlay');
      args.addAll(['-loop', '1', '-framerate', '30', '-i', overlayPath]);
      filters.add(
        '[0:v]fps=30,scale=$width:$height,setsar=1,format=yuv420p[base];'
        '[$nextInput:v]scale=$width:$height[overlay];'
        '[base][overlay]overlay=0:0:format=auto:shortest=1[vout]',
      );
      nextInput++;
    }

    if (hasMusic) {
      final musicPath = event.musicPath!;
      _requireAsset(musicPath, 'música');
      args.addAll(['-stream_loop', '-1', '-i', musicPath]);
      filters.add(
        '[$nextInput:a]atrim=duration=${_number(duration)},'
        'asetpts=PTS-STARTPTS,volume=0.85,'
        'afade=t=out:st=${_number((duration - 1.5).clamp(0, duration))}:'
        'd=${_number(duration < 1.5 ? duration : 1.5)}[aout]',
      );
    }

    if (filters.isNotEmpty) {
      args.addAll(['-filter_complex', filters.join(';')]);
    }
    args.addAll(['-map', hasOverlay ? '[vout]' : '0:v:0']);
    if (hasMusic) {
      args.addAll([
        '-map',
        '[aout]',
        '-c:a',
        'aac',
        '-b:a',
        '192k',
        '-shortest',
      ]);
    } else {
      args.addAll(['-map', '0:a?', '-c:a', 'aac', '-b:a', '192k']);
    }
    args.addAll([
      '-c:v',
      'libx264',
      '-preset',
      'ultrafast',
      '-crf',
      '22',
      '-pix_fmt',
      'yuv420p',
      '-movflags',
      '+faststart',
      '-t',
      _number(duration),
      output.path,
    ]);

    final completed = Completer<void>();
    final logLines = <String>[];
    onProgress(0, 1);
    final session = await FFmpegKit.executeWithArgumentsAsync(
      args,
      (finishedSession) async {
        final code = await finishedSession.getReturnCode();
        if (completed.isCompleted) return;
        if (ReturnCode.isSuccess(code)) {
          completed.complete();
        } else if (ReturnCode.isCancel(code)) {
          completed.completeError(const VideoProcessingCancelled());
        } else {
          final details = logLines.isEmpty
              ? await finishedSession.getAllLogsAsString()
              : logLines.join('\n');
          completed.completeError(
            StateError('FFmpeg no pudo terminar el video. $details'),
          );
        }
      },
      (log) {
        final message = log.getMessage().trim();
        if (message.isNotEmpty) logLines.add(message);
      },
      (statistics) {
        final ratio = statistics.getTime() / (duration * 1000);
        final progress = ratio.clamp(0.0, 0.99).toDouble();
        final stage = progress < 0.34 ? 1 : progress < 0.68 ? 2 : 3;
        onProgress(progress, stage);
      },
    );
    _activeSessionId = session.getSessionId();
    try {
      await completed.future;
      if (!await output.exists() || await output.length() == 0) {
        throw const FileSystemException('FFmpeg no generó el video final.');
      }
      onProgress(1, 3);
      return output;
    } catch (_) {
      if (await output.exists()) await output.delete();
      rethrow;
    } finally {
      _activeSessionId = null;
    }
  }

  Future<void> cancel() async {
    final sessionId = _activeSessionId;
    if (sessionId != null) await FFmpegKit.cancel(sessionId);
  }

  static bool _assetConfigured(String? path) => path != null && path.isNotEmpty;

  static void _requireAsset(String path, String label) {
    if (!File(path).existsSync()) {
      throw FileSystemException('No se encontró el archivo de $label.', path);
    }
  }

  static String _number(num value) =>
      value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
}
