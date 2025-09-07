class SIPModel {
  final double monthlyAmount;
  final double annualReturn; // in percentage
  final int years;
  final double stepUp; // extra percentage increase each year
  final bool isStepUp; // flag for enabling step-up SIP

  SIPModel({
    required this.monthlyAmount,
    required this.annualReturn,
    required this.years,
    this.stepUp = 0,
    this.isStepUp = false,
  });

  // Helper for immutability
  SIPModel copyWith({
    double? monthlyAmount,
    double? annualReturn,
    int? years,
    double? stepUp,
    bool? isStepUp,
  }) {
    return SIPModel(
      monthlyAmount: monthlyAmount ?? this.monthlyAmount,
      annualReturn: annualReturn ?? this.annualReturn,
      years: years ?? this.years,
      stepUp: stepUp ?? this.stepUp,
      isStepUp: isStepUp ?? this.isStepUp,
    );
  }
}

/// Holds SIP calculation results
class SIPResult {
  final double finalAmount;
  final double totalInvested;
  final double wealthGained;

  SIPResult({
    required this.finalAmount,
    required this.totalInvested,
    required this.wealthGained,
  });
}
