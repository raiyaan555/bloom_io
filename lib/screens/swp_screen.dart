import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/swp_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/colors.dart';
import '../utils/formatter.dart';
import '../utils/ads_manager.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';
import '../widgets/result_card.dart';

class SWPScreen extends StatefulWidget {
  const SWPScreen({super.key});

  @override
  State<SWPScreen> createState() => _SWPScreenState();
}

class _SWPScreenState extends State<SWPScreen>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _investmentController = TextEditingController(text: '1000000');
  final _withdrawalController = TextEditingController(text: '25000');
  final _returnController = TextEditingController(text: '12');
  final _yearsController = TextEditingController(text: '5');
  final _scrollController = ScrollController();

  int _calculationCount = 0; // track how many times user calculated

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _investmentController.dispose();
    _withdrawalController.dispose();
    _returnController.dispose();
    _yearsController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // MediaQuery values
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(width * 0.02),
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.circular(width * 0.02),
              ),
              child: Icon(Icons.call_received,
                  color: Colors.white, size: width * 0.06),
            ),
            SizedBox(width: width * 0.03),
            Text(
              'SWP Calculator',
              style: TextStyle(fontSize: width * 0.045),
            ),
          ],
        ),
      ),
      body: Consumer2<SWPProvider, SettingsProvider>(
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
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(width * 0.04),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Systematic Withdrawal Plan',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: width * 0.045,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: height * 0.005),
                              Text(
                                'Regular income from your investments',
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
                            borderRadius: BorderRadius.circular(width * 0.03),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_outlined,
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
                      borderRadius: BorderRadius.circular(width * 0.05),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: width * 0.05,
                          offset: Offset(0, height * 0.01),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Withdrawal Plan Details',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: width * 0.05,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: height * 0.025),

                        // Initial Investment
                        CustomInput(
                          label: 'Initial Investment',
                          controller: _investmentController,
                          prefix: '₹',
                          keyboardType: TextInputType.number,
                          isCurrency: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter initial investment';
                            }
                            final amount =
                            IndianFormatter.parseCurrency(value);
                            if (amount <= 0) {
                              return 'Amount must be greater than 0';
                            }
                            if (amount > 1000000000) {
                              return 'Amount too large (max ₹100 crore)';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: height * 0.02),

                        // Monthly Withdrawal
                        CustomInput(
                          label: 'Monthly Withdrawal Amount',
                          controller: _withdrawalController,
                          prefix: '₹',
                          keyboardType: TextInputType.number,
                          isCurrency: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter withdrawal amount';
                            }
                            final amount =
                            IndianFormatter.parseCurrency(value);
                            if (amount <= 0) {
                              return 'Amount must be greater than 0';
                            }
                            final investmentAmount =
                            IndianFormatter.parseCurrency(
                                _investmentController.text);
                            if (amount > investmentAmount / 12) {
                              return 'Monthly withdrawal too high';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: height * 0.02),

                        // Return Rate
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
                        SizedBox(height: height * 0.02),

                        // Period
                        CustomInput(
                          label: 'Withdrawal Period',
                          controller: _yearsController,
                          suffix: 'Years',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter withdrawal period';
                            }
                            final years = int.tryParse(value);
                            if (years == null || years <= 0) {
                              return 'Period must be greater than 0';
                            }
                            if (years > 50) {
                              return 'Period too long (max 50 years)';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: height * 0.03),

                        // Button
                        CustomButton(
                          text: 'Calculate SWP Plan',
                          onPressed: () =>
                              _calculateSWP(provider, settings.isPremium),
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

                    // Toggle
                    Container(
                      padding: EdgeInsets.all(width * 0.05),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(width * 0.04),
                        border: Border.all(
                          color: AppColors.warning.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(width * 0.02),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(width * 0.02),
                            ),
                            child: Icon(
                              Icons.format_quote,
                              color: AppColors.warning,
                              size: width * 0.06,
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
                            activeColor: AppColors.warning,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: height * 0.02),

                    // Result Card
                    ResultCard(
                      title: 'SWP Analysis Results',
                      showWords: provider.showWords,
                      items: [
                        ResultItem(
                          label: 'Remaining Balance',
                          value: provider.result!.finalBalance,
                          icon: Icons.account_balance_outlined,
                        ),
                        ResultItem(
                          label: 'Total Amount Withdrawn',
                          value: provider.result!.totalWithdrawn,
                          icon: Icons.call_received_outlined,
                        ),
                        ResultItem(
                          label: 'Interest Earned',
                          value: provider.result!.totalInterest,
                          icon: Icons.trending_up_outlined,
                        )
                      ],
                    ),
                  ],

                  SizedBox(height: height * 0.1),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _calculateSWP(SWPProvider provider, bool isPremium) {
    if (_formKey.currentState!.validate()) {
      final initialInvestment =
      IndianFormatter.parseCurrency(_investmentController.text);
      final monthlyWithdrawal =
      IndianFormatter.parseCurrency(_withdrawalController.text);
      final returnRate = double.tryParse(_returnController.text) ?? 12;
      final years = int.tryParse(_yearsController.text) ?? 5;

      provider.updateModel(
        initialInvestment: initialInvestment,
        monthlyWithdrawal: monthlyWithdrawal,
        annualReturn: returnRate,
        years: years,
      );

      provider.calculateSWP();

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

      // --- Ad Logic ---
      if (!isPremium) {
        _calculationCount++;
        if (_calculationCount >= 2) {
          AdsManager.instance.showRewardedAd(context);
          _calculationCount = 0; // reset after showing ad
        }
      }
    }
  }
}
