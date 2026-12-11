import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/presentation/screens/chat_screen.dart';
import 'package:hire_near_fyp/features/chat/presentation/viewmodels/chat_view_model.dart';
import 'package:hire_near_fyp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:provider/provider.dart';

/// List of the user's conversations.
class MessagesScreen extends StatefulWidget {
  final bool showBack;
  final String tagline;

  const MessagesScreen({
    super.key,
    this.showBack = false,
    this.tagline = 'Find • Book • Hire',
  });

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChatViewModel>();
    final me = vm.uid;
    final q = _search.text.trim().toLowerCase();
    final chats = vm.chats
        .where((c) => c.lastMessage.isNotEmpty)
        .where((c) => q.isEmpty || c.otherName(me).toLowerCase().contains(q))
        .toList();

    final body = SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                if (widget.showBack)
                  HnCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    size: 44,
                    onTap: () => Navigator.pop(context),
                  )
                else
                  const SizedBox(width: 46),
                Expanded(
                  child: Center(child: HnWordmark(tagline: widget.tagline)),
                ),
                const NotificationBell(),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: HnPageTitle(
              title: 'Messages',
              subtitle: 'Chat with your customers and workers',
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.authFieldBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      cursorColor: AppColors.authGreen,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        hintText: 'Search chats',
                        hintStyle: hnStyle(14.5, color: Colors.black45),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: !vm.loaded
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.authGreen),
                  )
                : chats.isEmpty
                ? const SingleChildScrollView(
                    child: HnEmptyState(
                      icon: Icons.chat_bubble_outline,
                      title: 'No messages yet',
                      message:
                          'Start a chat from a worker profile or a booking.',
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: chats.length,
                    itemBuilder: (_, i) => _ChatTile(chat: chats[i], me: me),
                  ),
          ),
        ],
      ),
    );

    return widget.showBack ? Scaffold(body: HnBackground(child: body)) : HnBackground(child: body);
  }
}

class _ChatTile extends StatelessWidget {
  final ChatEntity chat;
  final String me;
  const _ChatTile({required this.chat, required this.me});

  @override
  Widget build(BuildContext context) {
    final unread = chat.unreadFor(me);
    final otherRead = chat.lastRead[chat.otherId(me)];
    final seen = otherRead != null &&
        chat.lastMessageAt != null &&
        !chat.lastMessageAt!.isAfter(otherRead);
    final mine = chat.lastSenderId == me;
    return HnCard(
      margin: const EdgeInsets.only(bottom: 10),
      color: unread > 0 ? AppColors.authGreenMint : Colors.white,
      borderColor: unread > 0 ? AppColors.authGreenBorder : AppColors.authFieldBorder,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            chatId: chat.id,
            other: ChatPerson(
              id: chat.otherId(me),
              name: chat.otherName(me),
              avatarUrl: chat.otherAvatar(me),
              phone: chat.otherPhone(me),
            ),
          ),
        ),
      ),
      child: Row(
        children: [
          HnAvatar(
            name: chat.otherName(me),
            imageUrl: chat.otherAvatar(me),
            size: 56,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        chat.otherName(me),
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(
                          15.5,
                          weight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    if (chat.lastMessageAt != null)
                      Text(
                        Fmt.timeAgo(chat.lastMessageAt!),
                        style: hnStyle(12, color: Colors.black45),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (mine) ...[
                      Icon(
                        seen ? Icons.done_all : Icons.done,
                        size: 16,
                        color: seen ? AppColors.authGreen : Colors.black45,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Expanded(
                      child: Text(
                        chat.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(
                          13.5,
                          weight: unread > 0 ? FontWeight.w600 : FontWeight.w400,
                          color: unread > 0 ? Colors.black87 : Colors.black54,
                        ),
                      ),
                    ),
                    if (unread > 0) HnCountBadge(count: unread),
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
