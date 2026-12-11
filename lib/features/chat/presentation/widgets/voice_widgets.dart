import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/features/chat/presentation/viewmodels/chat_view_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// A finished recording, ready to send.
class VoiceRecording {
  final Uint8List bytes;
  final Duration length;
  const VoiceRecording(this.bytes, this.length);
}

/// Thin wrapper around the `record` package: start, stop, cancel.
class VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  DateTime? _startedAt;
  String? _path;

  bool get isRecording => _startedAt != null;
  Duration get elapsed => _startedAt == null
      ? Duration.zero
      : DateTime.now().difference(_startedAt!);

  /// Asks for the microphone the first time. Returns false if refused.
  Future<bool> start() async {
    if (!await _recorder.hasPermission()) return false;
    final dir = await getTemporaryDirectory();
    _path =
        '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
    // Mono, low bit rate: about 4 KB per second, so a 60 second note
    // stays far below Firestore's 1 MB document limit.
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 32000,
        sampleRate: 22050,
        numChannels: 1,
      ),
      path: _path!,
    );
    _startedAt = DateTime.now();
    return true;
  }

  /// Stops and returns the audio, or null if it was too short or failed.
  Future<VoiceRecording?> stop() async {
    final length = elapsed;
    _startedAt = null;
    final path = await _recorder.stop() ?? _path;
    if (path == null) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    unawaited(file.delete().catchError((_) => file));
    if (length < const Duration(milliseconds: 800) || bytes.isEmpty) {
      return null;
    }
    return VoiceRecording(bytes, length);
  }

  Future<void> cancel() async {
    _startedAt = null;
    try {
      await _recorder.cancel();
    } catch (_) {}
  }

  void dispose() {
    _recorder.dispose();
  }
}

/// The strip shown in place of the text field while recording.
class RecordingStrip extends StatelessWidget {
  final Duration elapsed;
  const RecordingStrip({super.key, required this.elapsed});

  @override
  Widget build(BuildContext context) {
    final left = ChatViewModel.maxVoiceLength - elapsed;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.authSurface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.authFieldBorder),
      ),
      child: Row(
        children: [
          const _BlinkingDot(),
          const SizedBox(width: 10),
          Text(
            ChatViewModel.voiceLabel(elapsed),
            style: hnStyle(15, weight: FontWeight.w600, color: Colors.black87),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              left.inSeconds <= 10
                  ? '${left.inSeconds}s left'
                  : 'Recording...',
              overflow: TextOverflow.ellipsis,
              style: hnStyle(14, color: Colors.black45),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlinkingDot extends StatefulWidget {
  const _BlinkingDot();

  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.25, end: 1.0).animate(_c),
      child: Container(
        width: 12,
        height: 12,
        decoration: const BoxDecoration(
          color: Colors.redAccent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Play / pause button, progress bar and time, shown inside a chat bubble.
class VoiceMessagePlayer extends StatefulWidget {
  final String messageId;
  final String audioBase64;
  final Duration length;
  final bool mine;

  const VoiceMessagePlayer({
    super.key,
    required this.messageId,
    required this.audioBase64,
    required this.length,
    required this.mine,
  });

  @override
  State<VoiceMessagePlayer> createState() => _VoiceMessagePlayerState();
}

class _VoiceMessagePlayerState extends State<VoiceMessagePlayer> {
  /// Only one voice note plays at a time.
  static _VoiceMessagePlayerState? _current;

  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subs = [];
  Duration _position = Duration.zero;
  bool _playing = false;
  bool _paused = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _player.setReleaseMode(ReleaseMode.stop);
    _subs.add(
      _player.onPositionChanged.listen((p) {
        if (mounted) setState(() => _position = p);
      }),
    );
    _subs.add(
      _player.onPlayerComplete.listen((_) {
        if (mounted) {
          setState(() {
            _playing = false;
            _paused = false;
            _position = Duration.zero;
          });
        }
      }),
    );
  }

  @override
  void dispose() {
    if (_current == this) _current = null;
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  Future<String> _file() async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/voice_${widget.messageId}.m4a');
    if (!await file.exists()) {
      await file.writeAsBytes(base64Decode(widget.audioBase64), flush: true);
    }
    return file.path;
  }

  Future<void> _pauseFromOther() async {
    if (!_playing) return;
    await _player.pause();
    if (mounted) {
      setState(() {
        _playing = false;
        _paused = true;
      });
    }
  }

  Future<void> _toggle() async {
    if (_loading) return;
    if (_playing) {
      await _player.pause();
      setState(() {
        _playing = false;
        _paused = true;
      });
      return;
    }
    if (_current != null && _current != this) {
      await _current!._pauseFromOther();
    }
    _current = this;
    setState(() => _loading = true);
    try {
      if (_paused) {
        await _player.resume();
      } else {
        await _player.play(DeviceFileSource(await _file()));
      }
      if (mounted) {
        setState(() {
          _playing = true;
          _paused = false;
        });
      }
    } catch (e) {
      debugPrint('Voice play error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not play this voice message')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.length.inMilliseconds <= 0
        ? const Duration(seconds: 1)
        : widget.length;
    final progress =
        (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
            .toDouble();
    final shown = (_playing || _paused) ? _position : widget.length;

    return SizedBox(
      width: 210,
      child: Row(
        children: [
          Material(
            color: widget.mine ? AppColors.authGreen : AppColors.authGreenMint,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _toggle,
              child: SizedBox(
                width: 40,
                height: 40,
                child: _loading
                    ? Padding(
                        padding: const EdgeInsets.all(11),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: widget.mine
                              ? Colors.white
                              : AppColors.authGreenDark,
                        ),
                      )
                    : Icon(
                        _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        size: 26,
                        color: widget.mine
                            ? Colors.white
                            : AppColors.authGreenDark,
                      ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: Colors.black12,
                    color: AppColors.authGreen,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.mic, size: 14, color: Colors.black45),
                    const SizedBox(width: 3),
                    Text(
                      ChatViewModel.voiceLabel(shown),
                      style: hnStyle(12, color: Colors.black54),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
