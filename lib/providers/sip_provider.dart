import 'package:flutter/material.dart';
import '../models/sip_model.dart';
import '../utils/calculations.dart';

class SIPProvider extends ChangeNotifier {
  SIPModel _model = SIPModel(
    monthlyAmount: 5000,
    annualReturn: 12,
    years: 10,
  );

  SIPResult? _result;
  bool _showWords = false;
  bool _isLoading = false;

  // Getters
  SIPModel get model => _model;
  SIPResult? get result => _result;
  bool get showWords => _showWords;
  bool get isLoading => _isLoading;

  // Update model
  void updateModel({
    double? monthlyAmount,
    double? annualReturn,
    int? years,
    double? stepUp,
    bool? isStepUp,
  }) {
    _model = SIPModel(
      monthlyAmount: monthlyAmount ?? _model.monthlyAmount,
      annualReturn: annualReturn ?? _model.annualReturn,
      years: years ?? _model.years,
      stepUp: stepUp ?? _model.stepUp,
      isStepUp: isStepUp ?? _model.isStepUp,
    );
    notifyListeners();
  }

  // Calculate SIP
  void calculateSIP() {
    _isLoading = true;
    notifyListeners();

    // Simulate loading delay
    Future.delayed(const Duration(milliseconds: 500), () {
      final calculation = CalculationUtils.calculateSIP(
        monthlyAmount: _model.monthlyAmount,
        annualReturn: _model.annualReturn,
        years: _model.years,
        stepUp: _model.isStepUp ? _model.stepUp : 0,
      );

      _result = SIPResult(
        finalAmount: calculation['finalAmount']!,
        totalInvested: calculation['totalInvested']!,
        wealthGained: calculation['wealthGained']!,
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