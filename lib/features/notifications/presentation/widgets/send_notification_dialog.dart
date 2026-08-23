import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../users/presentation/providers/user_provider.dart';
import '../providers/notification_provider.dart';

class SendNotificationDialog extends StatefulWidget {
  const SendNotificationDialog({super.key});

  @override
  State<SendNotificationDialog> createState() => _SendNotificationDialogState();
}

class _SendNotificationDialogState extends State<SendNotificationDialog> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final Set<int> _selectedUserIds = {};
  bool _sendToAll = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      if (userProvider.users.isEmpty) {
        userProvider.fetchUsers();
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _toggleSendToAll(bool? value) {
    setState(() {
      _sendToAll = value ?? false;
      if (_sendToAll) {
        final users = context.read<UserProvider>().users;
        _selectedUserIds.clear();
        _selectedUserIds.addAll(users.map((u) => u.id));
      } else {
        _selectedUserIds.clear();
      }
    });
  }

  void _toggleUser(int userId) {
    setState(() {
      if (_selectedUserIds.contains(userId)) {
        _selectedUserIds.remove(userId);
        _sendToAll = false;
      } else {
        _selectedUserIds.add(userId);
        final allUsers = context.read<UserProvider>().users;
        if (_selectedUserIds.length == allUsers.length) {
          _sendToAll = true;
        }
      }
    });
  }

  Future<void> _submit() async {
    if (_titleController.text.trim().isEmpty || _bodyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in title and body', style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    if (_selectedUserIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select at least one user', style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final notificationProvider = context.read<NotificationProvider>();
    final success = await notificationProvider.sendNotification(
      _selectedUserIds.toList(),
      _titleController.text.trim(),
      _bodyController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Notification sent to ${_selectedUserIds.length} user(s)', style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(notificationProvider.errorMessage ?? 'Failed to send', style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Dialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        child: Container(
          width: 560,
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header ──
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  gradient: AppTheme.gradientRed,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXl)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      ),
                      child: const Icon(Icons.campaign_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Send Notification',
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                        Text('Broadcast to selected users',
                          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              // ── Body ──
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text('Title', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textPrimary)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        style: GoogleFonts.poppins(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Enter notification title...',
                          prefixIcon: Icon(Icons.title, color: AppTheme.textTertiary, size: 20),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Body
                      Text('Body', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textPrimary)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _bodyController,
                        maxLines: 3,
                        style: GoogleFonts.poppins(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Enter notification body...',
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(bottom: 40),
                            child: Icon(Icons.notes, color: AppTheme.textTertiary, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Recipients header
                      Row(
                        children: [
                          Text('Recipients', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textPrimary)),
                          const Spacer(),
                          Row(
                            children: [
                              SizedBox(
                                width: 20, height: 20,
                                child: Checkbox(
                                  value: _sendToAll,
                                  onChanged: _toggleSendToAll,
                                  activeColor: AppTheme.primaryRed,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('Send to All',
                                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryRed)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Selected count
                      if (_selectedUserIds.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryRed.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Text(
                            '${_selectedUserIds.length} user(s) selected',
                            style: GoogleFonts.poppins(color: AppTheme.primaryRed, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),

                      // Search users
                      TextField(
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style: GoogleFonts.poppins(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Search users...',
                          prefixIcon: Icon(Icons.search, color: AppTheme.textTertiary, size: 20),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // User list
                      Consumer<UserProvider>(
                        builder: (context, userProvider, _) {
                          if (userProvider.isLoading) {
                            return const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator(color: AppTheme.primaryRed)),
                            );
                          }

                          final filteredUsers = userProvider.users
                              .where((u) => u.name.toLowerCase().contains(_searchQuery.toLowerCase()))
                              .toList();

                          return Container(
                            constraints: const BoxConstraints(maxHeight: 220),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppTheme.borderLight),
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            ),
                            child: filteredUsers.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Text('No users found',
                                        style: GoogleFonts.poppins(color: AppTheme.textTertiary)),
                                    ),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: filteredUsers.length,
                                    itemBuilder: (context, index) {
                                      final user = filteredUsers[index];
                                      final isSelected = _selectedUserIds.contains(user.id);

                                      return ListTile(
                                        dense: true,
                                        leading: CircleAvatar(
                                          radius: 18,
                                          backgroundColor: isSelected ? AppTheme.primaryRed : AppTheme.surfaceDim,
                                          child: Text(
                                            user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                                            style: GoogleFonts.poppins(
                                              color: isSelected ? Colors.white : AppTheme.textSecondary,
                                              fontWeight: FontWeight.w600, fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        title: Text(user.name,
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                            color: AppTheme.textPrimary,
                                          )),
                                        subtitle: Text(user.email,
                                          style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textTertiary)),
                                        trailing: SizedBox(
                                          width: 20, height: 20,
                                          child: Checkbox(
                                            value: isSelected,
                                            onChanged: (_) => _toggleUser(user.id),
                                            activeColor: AppTheme.primaryRed,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                          ),
                                        ),
                                        onTap: () => _toggleUser(user.id),
                                      );
                                    },
                                  ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // ── Footer ──
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDim,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppTheme.radiusXl)),
                ),
                child: Consumer<NotificationProvider>(
                  builder: (context, notifProvider, _) {
                    return Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text('Cancel', style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: notifProvider.isSending ? null : _submit,
                            icon: notifProvider.isSending
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.send_rounded, size: 18),
                            label: Text(
                              notifProvider.isSending ? 'Sending...' : 'Send Notification',
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
