import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../domain/providers/language_provider.dart';
import '../../../domain/providers/video_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/green_header.dart';
import '../../widgets/status_badge.dart';

class MyVideosScreen extends ConsumerWidget {
  static const routeName = 'videos';
  static const routePath = '/videos';

  const MyVideosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(myVideosProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GreenHeader(
              title: lang == AppLanguage.english
                  ? 'My Crop Videos'
                  : 'నా పంట వీడియోలు',
              subtitle: lang == AppLanguage.english
                  ? 'Show buyers your farm quality in 60 seconds.'
                  : '60 సెకన్లలో కొనుగోలుదారులకు మీ పొలం నాణ్యత చూపించండి.',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => ref.read(languageProvider.notifier).toggle(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white54),
                      ),
                      child: Text(
                        lang == AppLanguage.english ? 'తె' : 'EN',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            lang == AppLanguage.english
                                ? 'Upload video (placeholder)'
                                : 'వీడియో అప్‌లోడ్ చేయండి',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.upload, color: Colors.white),
                  ),
                ],
              ),
              bottom: videosAsync.when(
                loading: () => Row(
                  children: [
                    Expanded(
                        child: _MiniStat(
                            label: lang == AppLanguage.english
                                ? 'Total'
                                : 'మొత్తం',
                            value: '—')),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _MiniStat(
                            label: lang == AppLanguage.english
                                ? 'Views'
                                : 'వీక్షణలు',
                            value: '—')),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _MiniStat(
                            label: lang == AppLanguage.english
                                ? 'Likes'
                                : 'లైక్లు',
                            value: '—')),
                  ],
                ),
                error: (_, __) => const SizedBox.shrink(),
                data: (videos) {
                  final views = videos.fold<int>(0, (s, v) => s + v.views);
                  final likes = videos.fold<int>(0, (s, v) => s + v.likes);
                  return Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          label:
                              lang == AppLanguage.english ? 'Total' : 'మొత్తం',
                          value: videos.length.toString(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MiniStat(
                          label: lang == AppLanguage.english
                              ? 'Views'
                              : 'వీక్షణలు',
                          value: views.toString(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MiniStat(
                          label:
                              lang == AppLanguage.english ? 'Likes' : 'లైక్లు',
                          value: likes.toString(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {},
                child: videosAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (videos) {
                    if (videos.isEmpty) {
                      return Center(
                        child: Text(
                          lang == AppLanguage.english
                              ? 'No videos yet. Show buyers your farm!'
                              : 'ఇంకా వీడియోలు లేవు. కొనుగోలుదారులకు మీ పొలం చూపించండి!',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: videos.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final v = videos[i];
                        return AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                height: 130,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF1A3A2A),
                                      Color(0xFF2D6A4F),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(14),
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    const Center(
                                      child: CircleAvatar(
                                        radius: 26,
                                        backgroundColor: Color(0x99FFFFFF),
                                        child: Icon(Icons.play_arrow,
                                            color: Colors.black),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.35),
                                          borderRadius:
                                              BorderRadius.circular(50),
                                        ),
                                        child: Text(
                                          _formatDuration(v.duration),
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      v.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${v.productName} · ${v.category}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        StatusBadge(
                                          status: v.isPublished
                                              ? 'published'
                                              : 'draft',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text('👁️ ${v.views}   ❤️ ${v.likes}'),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            lang == AppLanguage.english
                                                ? 'Published'
                                                : 'ప్రచురించబడింది',
                                          ),
                                        ),
                                        Switch(
                                          value: v.isPublished,
                                          onChanged: (val) => ref
                                              .read(videoRepositoryProvider)
                                              .togglePublish(v.videoId, val),
                                        ),
                                        IconButton(
                                          onPressed: () {},
                                          icon: const Icon(Icons.edit_outlined),
                                          tooltip: AppStrings.get(lang, 'edit'),
                                        ),
                                        IconButton(
                                          onPressed: () => ref
                                              .read(videoRepositoryProvider)
                                              .deleteVideo(v.videoId,
                                                  v.videoUrl, v.thumbnailUrl),
                                          icon:
                                              const Icon(Icons.delete_outline),
                                          tooltip:
                                              AppStrings.get(lang, 'delete'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                lang == AppLanguage.english
                    ? '＋ Upload Video (placeholder)'
                    : '＋ వీడియో అప్‌లోడ్ చేయండి',
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(AppStrings.get(lang, 'nav_videos')),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

String _formatDuration(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}
