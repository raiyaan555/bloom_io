class TargetModel {
  final double targetAmount;
  final int years;
  final double annualReturn; // in percentage
  final bool isSIP; // true => SIP, false => Lumpsum

  TargetModel({
    required this.targetAmount,
    required this.years,
    required this.annualReturn,
    this.isSIP = true, // default SIP
  });

  TargetModel copyWith({
    double? targetAmount,
    int? years,
    double? annualReturn,
    bool? isSIP,
  }) {
    return TargetModel(
      targetAmount: targetAmount ?? this.targetAmount,
      years: years ?? this.years,
      annualReturn: annualReturn ?? this.annualReturn,
      isSIP: isSIP ?? this.isSIP,
    );
  }
}

/// Result model for Target calculations
class TargetResult {
  final double requiredAmount;   // Either SIP per month or Lumpsum amount
  final double totalInvestment;  // Total amount invested
  final double targetAmount;     // Final target goal
  final bool isSIP;              // true => SIP, false => Lumpsum

  TargetResult({
    required this.requiredAmount,
    required this.totalInvestment,
    required this.targetAmount,
    required this.isSIP,
  });
}
