class Transaction {
  final String id;
  final DateTime date;
  final String type; // 'BOTTLE' or 'BAG'
  final double amount;

  Transaction({
    required this.id,
    required this.date,
    required this.type,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'type': type,
      'amount': amount,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      type: json['type'],
      amount: json['amount'],
    );
  }
}
