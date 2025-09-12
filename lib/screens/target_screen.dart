import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/target_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/colors.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';
import '../widgets/result_card.dart';
import '../utils/formatter.dart';
import '../utils/ads_manager.dart';

class TargetScreen extends StatefulWidget {
  const TargetScreen({super.key});

  @override
  State<TargetScreen> createState() => _TargetScreenState();
}

class _TargetScreenState extends State<TargetScreen>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _targetController = TextEditingController(text: '5000000');
  final _yearsController = TextEditingController(text: '15');
  final _returnController = TextEditingController(text: '12');
  final _scrollController = ScrollController();
  int _calculationCount = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _targetController.dispose();
    _yearsController.dispose();
    _returnController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final textScale = MediaQuery.of(context).textScaleFactor;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(width * 0.02),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.flag,
                color: Colors.white,
                size: width * 0.06,
              ),
            ),
            SizedBox(width: width * 0.03),
            Text(
              'Goal Calculator',
              style: TextStyle(
                fontSize: 16 * textScale,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: Consumer2<TargetProvider, SettingsProvider>(
        builder: (context, provider, settings, child) {
          return SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.all(width * 0.05),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    padding: EdgeInsets.all(width * 0.05),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Financial Goal Planning',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: width * 0.045,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: height * 0.005),
                              Text(
                                'Calculate required investment for your goals',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: width * 0.035,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.all(width * 0.04),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.track_changes,
                            color: Colors.white,
                            size: width * 0.08,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  // Input Card
                  Container(
                    padding: EdgeInsets.all(width * 0.06),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Goal Details',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: width * 0.05,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: height * 0.02),

                        CustomInput(
                          label: 'Target Amount',
                          controller: _targetController,
                          prefix: '₹',
                          keyboardType: TextInputType.number,
                          isCurrency: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter target amount';
                            }
                            final amount =
                            IndianFormatter.parseCurrency(value);
                            if (amount <= 0) {
                              return 'Target amount must be greater than 0';
                            }
                            if (amount > 1000000000) {
                              return 'Target amount too large (max ₹100 crore)';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: height * 0.02),

                        CustomInput(
                          label: 'Time to Achieve Goal',
                          controller: _yearsController,
                          suffix: 'Years',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter time period';
                            }
                            final years = int.tryParse(value);
                            if (years == null || years <= 0) {
                              return 'Time period must be greater than 0';
                            }
                            if (years > 50) {
                              return 'Time period too long (max 50 years)';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: height * 0.02),

                        CustomInput(
                          label: 'Expected Annual Return Rate',
                          controller: _returnController,
                          suffix: '%',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter return rate';
                            }
                            final rate = double.tryParse(value);
                            if (rate == null || rate <= 0) {
                              return 'Return rate must be greater than 0';
                            }
                            if (rate > 50) {
                              return 'Return rate too high (max 50%)';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: height * 0.03),

                        // Investment Type Toggle
                        Container(
                          padding: EdgeInsets.all(width * 0.05),
                          decoration: BoxDecoration(
                            color: AppColors.inputBackground.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: provider.model.isSIP
                                  ? AppColors.accent.withOpacity(0.5)
                                  : AppColors.secondary.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.settings,
                                    color: AppColors.textSecondary,
                                    size: width * 0.045,
                                  ),
                                  SizedBox(width: width * 0.02),
                                  Text(
                                    'Investment Method',
                                    style: TextStyle(
                                      fontSize: width * 0.035,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: height * 0.015),
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () =>
                                          provider.updateModel(isSIP: true),
                                      child: Container(
                                        padding: EdgeInsets.all(width * 0.04),
                                        decoration: BoxDecoration(
                                          color: provider.model.isSIP
                                              ? AppColors.accent.withOpacity(0.2)
                                              : Colors.transparent,
                                          borderRadius:
                                          BorderRadius.circular(12),
                                          border: Border.all(
                                            color: provider.model.isSIP
                                                ? AppColors.accent
                                                : AppColors.textMuted
                                                .withOpacity(0.3),
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.trending_up,
                                              size: width * 0.07,
                                              color: provider.model.isSIP
                                                  ? AppColors.accent
                                                  : AppColors.textMuted,
                                            ),
                                            SizedBox(height: height * 0.005),
                                            Text(
                                              'Monthly SIP',
                                              style: TextStyle(
                                                fontSize: width * 0.035,
                                                color: provider.model.isSIP
                                                    ? AppColors.accent
                                                    : AppColors.textMuted,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: width * 0.03),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () =>
                                          provider.updateModel(isSIP: false),
                                      child: Container(
                                        padding: EdgeInsets.all(width * 0.04),
                                        decoration: BoxDecoration(
                                          color: !provider.model.isSIP
                                              ? AppColors.secondary
                                              .withOpacity(0.2)
                                              : Colors.transparent,
                                          borderRadius:
                                          BorderRadius.circular(12),
                                          border: Border.all(
                                            color: !provider.model.isSIP
                                                ? AppColors.secondary
                                                : AppColors.textMuted
                                                .withOpacity(0.3),
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.account_balance_wallet,
                                              size: width * 0.07,
                                              color: !provider.model.isSIP
                                                  ? AppColors.secondary
                                                  : AppColors.textMuted,
                                            ),
                                            SizedBox(height: height * 0.005),
                                            Text(
                                              'One-time Lumpsum',
                                              style: TextStyle(
                                                fontSize: width * 0.035,
                                                color: !provider.model.isSIP
                                                    ? AppColors.secondary
                                                    : AppColors.textMuted,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: height * 0.03),

                        CustomButton(
                          text: 'Calculate Investment',
                          onPressed: () => _calculateTarget(provider,settings),
                          isLoading: provider.isLoading,
                          icon: Icons.calculate_outlined,
                          width: double.infinity,
                        ),
                      ],
                    ),
                  ),

                  // Results Section
                  if (provider.result != null) ...[
                    SizedBox(height: height * 0.03),

                    // Format Toggle
                    Container(
                      padding: EdgeInsets.all(width * 0.05),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.accent.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(width * 0.02),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.format_quote,
                              color: AppColors.accent,
                              size: width * 0.05,
                            ),
                          ),
                          SizedBox(width: width * 0.03),
                          Expanded(
                            child: Text(
                              'Show Amount in Words',
                              style: TextStyle(
                                fontSize: width * 0.04,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Switch(
                            value: provider.showWords,
                            onChanged: (_) => provider.toggleWords(),
                            activeColor: AppColors.accent,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: height * 0.02),

                    ResultCard(
                      title: 'Goal Achievement Plan',
                      showWords: provider.showWords,
                      items: [
                        ResultItem(
                          label: provider.result!.isSIP
                              ? 'Required Monthly SIP'
                              : 'Required Lumpsum Investment',
                          value: provider.result!.requiredAmount,
                          icon: provider.result!.isSIP
                              ? Icons.trending_up_outlined
                              : Icons.account_balance_wallet_outlined,
                        ),
                        ResultItem(
                          label: 'Total Investment Needed',
                          value: provider.result!.totalInvestment,
                          icon: Icons.payments_outlined,
                        ),
                        ResultItem(
                          label: 'Target Amount',
                          value: provider.result!.targetAmount,
                          icon: Icons.flag_outlined,
                        ),
                      ],
                    ),
                  ],

                  SizedBox(height: height * 0.1), // Bottom padding
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _calculateTarget(TargetProvider provider, SettingsProvider settings) {
    if (_formKey.currentState!.validate()) {
      final targetAmount =
      IndianFormatter.parseCurrency(_targetController.text);
      final years = int.tryParse(_yearsController.text) ?? 15;
      final returnRate = double.tryParse(_returnController.text) ?? 12;

      provider.updateModel(
        targetAmount: targetAmount,
        years: years,
        annualReturn: returnRate,
      );

      provider.calculateTarget();

      // Scroll to results
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      });
      if (!settings.isPremium) {
        _calculationCount++;
        if (_calculationCount >= 2) {
          AdsManager.instance.showRewardedAd(context);
          _calculationCount = 0;
        }
      }
    }
  }
}

