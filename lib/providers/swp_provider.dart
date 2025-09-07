import 'package:flutter/material.dart';
import '../models/swp_model.dart';
import '../utils/calculations.dart';

class SWPProvider extends ChangeNotifier {
  SWPModel _model = SWPModel(
    initialInvestment: 1000000,
    monthlyWithdrawal: 25000,
    annualReturn: 12,
    years: 5,
  );

  SWPResult? _result;
  bool _showWords = false;
  bool _isLoading = false;

  // Getters
  SWPModel get model => _model;
  SWPResult? get result => _result;
  bool get showWords => _showWords;
  bool get isLoading => _isLoading;

  // Update model
  void updateModel({
    double? initialInvestment,
    double? monthlyWithdrawal,
    double? annualReturn,
    int? years,
  }) {
    _model = SWPModel(
      initialInvestment: initialInvestment ?? _model.initialInvestment,
      monthlyWithdrawal: monthlyWithdrawal ?? _model.monthlyWithdrawal,
      annualReturn: annualReturn ?? _model.annualReturn,
      years: years ?? _model.years,
    );
    notifyListeners();
  }

  // Calculate SWP
  void calculateSWP() {
    _isLoading = true;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 500), () {
      final calculation = CalculationUtils.calculateSWP(
        initialInvestment: _model.initialInvestment,
        monthlyWithdrawal: _model.monthlyWithdrawal,
        annualReturn: _model.annualReturn,
        years: _model.years,
      );

      _result = SWPResult(
        finalBalance: calculation['finalBalance'],
        totalWithdrawn: calculation['totalWithdrawn'],
        totalInterest: calculation['totalInterest'],
        monthsSustained: calculation['monthsSustained'],
      );

      _isLoading = false;
      notifyListeners();
    });
  }

  // Toggle words display
  void toggleWords() {
    _showWords = !_showWords;
    notifyListeners();
  }

  // Clear results
  void clearResults() {
    _result = null;
    notifyListeners();
  }
}