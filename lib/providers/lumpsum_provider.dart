import 'package:flutter/material.dart';
import '../models/lumpsum_model.dart';
import '../utils/calculations.dart';

class LumpsumProvider extends ChangeNotifier {
  LumpsumModel _model = LumpsumModel(
    principal: 100000,
    annualReturn: 12,
    years: 10,
  );

  LumpsumResult? _result;
  bool _showWords = false;
  bool _isLoading = false;

  // Getters
  LumpsumModel get model => _model;
  LumpsumResult? get result => _result;
  bool get showWords => _showWords;
  bool get isLoading => _isLoading;

  // Update model
  void updateModel({
    double? principal,
    double? annualReturn,
    int? years,
  }) {
    _model = LumpsumModel(
      principal: principal ?? _model.principal,
      annualReturn: annualReturn ?? _model.annualReturn,
      years: years ?? _model.years,
    );
    notifyListeners();
  }

  // Calculate Lumpsum
  void calculateLumpsum() {
    _isLoading = true;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 500), () {
      final calculation = CalculationUtils.calculateLumpsum(
        principal: _model.principal,
        annualReturn: _model.annualReturn,
        years: _model.years,
      );

      _result = LumpsumResult(
        finalAmount: calculation['finalAmount']!,
        wealthGained: calculation['wealthGained']!,
        principal: calculation['principal']!,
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