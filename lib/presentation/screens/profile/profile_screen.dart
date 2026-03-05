import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/language_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/green_header.dart';
import '../../widgets/primary_button.dart';

class ProfileScreen extends ConsumerWidget {
  static const routeName = 'profile';
  static const routePath = '/profile';

  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farmerAsync = ref.watch(myFarmerProfileProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GreenHeader(
              title: AppStrings.get(lang, 'profile'),
              subtitle: lang == AppLanguage.english
                  ? 'Manage your farm details and earnings.'
                  : 'మీ వ్యవసాయ వివరాలు మరియు ఆదాయాన్ని నిర్వహించండి.',
              trailing: GestureDetector(
                onTap: () => ref.read(languageProvider.notifier).toggle(),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  farmerAsync.when(
                    loading: () => const AppCard(
                      child: SizedBox(height: 90),
                    ),
                    error: (e, _) => AppCard(
                      child: Text('Error: $e'),
                    ),
                    data: (farmer) {
                      return AppCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor:
                                  Colors.black.withValues(alpha: 0.06),
                              child: const Text('🧑‍🌾'),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    farmer?.name ?? '—',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(farmer?.email ?? '—'),
                                  const SizedBox(height: 4),
                                  Text(farmer?.address ?? '—'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == AppLanguage.english
                              ? 'Farm Settings'
                              : 'వ్యవసాయ సెట్టింగ్లు',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.language, size: 20),
                            const SizedBox(width: 10),
                            Text(AppStrings.get(lang, 'language')),
                            const Spacer(),
                            GestureDetector(
                              onTap: () =>
                                  ref.read(languageProvider.notifier).toggle(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color:
                                          Colors.green.withValues(alpha: 0.3)),
                                ),
                                child: Text(
                                  lang == AppLanguage.english
                                      ? '🇮🇳 తెలుగు'
                                      : '🇬🇧 English',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Text(
                      lang == AppLanguage.english
                          ? 'Profile editing, rating stars, and earnings summary will be wired from Firestore here.'
                          : 'ప్రొఫైల్ సవరింపు, రేటింగ్ నక్షత్రాలు మరియు ఆదాయ సారాంశం ఇక్కడ Firestore నుండి అనుసంధానించబడతాయి.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: AppStrings.get(lang, 'logout'),
                    onPressed: () async {
                      await ref.read(authControllerProvider.notifier).signOut();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
