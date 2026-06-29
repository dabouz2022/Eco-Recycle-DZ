import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recycling_provider.dart';

class ConnectionPill extends StatelessWidget {
  const ConnectionPill({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecyclingProvider>(context);
    final isConnected = provider.isConnected;

    final theme = Theme.of(context);
    final kEcoGreen = theme.primaryColor;
    final kDarkText = theme.colorScheme.onSurface;
    final kCardBg = theme.colorScheme.surface;

    return GestureDetector(
      onTap: isConnected ? null : provider.connect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isConnected ? kEcoGreen.withOpacity(0.15) : kCardBg,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color:
                isConnected ? kEcoGreen.withOpacity(0.5) : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: isConnected ? kEcoGreen : Colors.grey.shade400,
                shape: BoxShape.circle,
                boxShadow: isConnected
                    ? [
                        BoxShadow(
                            color: kEcoGreen.withOpacity(0.4),
                            blurRadius: 6,
                            spreadRadius: 1)
                      ]
                    : [],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isConnected ? "Online" : "Connect",
              style: TextStyle(
                color: isConnected ? kDarkText : Colors.grey.shade600,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
