import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sip_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/colors.dart';
import '../utils/formatter.dart'; // contains IndianFormatter
import '../utils/ads_manager.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';
import '../widgets/result_card.dart';

class SIPScreen extends StatefulWidget {
  const SIPScreen({super.key});

  @override
  State<SIPScreen> createState() => _SIPScreenState();
}

class _SIPScreenState extends State<SIPScreen>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _monthlyController = TextEditingController(text: '5000');
  final _returnController = TextEditingController(text: '12');
  final _yearsController = TextEditingController(text: '10');
  final _stepUpController = TextEditingController(text: '10');
  final _scrollController = ScrollController();

  int _calculationCount = 0; // Track how many times user calculated

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _monthlyController.dispose();
    _returnController.dispose();
    _yearsController.dispose();
    _stepUpController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(w * 0.02),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(w * 0.02),
              ),
              child: Icon(Icons.trending_up,
                  color: Colors.white, size: w * 0.05),
            ),
            SizedBox(width: w * 0.03),
            Text(
              'SIP Calculator',
              style: TextStyle(fontSize: w * 0.045),
            ),
          ],
        ),
      ),
      body: Consumer2<SIPProvider, SettingsProvider>(
        builder: (context, provider, settingsProvider, child) {
          final isPremium = settingsProvider.isPremium;

          return SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.all(w * 0.05),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    padding: EdgeInsets.all(w * 0.05),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(w * 0.04),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Systematic Investment Plan',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: w * 0.045,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: h * 0.005),
                              Text(
                                'Invest regularly and grow your wealth',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: w * 0.035,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.all(w * 0.04),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(w * 0.03),
                          ),
                          child: Icon(Icons.savings,
                              color: Colors.white, size: w * 0.08),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: h * 0.03),

                  // Input Card
                  Container(
                    padding: EdgeInsets.all(w * 0.06),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(w * 0.05),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: w * 0.05,
                          offset: Offset(0, h * 0.01),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Investment Details',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: w * 0.05,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: h * 0.025),

                        // Monthly amount
                        CustomInput(
                          label: 'Monthly Investment Amount',
                          controller: _monthlyController,
                          prefix: '₹',
                          keyboardType: TextInputType.number,
                          isCurrency: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter monthly amount';
                            }
                            final amount = IndianFormatter.parseCurrency(value);
                            if (amount <= 0) {
                              return 'Amount must be greater than 0';
                            }
                            if (amount > 10000000) {
                              return 'Amount too large (max ₹1 crore)';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: h * 0.02),

                        // Annual return
                        CustomInput(
                          label: 'Expected Annual Return Rate',
                          controller: _returnController,
                          suffix: '%',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter return rate';
                            }
                            final rate = IndianFormatter.parseCurrency(value);
                            if (rate <= 0) {
                              return 'Return rate must be greater than 0';
                            }
                            if (rate > 50) {
                              return 'Return rate too high (max 50%)';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: h * 0.02),

                        // Years
                        CustomInput(
                          label: 'Investment Time Period',
                          controller: _yearsController,
                          suffix: 'Years',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter time period';
                            }
                            final years =
                            IndianFormatter.parseCurrency(value).toInt();
                            if (years <= 0) {
                              return 'Time period must be greater than 0';
                            }
                            if (years > 50) {
                              return 'Time period too long (max 50 years)';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: h * 0.025),

                        // Step-up Section
                        Container(
                          padding: EdgeInsets.all(w * 0.05),
                          decoration: BoxDecoration(
                            color: AppColors.inputBackground.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(w * 0.04),
                            border: Border.all(
                              color: provider.model.isStepUp
                                  ? AppColors.primary.withOpacity(0.5)
                                  : Colors.transparent,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(w * 0.02),
                                    decoration: BoxDecoration(
                                      color: provider.model.isStepUp
                                          ? AppColors.primary.withOpacity(0.2)
                                          : AppColors.textMuted.withOpacity(0.1),
                                      borderRadius:
                                      BorderRadius.circular(w * 0.02),
                                    ),
                                    child: Icon(
                                      Icons.trending_up,
                                      color: provider.model.isStepUp
                                          ? AppColors.primary
                                          : AppColors.textMuted,
                                      size: w * 0.05,
                                    ),
                                  ),
                                  SizedBox(width: w * 0.03),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Step-up SIP',
                                          style: TextStyle(
                                            fontSize: w * 0.04,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        SizedBox(height: h * 0.005),
                                        Text(
                                          'Increase SIP amount annually',
                                          style: TextStyle(
                                            fontSize: w * 0.03,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: provider.model.isStepUp,
                                    onChanged: (value) {
                                      provider.updateModel(isStepUp: value);
                                    },
                                    activeColor: AppColors.primary,
                                    activeTrackColor:
                                    AppColors.primary.withOpacity(0.3),
                                  ),
                                ],
                              ),

                              if (provider.model.isStepUp) ...[
                                SizedBox(height: h * 0.02),
                                CustomInput(
                                  label: 'Annual Step-up Rate',
                                  controller: _stepUpController,
                                  suffix: '%',
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (provider.model.isStepUp) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter step-up rate';
                                      }
                                      final rate =
                                      IndianFormatter.parseCurrency(value);
                                      if (rate <= 0) {
                                        return 'Step-up rate must be greater than 0';
                                      }
                                      if (rate > 50) {
                                        return 'Step-up rate too high (max 50%)';
                                      }
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),

                        SizedBox(height: h * 0.03),

                        CustomButton(
                          text: 'Calculate SIP Returns',
                          onPressed: () => _calculateSIP(provider, isPremium),
                          isLoading: provider.isLoading,
                          icon: Icons.calculate_outlined,
                          width: double.infinity,
                        ),
                      ],
                    ),
                  ),

                  // Results Section
                  if (provider.result != null) ...[
                    SizedBox(height: h * 0.03),

                    // Format Toggle Card
                    Container(
                      padding: EdgeInsets.all(w * 0.05),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(w * 0.04),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(w * 0.02),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(w * 0.02),
                            ),
                            child: Icon(
                              Icons.format_quote,
                              color: AppColors.primary,
                              size: w * 0.05,
                            ),
                          ),
                          SizedBox(width: w * 0.03),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Show Amount in Words',
                                  style: TextStyle(
                                    fontSize: w * 0.04,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Display results in Indian number format',
                                  style: TextStyle(
                                    fontSize: w * 0.03,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: provider.showWords,
                            onChanged: (_) => provider.toggleWords(),
                            activeColor: AppColors.primary,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: h * 0.02),

                    ResultCard(
                      title: 'SIP Investment Results',
                      showWords: provider.showWords,
                      items: [
                        ResultItem(
                          label: 'Maturity Amount',
                          value: provider.result!.finalAmount,
                          icon: Icons.account_balance_wallet_outlined,
                        ),
                        ResultItem(
                          label: 'Total Investment',
                          value: provider.result!.totalInvested,
                          icon: Icons.payments_outlined,
                        ),
                        ResultItem(
                          label: 'Wealth Gained',
                          value: provider.result!.wealthGained,
                          icon: Icons.trending_up_outlined,
                        ),
                      ],
                    ),
                  ],

                  SizedBox(height: h * 0.1), // Bottom padding
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _calculateSIP(SIPProvider provider, bool isPremium) async {
    if (_formKey.currentState!.validate()) {
      final monthlyAmount =
      IndianFormatter.parseCurrency(_monthlyController.text);
      final returnRate = IndianFormatter.parseCurrency(_returnController.text);
      final years =
      IndianFormatter.parseCurrency(_yearsController.text).toInt();
      final isStepUp = provider.model.isStepUp;
      final stepUp = isStepUp
          ? IndianFormatter.parseCurrency(_stepUpController.text).toDouble()
          : 0.0;

      provider.updateModel(
        monthlyAmount: monthlyAmount,
        annualReturn: returnRate,
        years: years,
        stepUp: stepUp,
        isStepUp: isStepUp,
      );

      provider.calculateSIP();

      // Handle Ads Logic
      if (!isPremium) {
        _calculationCount++;
        if (_calculationCount >= 2) {
          AdsManager.instance.showRewardedAd(context);
          _calculationCount = 0;
        }
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }
}
