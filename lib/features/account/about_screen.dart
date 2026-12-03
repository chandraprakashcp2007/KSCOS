import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/creator_portfolio_link.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const sections = <(String, String)>[
    (
      'What KSCOS is',
      'KSCOS is a campus services app for the Knowledge Institute of Technology community. It brings campus shop discovery, ordering, document printing, delivery, and support into one place.',
    ),
    (
      'Student journey',
      'Sign in with your account, browse campus shops and products, search the catalog, and add items from one shop to your cart. Review your order at checkout, confirm your contact or delivery details, and follow status updates. Pickup passes are shown for eligible orders.',
    ),
    (
      'Shops and recommendations',
      'Explore food courts, the juice counter, stationery, and Xerox services. Product details show catalog descriptions, options, and prices supplied by the available catalog. Confirm current availability with the shop when live data is unavailable.',
    ),
    (
      'Pickup and delivery',
      'A shop must respond to an order request before preparation proceeds. Accepted orders can move through preparation and ready states. Delivery assignment and live courier tracking depend on backend integration and are not currently verified.',
    ),
    (
      'Staff and shop owners',
      'Authorized shop staff can review assigned shop orders and manage preparation. Shop owners have a dashboard for order inbox and catalog workflows. Role access is controlled by the authenticated KSCOS profile, not by choosing a role in the app.',
    ),
    (
      'Xerox and documents',
      'Choose a print service, configure available options, provide the document and page details, review the displayed calculation, and submit for the shop to review. Confirm the final job details with the operator.',
    ),
    (
      'AI campus companion',
      'The role-aware assistant uses deterministic commands and existing catalog or order repositories where available. It offers optional English and Tamil speech locales, with Tanglish using English-India recognition when installed. Automatic language detection, translation, and a generative AI provider are not configured; typed input remains available.',
    ),
    (
      'Accounts, privacy, and settings',
      'A personal account is intended to keep your profile and preferences across devices. Profile data is protected by authenticated access policies. Settings include appearance, language preference, notification preferences, and accessibility controls available on this device.',
    ),
    (
      'Future integrations',
      'Realtime updates, verified campus events, complete delivery tracking, automatic language detection, translation, and a source-grounded generative AI provider can be added when their backend and service configuration are available.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(title: const Text('About KSCOS')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          LuxeCard(
            backgroundColor: AppColors.charcoalCard,
            borderRadius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'One campus. A simpler day.',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.goldChampagne,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'KSCOS means KIOT Campus Super App. It was developed to make everyday campus services easier to discover and use.',
                  style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          for (final section in sections)
            ExpansionTile(
              title: Text(
                section.$1,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Text(
                  section.$2,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 16),
          Text(
            'PROJECT MILESTONES',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.goldChampagne,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'The original KSCOS start date, first implementation date, and first APK date could not be verified from the available Git history. Dated progress records document later implementation milestones. The Story of KSCOS presents those dates with their evidence and limitations.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 18),
          LuxeCard(
            backgroundColor: AppColors.charcoalCard,
            borderRadius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CreatorPortfolioLink(),
                const SizedBox(height: 6),
                const Text(
                  'B.E. student · Electronics and Computer Engineering · KIOT, Salem',
                  style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
