import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/contact_launcher.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/presentation/viewmodels/chat_view_model.dart';
import 'package:hire_near_fyp/features/chat/presentation/widgets/voice_widgets.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

/// One conversation.
class ChatScreen extends StatefulWidget {
  final String chatId;
  final ChatPerson other;

  const ChatScreen({super.key, required this.chatId, required this.other});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  bool _showAttach = false;
  int _lastCount = 0;

  final _recorder = VoiceRecorder();
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  bool _sendingVoice = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      final has = _text.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ChatViewModel>().markRead(widget.chatId);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    if (_recorder.isRecording) _recorder.cancel();
    _recorder.dispose();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    FocusScope.of(context).unfocus();
    bool ok;
    try {
      ok = await _recorder.start();
    } catch (e) {
      debugPrint('Record start error: $e');
      ok = false;
    }
    if (!mounted) return;
    if (!ok) {
      showHnMessage(
        context,
        'Allow microphone access to send voice messages',
        error: true,
      );
      return;
    }
    setState(() {
      _showAttach = false;
      _elapsed = Duration.zero;
    });
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      setState(() => _elapsed = _recorder.elapsed);
      if (_elapsed >= ChatViewModel.maxVoiceLength) _stopAndSendVoice();
    });
  }

  Future<void> _cancelRecording() async {
    _ticker?.cancel();
    await _recorder.cancel();
    if (mounted) setState(() => _elapsed = Duration.zero);
  }

  Future<void> _stopAndSendVoice() async {
    if (!_recorder.isRecording || _sendingVoice) return;
    _ticker?.cancel();
    setState(() => _sendingVoice = true);
    final vm = context.read<ChatViewModel>();
    VoiceRecording? rec;
    try {
      rec = await _recorder.stop();
    } catch (e) {
      debugPrint('Record stop error: $e');
    }
    if (!mounted) return;
    if (rec == null) {
      setState(() => _sendingVoice = false);
      showHnMessage(context, 'Hold on a bit longer to record a message');
      return;
    }
    final ok = await vm.sendVoice(
      widget.chatId,
      widget.other.id,
      rec.bytes,
      rec.length,
    );
    if (!mounted) return;
    setState(() {
      _sendingVoice = false;
      _elapsed = Duration.zero;
    });
    if (!ok) {
      showHnMessage(context, 'Voice message not sent. Try again.', error: true);
    }
  }

  Future<void> _send({String? text, String type = MessageEntity.typeText}) async {
    final value = text ?? _text.text;
    if (value.trim().isEmpty) return;
    if (text == null) _text.clear();
    setState(() => _showAttach = false);
    final ok = await context.read<ChatViewModel>().send(
      widget.chatId,
      widget.other.id,
      value,
      type: type,
    );
    if (!ok && mounted) {
      showHnMessage(context, 'Message not sent. Try again.', error: true);
    }
  }

  void _sendLocation() {
    final me = context.read<ProfileViewModel>().user;
    final place = me?.displayLocation ?? 'Pakistan';
    _send(text: '📍 My location: $place', type: MessageEntity.typeLocation);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ChatViewModel>();
    final me = context.watch<ChatViewModel>().uid;
    final recording = _recorder.isRecording || _sendingVoice;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      body: Column(
        children: [
          _Header(other: widget.other),
          Expanded(
            child: StreamBuilder<ChatEntity?>(
              stream: vm.watchChat(widget.chatId),
              builder: (context, chatSnap) {
                final otherRead = chatSnap.data?.lastRead[widget.other.id];
                return StreamBuilder<List<MessageEntity>>(
                  stream: vm.watchMessages(widget.chatId),
                  builder: (context, snap) {
                    final messages = snap.data ?? const [];
                    if (messages.length != _lastCount) {
                      _lastCount = messages.length;
                      _scrollToEnd();
                      if (messages.isNotEmpty &&
                          messages.last.senderId != me) {
                        vm.markRead(widget.chatId);
                      }
                    }
                    if (snap.connectionState == ConnectionState.waiting &&
                        messages.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.authGreen,
                        ),
                      );
                    }
                    if (messages.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(30),
                          child: Text(
                            'Say hello to ${widget.other.name.split(' ').first} 👋',
                            textAlign: TextAlign.center,
                            style: hnStyle(15, color: Colors.black54),
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      itemCount: messages.length,
                      itemBuilder: (_, i) {
                        final m = messages[i];
                        final showDate =
                            i == 0 ||
                            !Fmt.isSameDay(
                              messages[i - 1].createdAt,
                              m.createdAt,
                            );
                        final mine = m.senderId == me;
                        final seen =
                            otherRead != null && !m.createdAt.isAfter(otherRead);
                        return Column(
                          children: [
                            if (showDate) _DateChip(date: m.createdAt),
                            _Bubble(
                              message: m,
                              mine: mine,
                              seen: seen,
                              other: widget.other,
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          if (_showAttach)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _AttachButton(
                    icon: Icons.image_outlined,
                    label: 'Gallery',
                    onTap: () => showComingSoon(context, 'Sending photos'),
                  ),
                  _AttachButton(
                    icon: Icons.photo_camera_outlined,
                    label: 'Camera',
                    onTap: () => showComingSoon(context, 'Camera'),
                  ),
                  _AttachButton(
                    icon: Icons.description_outlined,
                    label: 'Document',
                    onTap: () => showComingSoon(context, 'Sending documents'),
                  ),
                  _AttachButton(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    onTap: _sendLocation,
                  ),
                ],
              ),
            ),
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(
              12,
              10,
              12,
              10 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Row(
              children: [
                Material(
                  color: recording
                      ? const Color(0xFFFDE8E8)
                      : AppColors.authGreenMint,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: recording
                        ? (_sendingVoice ? null : _cancelRecording)
                        : () => setState(() => _showAttach = !_showAttach),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(
                        recording
                            ? Icons.delete_outline
                            : (_showAttach ? Icons.close : Icons.add),
                        color: recording
                            ? Colors.redAccent
                            : AppColors.authGreenDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: recording
                      ? RecordingStrip(elapsed: _elapsed)
                      : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.authSurface,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: AppColors.authFieldBorder),
                    ),
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      cursorColor: AppColors.authGreen,
                      textCapitalization: TextCapitalization.sentences,
                      style: hnStyle(15),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Type a message...',
                        hintStyle: hnStyle(15, color: Colors.black45),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  shape: const CircleBorder(),
                  color: AppColors.authGreen,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: recording
                        ? _stopAndSendVoice
                        : (_hasText ? _send : _startRecording),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: _sendingVoice
                          ? const Padding(
                              padding: EdgeInsets.all(15),
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              recording || _hasText
                                  ? Icons.send_rounded
                                  : Icons.mic_rounded,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final ChatPerson other;
  const _Header({required this.other});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(8, top + 6, 12, 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, AppColors.authGreenMint],
        ),
        boxShadow: hnShadow(0.05),
      ),
      child: StreamBuilder<UserEntity?>(
        stream: context.read<WorkerDirectoryViewModel>().watchWorker(other.id),
        builder: (context, snap) {
          final person = snap.data;
          final online = person?.isOnline ?? false;
          final phone = (person?.phone.isNotEmpty ?? false)
              ? person!.phone
              : other.phone;
          return Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new, size: 22),
              ),
              HnAvatar(
                name: other.name,
                imageUrl: person?.avatarUrl ?? other.avatarUrl,
                size: 50,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      other.name,
                      overflow: TextOverflow.ellipsis,
                      style: hnStyle(
                        18,
                        weight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: online
                                ? AppColors.authGreenLight
                                : Colors.black26,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          online ? 'Online' : 'Offline',
                          style: hnStyle(13, color: Colors.black54),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              HnCircleButton(
                icon: Icons.call_outlined,
                size: 44,
                onTap: () async {
                  final ok = await callPhoneNumber(phone);
                  if (!ok && context.mounted) {
                    showHnMessage(context, 'No phone number available');
                  }
                },
              ),
              const SizedBox(width: 8),
              HnCircleButton(
                icon: Icons.videocam_outlined,
                size: 44,
                onTap: () => showComingSoon(context, 'Video call'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final DateTime date;
  const _DateChip({required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFE6EBE8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(Fmt.relativeDay(date), style: hnStyle(12.5)),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final MessageEntity message;
  final bool mine;
  final bool seen;
  final ChatPerson other;

  const _Bubble({
    required this.message,
    required this.mine,
    required this.seen,
    required this.other,
  });

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.7,
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 8),
      decoration: BoxDecoration(
        color: mine ? const Color(0xFFDDF3E3) : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(mine ? 18 : 4),
          bottomRight: Radius.circular(mine ? 4 : 18),
        ),
        border: Border.all(
          color: mine ? AppColors.authGreenBorder : AppColors.authFieldBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: message.isVoice
                ? VoiceMessagePlayer(
                    messageId: message.id,
                    audioBase64: message.audio!,
                    length: message.duration,
                    mine: mine,
                  )
                : Text(
                    message.text,
                    style: hnStyle(15, color: Colors.black87, height: 1.35),
                  ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                Fmt.time(message.createdAt),
                style: hnStyle(11, color: Colors.black45),
              ),
              if (mine) ...[
                const SizedBox(width: 4),
                Icon(
                  seen ? Icons.done_all : Icons.done,
                  size: 16,
                  color: seen ? AppColors.authGreen : Colors.black45,
                ),
              ],
            ],
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!mine) ...[
            HnAvatar(name: other.name, imageUrl: other.avatarUrl, size: 34),
            const SizedBox(width: 8),
          ],
          bubble,
        ],
      ),
    );
  }
}

class _AttachButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _AttachButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 76,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.authFieldBorder),
        ),
        child: Column(
          children: [
            Icon(icon, size: 26, color: Colors.black87),
            const SizedBox(height: 4),
            Text(label, style: hnStyle(12.5)),
          ],
        ),
      ),
    );
  }
}
