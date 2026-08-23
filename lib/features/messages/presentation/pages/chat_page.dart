import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../injection_container.dart' as di;
import '../../../users/domain/entities/user_entity.dart';
import '../../../users/presentation/providers/user_provider.dart';
import '../providers/message_provider.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';
  bool _showConversation = false;
  UserEntity? _selectedUser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initChat();
    });
  }

  void _initChat() {
    final userProvider = context.read<UserProvider>();
    if (userProvider.users.isEmpty) {
      userProvider.fetchUsers();
    }
    final prefs = di.sl<SharedPreferences>();
    final userId = prefs.getInt('userId');
    if (userId != null) {
      context.read<MessageProvider>().initSocket(userId);
    }
  }

  void _selectUser(UserEntity user) {
    setState(() {
      _selectedUser = user;
      _showConversation = true;
    });
    context.read<MessageProvider>().selectUser(user.id);
  }

  void _goBackToList() {
    setState(() => _showConversation = false);
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty || _selectedUser == null) return;
    context.read<MessageProvider>().sendMessage(_selectedUser!.id, _messageController.text);
    _messageController.clear();
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDateHeader(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    if (messageDate == today) return 'Today';
    if (messageDate == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          final pagePadding = isMobile ? 12.0 : 24.0;

          return Padding(
            padding: EdgeInsets.all(pagePadding),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(color: AppTheme.borderLight),
                boxShadow: AppTheme.shadowMd,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                child: isMobile
                    ? (_showConversation && _selectedUser != null
                        ? _buildConversationPane(showBackButton: true)
                        : _buildUserListPane(fullWidth: true))
                    : Row(
                        children: [
                          _buildUserListPane(),
                          Container(width: 1, color: AppTheme.borderLight),
                          Expanded(child: _buildConversationPane()),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ═══════════════ LEFT PANE: User List ═══════════════
  Widget _buildUserListPane({bool fullWidth = false}) {
    final pane = Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        gradient: AppTheme.gradientRed,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      child: const Icon(Icons.chat_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Messages',
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),

                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Search
                TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search conversations...',
                    hintStyle: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 13),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[500], size: 20),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.08),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // User list
          Expanded(
            child: Consumer<UserProvider>(
              builder: (context, userProvider, _) {
                if (userProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed));
                }

                final prefs = di.sl<SharedPreferences>();
                final currentUserId = prefs.getInt('userId');

                final users = userProvider.users.where((u) {
                  final matchesSearch = u.name.toLowerCase().contains(_searchQuery.toLowerCase());
                  final isNotSelf = u.id != currentUserId;
                  return matchesSearch && isNotSelf;
                }).toList();

                if (users.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 44, color: AppTheme.textTertiary),
                        const SizedBox(height: 12),
                        Text('No users found',
                          style: GoogleFonts.poppins(color: AppTheme.textTertiary, fontSize: 13)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final isSelected = _selectedUser?.id == user.id;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          onTap: () => _selectUser(user),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.primaryRed.withOpacity(0.06) : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              border: isSelected
                                  ? Border.all(color: AppTheme.primaryRed.withOpacity(0.2))
                                  : null,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: isSelected ? AppTheme.primaryRed : AppTheme.surfaceDim,
                                  backgroundImage: user.profileImageUrl != null
                                      ? NetworkImage(user.profileImageUrl!)
                                      : null,
                                  child: user.profileImageUrl == null
                                      ? Text(
                                          user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                                          style: GoogleFonts.poppins(
                                            color: isSelected ? Colors.white : AppTheme.textSecondary,
                                            fontWeight: FontWeight.w600, fontSize: 14,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(user.name,
                                        style: GoogleFonts.poppins(
                                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                          fontSize: 14,
                                          color: isSelected ? AppTheme.primaryRed : AppTheme.textPrimary,
                                        )),
                                      Text(user.role,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11, color: AppTheme.textTertiary)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      );
    if (fullWidth) return pane;
    return SizedBox(width: 340, child: pane);
  }

  // ═══════════════ RIGHT PANE: Conversation ═══════════════
  Widget _buildConversationPane({bool showBackButton = false}) {
    if (_selectedUser == null) return _buildEmptyConversation();
    return Column(
      children: [
        _buildConversationHeader(showBackButton: showBackButton),
        Expanded(child: _buildMessagesArea()),
        _buildMessageInput(),
      ],
    );
  }

  Widget _buildEmptyConversation() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: AppTheme.primaryRed.withOpacity(0.06),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.chat_bubble_outline_rounded, size: 52, color: AppTheme.primaryRed.withOpacity(0.3)),
          ),
          const SizedBox(height: 24),
          Text('Select a conversation',
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('Choose a user from the list to start messaging',
            style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textTertiary)),
        ],
      ),
    );
  }

  Widget _buildConversationHeader({bool showBackButton = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
      ),
      child: Row(
        children: [
          if (showBackButton)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, size: 22),
                color: AppTheme.textPrimary,
                onPressed: _goBackToList,
              ),
            ),
          CircleAvatar(
            radius: 20,
            backgroundColor: AppTheme.primaryRed,
            backgroundImage: _selectedUser!.profileImageUrl != null
                ? NetworkImage(_selectedUser!.profileImageUrl!)
                : null,
            child: _selectedUser!.profileImageUrl == null
                ? Text(
                    _selectedUser!.name.isNotEmpty ? _selectedUser!.name[0].toUpperCase() : '?',
                    style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_selectedUser!.name,
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),

            ],
          ),

        ],
      ),
    );
  }

  Widget _buildMessagesArea() {
    return Consumer<MessageProvider>(
      builder: (context, messageProvider, _) {
        if (messageProvider.isLoading) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed));
        }
        if (messageProvider.errorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 44, color: AppTheme.textTertiary),
                const SizedBox(height: 12),
                Text(messageProvider.errorMessage!, style: GoogleFonts.poppins(color: AppTheme.textTertiary)),
              ],
            ),
          );
        }

        final messages = messageProvider.messages;
        if (messages.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.message_outlined, size: 52, color: AppTheme.textTertiary.withOpacity(0.4)),
                const SizedBox(height: 16),
                Text('No messages yet', style: GoogleFonts.poppins(
                  color: AppTheme.textTertiary, fontSize: 15, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text('Start the conversation!', style: GoogleFonts.poppins(
                  color: AppTheme.textTertiary.withOpacity(0.7), fontSize: 13)),
              ],
            ),
          );
        }

        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        return Container(
          color: AppTheme.background,
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final message = messages[index];
              final isSender = message.senderId == messageProvider.currentUserId;

              bool showDateHeader = false;
              if (index == 0) {
                showDateHeader = true;
              } else {
                final prevDate = messages[index - 1].createdAt;
                if (message.createdAt.day != prevDate.day ||
                    message.createdAt.month != prevDate.month ||
                    message.createdAt.year != prevDate.year) {
                  showDateHeader = true;
                }
              }

              return Column(
                children: [
                  if (showDateHeader)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceDim,
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Text(
                            _formatDateHeader(message.createdAt),
                            style: GoogleFonts.poppins(
                              fontSize: 11, color: AppTheme.textTertiary, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ),
                  _buildMessageBubble(message, isSender),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMessageBubble(dynamic message, bool isSender) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: isSender ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isSender) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: AppTheme.surfaceDim,
              child: Text(
                _selectedUser?.name.isNotEmpty == true ? _selectedUser!.name[0].toUpperCase() : '?',
                style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width < 600
                    ? MediaQuery.of(context).size.width * 0.65
                    : MediaQuery.of(context).size.width * 0.35,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSender ? AppTheme.primaryRed : AppTheme.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isSender ? const Radius.circular(16) : const Radius.circular(4),
                  bottomRight: isSender ? const Radius.circular(4) : const Radius.circular(16),
                ),
                boxShadow: AppTheme.shadowSm,
              ),
              child: Column(
                crossAxisAlignment: isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(message.content,
                    style: GoogleFonts.poppins(
                      color: isSender ? Colors.white : AppTheme.textPrimary,
                      fontSize: 14, height: 1.4,
                    )),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_formatTime(message.createdAt),
                        style: GoogleFonts.poppins(
                          color: isSender ? Colors.white.withOpacity(0.7) : AppTheme.textTertiary,
                          fontSize: 10,
                        )),
                      if (isSender) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.isRead ? Icons.done_all : Icons.done,
                          size: 14,
                          color: message.isRead ? Colors.lightBlueAccent : Colors.white.withOpacity(0.7),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isSender) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceDim,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: TextField(
                controller: _messageController,
                onSubmitted: (_) => _sendMessage(),
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: GoogleFonts.poppins(color: AppTheme.textTertiary, fontSize: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: AppTheme.primaryRed,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              onTap: _sendMessage,
              child: Container(
                width: 48, height: 48,
                alignment: Alignment.center,
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
