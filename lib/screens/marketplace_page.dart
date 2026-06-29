import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/recycling_provider.dart';

class MarketplacePage extends StatelessWidget {
  const MarketplacePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecyclingProvider>(context);
    final theme = Theme.of(context);
    final kBackground = theme.scaffoldBackgroundColor;
    final kDarkText = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Marketplace",
          style: TextStyle(
            color: kDarkText,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(24),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.8,
        children: [
          FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: _buildCard(
                  context,
                  provider,
                  "Flexy 100 Pts",
                  "Mobilis / Djezzy / Ooredoo",
                  Icons.phone_android,
                  Colors.purple,
                  100)),
          FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: _buildCard(
                  context,
                  provider,
                  "Donate 50 Pts",
                  "Clean Algiers Beaches",
                  Icons.volunteer_activism,
                  Colors.redAccent,
                  50)),
          FadeInUp(
              delay: const Duration(milliseconds: 300),
              child: _buildCard(context, provider, "20% Off Ardis",
                  "Grocery Coupon", Icons.shopping_cart, Colors.blue, 200)),
          FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: _buildCard(context, provider, "Cinema Ticket",
                  "Ibn Khaldoun", Icons.movie, Colors.orange, 500)),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, RecyclingProvider provider,
      String title, String subtitle, IconData icon, Color color, int cost) {
    final canAfford = provider.balancePoints >= cost;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: theme.textTheme.bodySmall!.color,
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canAfford
                    ? () {
                        provider.cashOut(cost);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Redeemed $title!")),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  disabledBackgroundColor: Colors.grey[300],
                ),
                child: Text(
                  "$cost Pts",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
