// One bank account, as the API sends it
class Account {
  Account.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        name = json['name'],
        balance = json['balance'];

  final String id;
  final String name;
  final int balance;
}

// One transfer from the history. reason is null when it worked.
class Transfer {
  Transfer.fromJson(Map<String, dynamic> json)
      : from = json['from'],
        to = json['to'],
        amount = json['amount'],
        fee = json['fee'],
        reason = json['reason'];

  final String from;
  final String to;
  final int amount;
  final int fee;
  final String? reason;

  bool get worked => reason == null;
}

// Turns 250000 into "250,000 RWF"
String rwf(int amount) {
  final digits = amount.toString();
  final withCommas = digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (match) => ',');
  return '$withCommas RWF';
}

// Turns "Aline Uwase" into "AU"
String initials(String name) {
  return name.split(' ').take(2).map((word) => word[0]).join();
}

// The same fee rule as the backend. The app only uses it to show the fee early.
int calculateFee(int amount) => amount > 10000 ? amount ~/ 100 : 0;