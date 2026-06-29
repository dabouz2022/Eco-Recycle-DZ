import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/recycling_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/connection_pill.dart';
import '../widgets/info_card.dart';
import '../widgets/redeem_button.dart';
import '../widgets/animated_background.dart';
import 'profile_page.dart';

class RecyclingHomePage extends StatelessWidget {
  const RecyclingHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecyclingProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final kDarkText = theme.colorScheme.onSurface;

    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent, // Important for background to show
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            langProvider.getText('app_title'),
            style: TextStyle(
              color: kDarkText,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          centerTitle: false,
          actions: [
            // Theme Toggle
            IconButton(
              icon: Icon(
                themeProvider.themeMode == ThemeMode.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
                color: kDarkText,
              ),
              onPressed: () =>
                  themeProvider.toggleTheme(!themeProvider.isDarkMode),
            ),
            // Language Toggle
            IconButton(
              icon: Text(
                langProvider.isArabic ? "EN" : "ع",
                style: TextStyle(
                  color: kDarkText,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              onPressed: () => langProvider.toggleLanguage(),
            ),
            // Info Button
            IconButton(
              icon: Icon(Icons.info_outline, color: kDarkText),
              onPressed: () => _showAppInfo(context, langProvider),
            ),
            // Profile Avatar
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor: theme.primaryColor.withOpacity(0.2),
                child: Icon(
                  Icons.person,
                  size: 20,
                  color: theme.primaryColor,
                ),
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. CONNECTION STATUS
              FadeInDown(
                duration: const Duration(milliseconds: 600),
                child: Center(
                  child: Column(
                    children: [
                      ConnectionPill(),
                      const SizedBox(height: 8),
                      Text(
                        provider.lastLog,
                        style: TextStyle(
                          fontSize: 10,
                          color: kDarkText.withOpacity(0.5),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // 2. TOTAL EARNINGS
              FadeInDown(
                delay: const Duration(milliseconds: 200),
                duration: const Duration(milliseconds: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      langProvider.getText('total_earnings'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: kDarkText.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "${provider.balancePoints}",
                          style: TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            "Pts",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor.withOpacity(0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // 3. INFO CARDS GRID
              Row(
                children: [
                  Expanded(
                    child: FadeInLeft(
                      delay: const Duration(milliseconds: 400),
                      child: InfoCard(
                        icon: Icons.refresh,
                        value: "${provider.itemsCount}",
                        label: langProvider.getText('recycled'),
                        unit: "Items",
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FadeInRight(
                      delay: const Duration(milliseconds: 400),
                      child: InfoCard(
                        icon: Icons.wifi_off,
                        value: "Off",
                        label: langProvider.getText('system_off'),
                        unit: "Status",
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // 5. REDEEM BUTTON
              FadeInUp(
                delay: const Duration(milliseconds: 600),
                child: const RedeemButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAppInfo(BuildContext context, LanguageProvider lang) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              lang.getText('info_title'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildInfoStep(context, "1", lang.getText('info_step_1')),
            _buildInfoStep(context, "2", lang.getText('info_step_2')),
            _buildInfoStep(context, "3", lang.getText('info_step_3')),
            _buildInfoStep(context, "4", lang.getText('info_step_4')),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoStep(BuildContext context, String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
            child: Text(
              number,
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
