class SWPModel {
  final double initialInvestment;
  final double monthlyWithdrawal;
  final double annualReturn; // in percentage
  final int years;

  SWPModel({
    required this.initialInvestment,
    required this.monthlyWithdrawal,
    required this.annualReturn,
    required this.years,
  });

  // Helper for immutability
  SWPModel copyWith({
    double? initialInvestment,
    double? monthlyWithdrawal,
    double? annualReturn,
    int? years,
  }) {
    return SWPModel(
      initialInvestment: initialInvestment ?? this.initialInvestment,
      monthlyWithdrawal: monthlyWithdrawal ?? this.monthlyWithdrawal,
      annualReturn: annualReturn ?? this.annualReturn,
      years: years ?? this.years,
    );
  }
}

/// Holds SWP calculation results
class SWPResult {
  final double finalBalance;
  final double totalWithdrawn;
  final double totalInterest;
  final int monthsSustained;

  SWPResult({
    required this.finalBalance,
    required this.totalWithdrawn,
    required this.totalInterest,
    required this.monthsSustained,
  });
}
