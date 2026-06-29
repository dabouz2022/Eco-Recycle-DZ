import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/recycling_provider.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecyclingProvider>(context);
    final transactions = provider.transactions;
    final kBackground = const Color(0xFFF9F7F3);
    final kDarkText = const Color(0xFF1B5E20);
    final kCardBg = const Color(0xFFFFFFFF);

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                )
              ],
            ),
            child: Icon(Icons.arrow_back_ios_new, color: kDarkText, size: 18),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Transaction History",
          style: TextStyle(
            color: kDarkText,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: transactions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    "No transactions yet.",
                    style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 16,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                final isRedeem = transaction.type == 'REDEEM';
                final isBottle = transaction.type == 'BOTTLE';

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: kCardBg,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isRedeem
                              ? Colors.orange.withOpacity(0.1)
                              : (isBottle
                                  ? Colors.blue.withOpacity(0.1)
                                  : Colors.green.withOpacity(0.1)),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isRedeem
                              ? Icons.wallet_giftcard_rounded
                              : (isBottle
                                  ? Icons.local_drink_rounded
                                  : Icons.shopping_bag_rounded),
                          color: isRedeem
                              ? Colors.orange
                              : (isBottle ? Colors.blue : Colors.green),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isRedeem
                                ? "Redeemed Points"
                                : (isBottle
                                    ? "Recycled Bottle"
                                    : "Recycled Bag"),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: kDarkText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMM d, y • h:mm a')
                                .format(transaction.date),
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        "${isRedeem ? '-' : '+'}${transaction.amount.toStringAsFixed(0)}",
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: isRedeem ? Colors.orange : kDarkText,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
