import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../injection_container.dart' as di;
import '../providers/notification_provider.dart';
import '../widgets/send_notification_dialog.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNotifications();
    });
  }

  void _loadNotifications() {
    final prefs = di.sl<SharedPreferences>();
    final userId = prefs.getInt('userId');
    if (userId != null) {
      context.read<NotificationProvider>().fetchNotifications(userId);
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  IconData _getTypeIcon(String type) {
    switch (type.toUpperCase()) {
      case 'TASK_ASSIGNED':
        return Icons.task_alt;
      case 'NEW_MESSAGE':
        return Icons.chat_bubble_outline;
      case 'PLAN_CREATED':
        return Icons.fitness_center;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toUpperCase()) {
      case 'TASK_ASSIGNED':
        return AppTheme.info;
      case 'NEW_MESSAGE':
        return AppTheme.success;
      case 'PLAN_CREATED':
        return AppTheme.warning;
      default:
        return AppTheme.primaryRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Consumer<NotificationProvider>(
        builder: (context, provider, child) {
          final notifications = provider.notifications;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 600;
              return Padding(
                padding: EdgeInsets.all(isNarrow ? 16.0 : 28.0),
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ═══ Header Row ═══
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Send button
                    ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => const SendNotificationDialog(),
                        );
                      },
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        'Send Notification',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ═══ Notifications List ═══
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed))
                      : provider.errorMessage != null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 72, height: 72,
                                    decoration: BoxDecoration(
                                      color: AppTheme.error.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.error_outline, size: 36, color: AppTheme.error),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(provider.errorMessage!,
                                    style: GoogleFonts.poppins(color: AppTheme.textSecondary, fontSize: 14)),
                                  const SizedBox(height: 16),
                                  TextButton.icon(
                                    onPressed: _loadNotifications,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          : notifications.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 100, height: 100,
                                        decoration: BoxDecoration(
                                          color: AppTheme.surfaceDim,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.notifications_off_outlined,
                                          size: 48, color: AppTheme.textTertiary),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        'No notifications yet',
                                        style: GoogleFonts.poppins(
                                          color: AppTheme.textSecondary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'When you receive notifications, they\'ll appear here.',
                                        style: GoogleFonts.poppins(color: AppTheme.textTertiary, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.surface,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                                    border: Border.all(color: AppTheme.borderLight),
                                  ),
                                  child: ListView.separated(
                                    padding: const EdgeInsets.all(8),
                                    itemCount: notifications.length,
                                    separatorBuilder: (_, __) => Divider(
                                      height: 1,
                                      color: AppTheme.borderLight,
                                      indent: 72,
                                    ),
                                    itemBuilder: (context, index) {
                                      final notification = notifications[index];
                                      final typeColor = _getTypeColor(notification.type);
                                      final typeIcon = _getTypeIcon(notification.type);

                                      return AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        decoration: BoxDecoration(
                                          color: Colors.transparent,
                                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                        ),
                                        child: ListTile(
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          leading: Container(
                                            width: 48, height: 48,
                                            decoration: BoxDecoration(
                                              color: typeColor.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                            ),
                                            child: Icon(typeIcon, color: typeColor, size: 22),
                                          ),
                                          title: Text(
                                            notification.title,
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                          subtitle: Padding(
                                            padding: const EdgeInsets.only(top: 4),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  notification.body,
                                                  style: GoogleFonts.poppins(
                                                    color: AppTheme.textSecondary,
                                                    fontSize: 13,
                                                  ),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 6),
                                                Row(
                                                  children: [
                                                    Icon(Icons.access_time, size: 13, color: AppTheme.textTertiary),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      _formatTimeAgo(notification.createdAt),
                                                      style: GoogleFonts.poppins(
                                                        color: AppTheme.textTertiary,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: typeColor.withOpacity(0.1),
                                                        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                                      ),
                                                      child: Text(
                                                        notification.type.replaceAll('_', ' '),
                                                        style: GoogleFonts.poppins(
                                                          color: typeColor,
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          onTap: () {
                                            // Handle notification tap if needed
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ),
                ),
              ],
            ),
          );
            },
          );
        },
      ),
    );
  }


}
