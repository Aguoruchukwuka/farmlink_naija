// lib/features/messages/screens/messages_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/app_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/messages_provider.dart';
import '../../../shared/utils/nav_utils.dart';
import '../../../shared/widgets/empty_state.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        context.read<MessagesProvider>().loadThreads(userId);
      }
    });
  }

  void _go(String route, {bool replace = false}) {
    if (replace) {
      Navigator.pushReplacementNamed(context, route);
    } else {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MessagesProvider>();
    final auth = context.watch<AuthProvider>();
    final role = auth.currentUser?.role ?? UserRole.buyer;
    final threads = prov.threads;

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: prov.isLoading && threads.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : threads.isEmpty
              ? const EmptyState(
                  message:
                      'No conversations yet.\nOpen a listing and tap "Contact Farmer" to start chatting.',
                  iconEmoji: '💬',
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    final userId = auth.currentUser?.id;
                    if (userId != null) {
                      await prov.loadThreads(userId);
                    }
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: threads.length,
                    separatorBuilder: (_, __) => const Divider(height: 0),
                    itemBuilder: (context, i) {
                      final t = threads[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryBackground,
                          child: Text(
                            t.otherUserName.isNotEmpty
                                ? t.otherUserName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                t.otherUserName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (t.unreadCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${t.unreadCount}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (t.listingCrop != null)
                              Text('🌾 ${t.listingCrop}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primary.withOpacity(0.7),
                                      fontStyle: FontStyle.italic)),
                            Text(
                              t.lastBody,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                        trailing: Text(
                          _shortTime(t.lastCreatedAt),
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
                        ),
                        onTap: () async {
                          await Navigator.pushNamed(
                            context,
                            '/chat',
                            arguments: {
                              'threadId': t.threadId,
                              'otherUserId': t.otherUserId,
                              'otherUserName': t.otherUserName,
                              'listingId': t.listingId,
                              'listingCrop': t.listingCrop,
                            },
                          );
                          // Refresh threads when returning
                          if (!context.mounted) return;
                          final userId = auth.currentUser?.id;
                          if (userId != null) {
                            prov.loadThreads(userId);
                          }
                        },
                      );
                    },
                  ),
                ),
      bottomNavigationBar: NavUtils.build(
        context: context,
        role: role,
        currentIndex: role == UserRole.farmer ? 3 : 2,
        unreadCount: prov.unreadCount,
        navigate: _go,
      ),
    );
  }

  String _shortTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${t.day}/${t.month}';
  }
}
