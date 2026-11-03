
import 'package:flutter/material.dart';
import '../../models/home_data.dart';
import '../../services/notice_service.dart';
import '../../core/theme/app_theme.dart';

class AllNoticesScreen extends StatefulWidget {
  const AllNoticesScreen({super.key});

  @override
  State<AllNoticesScreen> createState() =>
      _AllNoticesScreenState();
}

class _AllNoticesScreenState extends State<AllNoticesScreen> {
  final NoticeService _noticeService = NoticeService();

  late Future<List<Notice>> _noticesFuture;

  @override
  void initState() {
    super.initState();
    _noticesFuture = _noticeService.fetchAllNotices();
  }

  Future<void> _refreshNotices() async {
    final future = _noticeService.fetchAllNotices();

    setState(() {
      _noticesFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the error state.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('બધી સૂચનાઓ'),
        backgroundColor: AppColors.primary,
      ),
      body: FutureBuilder<List<Notice>>(
        future: _noticesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('સૂચનાઓ લોડ થઈ શકી નથી'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refreshNotices,
                    child: const Text('ફરી પ્રયાસ કરો'),
                  ),
                ],
              ),
            );
          }

          final notices = snapshot.data ?? [];

          if (notices.isEmpty) {
            return const Center(
              child: Text('હાલમાં કોઈ સૂચનાઓ નથી'),
            );
          }

          // Show pinned notices first.
          final sortedNotices = [...notices]
            ..sort((a, b) {
              if (a.isPinned == b.isPinned) return 0;
              return a.isPinned ? -1 : 1;
            });

          return RefreshIndicator(
            onRefresh: _refreshNotices,
            child: ListView(
              padding: const EdgeInsets.all(
                AppSpacing.pagePadding,
              ),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     Text(
                  'સમાજની સૂચનાઓ',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 6),
                Text(
                  '${notices.length} સૂચનાઓ',
                  style: AppTextStyles.secondaryText,
                ),
                  ],
                ),
               
                const SizedBox(height: AppSpacing.lg),

                ...sortedNotices.map((notice) {
                  final noticeColor = notice.isPinned
                      ? AppColors.warning
                      : AppColors.info;

                  return Container(
                    margin: const EdgeInsets.only(
                      bottom: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: AppRadius.cardBR,
                      border: Border.all(
                        color: noticeColor.withOpacity(0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                        splashColor:
                            noticeColor.withOpacity(0.06),
                        highlightColor:
                            noticeColor.withOpacity(0.03),
                      ),
                      child: ExpansionTile(
                        key: PageStorageKey(notice.id),
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          18, 0, 18, 20,
                        ),
                        leading: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: noticeColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            notice.isPinned
                                ? Icons.campaign_rounded
                                : Icons.notifications_rounded,
                            color: noticeColor,
                          ),
                        ),
                        title: Text(
                          notice.title,
                          style: AppTextStyles.cardTitle,
                        ),
                        subtitle: notice.isPinned
                            ? Padding(
                                padding: const EdgeInsets.only(
                                  top: 6,
                                ),
                                child: Text(
                                  'મહત્વપૂર્ણ સૂચના',
                                  style: TextStyle(
                                    color: noticeColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : null,
                        children: [
                          const Divider(height: 1),
                          const SizedBox(height: 14),

                          // Full notice content.
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              notice.content,
                              style: AppTextStyles.secondaryText
                                  .copyWith(
                                color: Colors.black87,
                                height: 1.7,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
