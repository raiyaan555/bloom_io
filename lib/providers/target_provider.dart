import 'package:flutter/material.dart';
import '../models/target_model.dart';
import '../utils/calculations.dart';

class TargetProvider extends ChangeNotifier {
  TargetModel _model = TargetModel(
    targetAmount: 5000000,
    years: 15,
    annualReturn: 12,
  );

  TargetResult? _result;
  bool _showWords = false;
  bool _isLoading = false;

  // Getters
  TargetModel get model => _model;
  TargetResult? get result => _result;
  bool get showWords => _showWords;
  bool get isLoading => _isLoading;

  // Update model
  void updateModel({
    double? targetAmount,
    int? years,
    double? annualReturn,
    bool? isSIP,
  }) {
    _model = TargetModel(
      targetAmount: targetAmount ?? _model.targetAmount,
      years: years ?? _model.years,
      annualReturn: annualReturn ?? _model.annualReturn,
      isSIP: isSIP ?? _model.isSIP,
    );
    notifyListeners();
  }

  // Calculate Target
  void calculateTarget() {
    _isLoading = true;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (_model.isSIP) {
        final calculation = CalculationUtils.calculateTargetSIP(
          targetAmount: _model.targetAmount,
          years: _model.years,
          annualReturn: _model.annualReturn,
        );

        _result = TargetResult(
          requiredAmount: calculation['requiredMonthlySIP']!,
          totalInvestment: calculation['totalInvestment']!,
          targetAmount: calculation['targetAmount']!,
          isSIP: true,
        );
      } else {
        final calculation = CalculationUtils.calculateTargetLumpsum(
          targetAmount: _model.targetAmount,
          years: _model.years,
          annualReturn: _model.annualReturn,
        );

        _result = TargetResult(
          requiredAmount: calculation['requiredLumpsum']!,
          totalInvestment: calculation['requiredLumpsum']!,
          targetAmount: calculation['targetAmount']!,
          isSIP: false,
        );
      }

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