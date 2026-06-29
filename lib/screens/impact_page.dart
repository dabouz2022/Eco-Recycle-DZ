import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/recycling_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/animated_background.dart';

class ImpactPage extends StatelessWidget {
  const ImpactPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecyclingProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);
    final theme = Theme.of(context);
    final kDarkText = theme.colorScheme.onSurface;

    // Level Logic
    int level = (provider.itemsCount / 20).floor() + 1;
    double progress = (provider.itemsCount % 20) / 20;
    String levelTitle = _getLevelTitle(level);

    // Fun Fact Logic
    String funFact = langProvider.getText('fun_fact_default');
    if (provider.energySaved > 0.5) {
      funFact =
          "${langProvider.getText('fun_fact_energy')} ${(provider.energySaved * 100).toInt()} ${langProvider.getText('times')}";
    }

    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            langProvider.getText('my_impact'),
            style: TextStyle(
              color: kDarkText,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: Icon(Icons.info_outline, color: kDarkText),
              onPressed: () => _showImpactInfo(context, langProvider),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 0. HEADER GRAPHIC
              FadeInDown(
                duration: const Duration(milliseconds: 800),
                child: Center(
                  child: Container(
                    height: 100,
                    width: 100,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.primaryColor.withOpacity(0.1),
                    ),
                    child: Icon(
                      Icons.emoji_nature,
                      size: 50,
                      color: theme.primaryColor,
                    ),
                  ),
                ),
              ),

              // 0. LEVEL PROGRESS
              FadeInDown(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.primaryColor,
                        theme.primaryColor.withOpacity(0.7)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: theme.primaryColor.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${langProvider.getText('level')} $level",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 24,
                                ),
                              ),
                              Text(
                                levelTitle,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.emoji_events,
                                color: Colors.white, size: 32),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      LinearPercentIndicator(
                        lineHeight: 8.0,
                        percent: progress,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        progressColor: Colors.white,
                        barRadius: const Radius.circular(10),
                        padding: EdgeInsets.zero,
                        animation: true,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${(progress * 100).toInt()}% to Level ${level + 1}",
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // 1. CIRCULAR STATS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ZoomIn(
                    delay: const Duration(milliseconds: 100),
                    child: _buildCircularStat(
                      context,
                      langProvider.getText('co2_saved'),
                      "${provider.co2Saved.toStringAsFixed(1)} kg",
                      0.7,
                      Colors.teal,
                    ),
                  ),
                  ZoomIn(
                    delay: const Duration(milliseconds: 200),
                    child: _buildCircularStat(
                      context,
                      langProvider.getText('energy'),
                      "${provider.energySaved.toStringAsFixed(1)} kWh",
                      0.5,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // FUN FACT CARD
              FadeInUp(
                delay: const Duration(milliseconds: 250),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: theme.dividerColor.withOpacity(0.1)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb,
                          color: Colors.amber, size: 30),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          funFact,
                          style: TextStyle(
                            color: kDarkText.withOpacity(0.8),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // 2. BADGES
              FadeInUp(
                delay: const Duration(milliseconds: 400),
                child: Text(
                  langProvider.getText('achievements'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kDarkText,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  FadeInUp(
                      delay: const Duration(milliseconds: 500),
                      child: _buildBadge(context, Icons.eco, "Starter", true)),
                  FadeInUp(
                      delay: const Duration(milliseconds: 600),
                      child: _buildBadge(context, Icons.star, "Recycler",
                          provider.itemsCount > 10)),
                  FadeInUp(
                      delay: const Duration(milliseconds: 700),
                      child: _buildBadge(context, Icons.bolt, "Energy Saver",
                          provider.itemsCount > 50)),
                  FadeInUp(
                      delay: const Duration(milliseconds: 800),
                      child: _buildBadge(context, Icons.water_drop,
                          "Ocean Hero", provider.itemsCount > 100)),
                  FadeInUp(
                      delay: const Duration(milliseconds: 900),
                      child: _buildBadge(
                          context, Icons.forest, "Tree Hugger", false)),
                  FadeInUp(
                      delay: const Duration(milliseconds: 1000),
                      child: _buildBadge(
                          context, Icons.workspace_premium, "Legend", false)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImpactInfo(BuildContext context, LanguageProvider lang) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lang.getText('impact_info_title')),
        content: Text(lang.getText('impact_info_body')),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  String _getLevelTitle(int level) {
    if (level < 2) return "Eco Rookie";
    if (level < 5) return "Recycling Scout";
    if (level < 10) return "Planet Guardian";
    return "Sustainability Legend";
  }

  Widget _buildCircularStat(BuildContext context, String label, String value,
      double percent, Color color,
      {double radius = 60}) {
    final theme = Theme.of(context);
    return Column(
      children: [
        CircularPercentIndicator(
          radius: radius,
          lineWidth: 10.0,
          percent: percent,
          center: Text(
            value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: radius * 0.25,
                color: theme.colorScheme.onSurface),
          ),
          progressColor: color,
          backgroundColor: color.withOpacity(0.1),
          circularStrokeCap: CircularStrokeCap.round,
          animation: true,
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildBadge(
      BuildContext context, IconData icon, String label, bool unlocked) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: unlocked ? const Color(0xFF4CAF50) : theme.cardColor,
            shape: BoxShape.circle,
            border: unlocked
                ? null
                : Border.all(color: Colors.grey.withOpacity(0.3)),
            boxShadow: unlocked
                ? [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Icon(
            unlocked ? icon : Icons.lock_outline,
            color: unlocked ? Colors.white : Colors.grey,
            size: 32,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: unlocked ? theme.colorScheme.onSurface : Colors.grey,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
