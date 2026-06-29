import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recycling_provider.dart';

class RedeemButton extends StatelessWidget {
  const RedeemButton({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecyclingProvider>(context);
    final balanceDZD = provider.balanceDZD;
    const minWithdrawalDZD = 200.0;
    final canRedeem = balanceDZD >= minWithdrawalDZD;

    final theme = Theme.of(context);
    final kPrimaryGreen = theme.primaryColor;
    final kDarkGreen = theme.colorScheme.secondary;

    return GestureDetector(
      onTap: canRedeem ? () => _showRedeemDialog(context, provider) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 90, // Slightly taller for extra text
        decoration: BoxDecoration(
          gradient: canRedeem
              ? LinearGradient(
                  colors: [kPrimaryGreen, kDarkGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : LinearGradient(
                  colors: [Colors.grey.shade300, Colors.grey.shade400]),
          borderRadius: BorderRadius.circular(24),
          boxShadow: canRedeem
              ? [
                  BoxShadow(
                    color: kPrimaryGreen.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  )
                ]
              : [],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(4),
              child: Image.asset(
                'assets/images/algerie_poste_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.account_balance, color: Colors.blue),
              ),
            ),
            const SizedBox(width: 16),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  canRedeem
                      ? "Redeem ${balanceDZD.toStringAsFixed(0)} DZD"
                      : "Min Withdrawal: 200 DZD",
                  style: TextStyle(
                    color: canRedeem ? Colors.white : Colors.grey[600],
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  "10 Pts = 3 DZD",
                  style: TextStyle(
                    color: canRedeem
                        ? Colors.white.withOpacity(0.9)
                        : Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (canRedeem) ...[
              const SizedBox(width: 16),
              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18)
            ]
          ],
        ),
      ),
    );
  }

  void _showRedeemDialog(BuildContext context, RecyclingProvider provider) {
    final theme = Theme.of(context);
    final kPrimaryGreen = theme.primaryColor;
    final kCardBg = theme.colorScheme.surface;
    final kDarkText = theme.colorScheme.onSurface;

    final ccpController = TextEditingController();
    final cleController = TextEditingController();

    showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (ctx) => Padding(
              padding:
                  EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(30)),
                ),
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.yellow[700]!.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.all(10),
                        child:
                            Image.asset('assets/images/algerie_poste_logo.png'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        "Cash Out to CCP",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: kDarkText),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        "Enter your Algérie Poste details",
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // CCP Input
                    TextField(
                      controller: ccpController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: kDarkText),
                      decoration: InputDecoration(
                        labelText: "CCP Account Number",
                        labelStyle:
                            TextStyle(color: kDarkText.withOpacity(0.6)),
                        prefixIcon: Icon(Icons.account_balance_wallet_outlined,
                            color: kDarkText.withOpacity(0.6)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              BorderSide(color: kDarkText.withOpacity(0.2)),
                        ),
                        filled: true,
                        fillColor: theme.scaffoldBackgroundColor,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Clé Input
                    TextField(
                      controller: cleController,
                      keyboardType: TextInputType.number,
                      maxLength: 2,
                      style: TextStyle(color: kDarkText),
                      decoration: InputDecoration(
                        labelText: "Clé (Key)",
                        labelStyle:
                            TextStyle(color: kDarkText.withOpacity(0.6)),
                        prefixIcon: Icon(Icons.vpn_key_outlined,
                            color: kDarkText.withOpacity(0.6)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              BorderSide(color: kDarkText.withOpacity(0.2)),
                        ),
                        filled: true,
                        fillColor: theme.scaffoldBackgroundColor,
                        counterText: "",
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          if (ccpController.text.isNotEmpty &&
                              cleController.text.isNotEmpty) {
                            // Cash out all points corresponding to the balance
                            // Since we are redeeming everything above threshold
                            // Or we could make it a fixed amount.
                            // For now, let's redeem the current balance value in points.
                            // Reverse conversion: DZD / 0.3 = Points
                            // But simpler: just pass the points needed to redeem the DZD shown.
                            // Actually, provider.cashOut takes points.
                            // Let's redeem 200 DZD worth of points (667 pts) or all?
                            // The prompt implies "min withdrawal is 200", usually means you can withdraw more.
                            // Let's withdraw the full available balance for now as per previous logic.

                            int pointsToRedeem = provider.balancePoints;
                            provider.cashOut(pointsToRedeem);

                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      "Transfer of ${provider.balanceDZD.toStringAsFixed(2)} DZD Requested!")),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("Please fill in all fields")),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryGreen,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          elevation: 5,
                          shadowColor: kPrimaryGreen.withOpacity(0.4),
                        ),
                        child: const Text("Confirm Transfer",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ));
  }
}
