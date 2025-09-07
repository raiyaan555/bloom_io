import 'dart:math';

class CalculationUtils {
  /// Calculate SIP returns
  static Map<String, double> calculateSIP({
    required double monthlyAmount,
    required double annualReturn,
    required int years,
    double stepUp = 0,
  }) {
    double monthlyRate = pow(1 + annualReturn / 100, 1 / 12) - 1;
    int totalMonths = years * 12;

    if (stepUp == 0) {
      // Regular SIP
      double finalAmount = monthlyAmount *
          (pow(1 + monthlyRate, totalMonths) - 1) / monthlyRate *
          (1 + monthlyRate);
      double totalInvested = monthlyAmount * totalMonths;
      double wealthGained = finalAmount - totalInvested;

      return {
        'finalAmount': finalAmount,
        'totalInvested': totalInvested,
        'wealthGained': wealthGained,
      };
    } else {
      // Step-up SIP
      double finalAmount = 0;
      double totalInvested = 0;
      double currentSIP = monthlyAmount;

      for (int year = 0; year < years; year++) {
        for (int month = 0; month < 12; month++) {
          int remainingMonths = totalMonths - (year * 12 + month);
          double installmentFV = currentSIP * pow(1 + monthlyRate, remainingMonths);
          finalAmount += installmentFV;
          totalInvested += currentSIP;
        }
        currentSIP = currentSIP * (1 + stepUp / 100);
      }

      double wealthGained = finalAmount - totalInvested;

      return {
        'finalAmount': finalAmount,
        'totalInvested': totalInvested,
        'wealthGained': wealthGained,
      };
    }
  }

  /// Calculate Lumpsum returns
  static Map<String, double> calculateLumpsum({
    required double principal,
    required double annualReturn,
    required int years,
  }) {
    double finalAmount = principal * pow(1 + annualReturn / 100, years);
    double wealthGained = finalAmount - principal;

    return {
      'finalAmount': finalAmount,
      'wealthGained': wealthGained,
      'principal': principal,
    };
  }

  /// Calculate Target SIP
  static Map<String, double> calculateTargetSIP({
    required double targetAmount,
    required int years,
    required double annualReturn,
  }) {
    double monthlyRate = pow(1 + annualReturn / 100, 1 / 12) - 1;
    int totalMonths = years * 12;

    double requiredMonthlySIP = targetAmount /
        (((pow(1 + monthlyRate, totalMonths) - 1) / monthlyRate) * (1 + monthlyRate));
    double totalInvestment = requiredMonthlySIP * totalMonths;

    return {
      'requiredMonthlySIP': requiredMonthlySIP,
      'totalInvestment': totalInvestment,
      'targetAmount': targetAmount,
    };
  }

  /// Calculate Target Lumpsum
  static Map<String, double> calculateTargetLumpsum({
    required double targetAmount,
    required int years,
    required double annualReturn,
  }) {
    double requiredLumpsum = targetAmount / pow(1 + annualReturn / 100, years);

    return {
      'requiredLumpsum': requiredLumpsum,
      'targetAmount': targetAmount,
    };
  }

  /// Calculate SWP
  static Map<String, dynamic> calculateSWP({
    required double initialInvestment,
    required double monthlyWithdrawal,
    required double annualReturn,
    required int years,
  }) {
    double monthlyRate = pow(1 + annualReturn / 100, 1 / 12) - 1;
    int totalMonths = years * 12;

    double balance = initialInvestment;
    double totalWithdrawn = 0;
    double totalInterest = 0;
    int monthsSustained = 0;

    for (int month = 1; month <= totalMonths; month++) {
      double interestThisMonth = balance * monthlyRate;
      balance += interestThisMonth;
      totalInterest += interestThisMonth;

      if (balance >= monthlyWithdrawal) {
        balance -= monthlyWithdrawal;
        totalWithdrawn += monthlyWithdrawal;
        monthsSustained = month;
      } else if (balance > 0) {
        totalWithdrawn += balance;
        balance = 0;
        monthsSustained = month;
        break;
      } else {
        break;
      }
    }

    return {
      'finalBalance': balance,
      'totalWithdrawn': totalWithdrawn,
      'totalInterest': totalInterest,
      'monthsSustained': monthsSustained,
    };
  }
}