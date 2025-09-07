class LumpsumModel {
  final double principal;
  final double annualReturn; // in percentage
  final int years;

  LumpsumModel({
    required this.principal,
    required this.annualReturn,
    required this.years,
  });

  // For easy cloning/updating
  LumpsumModel copyWith({
    double? principal,
    double? annualReturn,
    int? years,
  }) {
    return LumpsumModel(
      principal: principal ?? this.principal,
      annualReturn: annualReturn ?? this.annualReturn,
      years: years ?? this.years,
    );
  }
}

/// Holds the calculated results
class LumpsumResult {
  final double finalAmount;
  final double wealthGained;
  final double principal;

  LumpsumResult({
    required this.finalAmount,
    required this.wealthGained,
    required this.principal,
  });
}
