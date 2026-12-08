import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/presentation/screens/chat_screen.dart';
import 'package:hire_near_fyp/features/chat/presentation/viewmodels/chat_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

/// Opens (or starts) a chat between the signed-in user and [other].
Future<void> openChatWith(BuildContext context, ChatPerson other) async {
  final me = context.read<ProfileViewModel>().user;
  if (me == null) {
    showHnMessage(context, 'Please wait, loading your profile...');
    return;
  }
  if (me.id == other.id) return;
  final navigator = Navigator.of(context);
  final chatId = await context.read<ChatViewModel>().open(
    ChatPerson(
      id: me.id,
      name: me.name,
      avatarUrl: me.avatarUrl,
      phone: me.phone,
    ),
    other,
  );
  if (chatId == null) {
    if (context.mounted) {
      showHnMessage(context, 'Could not open the chat', error: true);
    }
    return;
  }
  navigator.push(
    MaterialPageRoute(
      builder: (_) => ChatScreen(chatId: chatId, other: other),
    ),
  );
}
