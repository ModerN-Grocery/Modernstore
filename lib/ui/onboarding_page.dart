import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:modern_grocery/localization/app_localizations.dart';
import 'package:modern_grocery/services/language_service.dart';
import 'package:modern_grocery/ui/auth_/enter_screen.dart';
import 'package:modern_grocery/ui/settings/privacy_policy_page.dart';
import 'package:modern_grocery/ui/settings/terms_conditions_page.dart';
import 'package:provider/provider.dart';

import 'package:modern_grocery/widgets/app_color.dart';
import 'package:modern_grocery/widgets/fontstyle.dart';
import 'package:modern_grocery/widgets/responsive.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          //   backgroundColor: appColor.backgroundColor,
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/onbording.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(vertical: 24.h),
                  child: ResponsiveBody(
                    maxWidth: 560,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 60.h),
                        Text(
                          AppLocalizations.getString(
                              'brand_name', languageService.currentLanguage),
                          // --- REFACTORED STYLE ---
                          style: fontStyles.heading1.copyWith(
                            color: appColor.textColor,
                            fontSize: 50.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 80.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32.w),
                          child: Text(
                            AppLocalizations.getString('fresh_groceries',
                                languageService.currentLanguage),
                            // --- REFACTORED STYLE ---
                            style: fontStyles.heading1.copyWith(
                              color: appColor.textColor2,
                              fontSize: 38.sp,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                              letterSpacing: -1.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 24.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Text(
                            AppLocalizations.getString('real_freshness',
                                languageService.currentLanguage),
                            // --- REFACTORED STYLE ---
                            style: fontStyles.heading2.copyWith(
                              color: appColor.textColor2,
                              fontSize: 30.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                              letterSpacing: -0.60,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Text(
                            AppLocalizations.getString('for_your_needs',
                                languageService.currentLanguage),
                            // --- REFACTORED STYLE ---
                            style: fontStyles.heading2.copyWith(
                              color: appColor.textColor2,
                              fontSize: 30.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                              letterSpacing: -0.60,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 44.h),
                        Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: 190.w,
                              minHeight: 54.h,
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: appColor.textColor3,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 28.w,
                                  vertical: 14.h,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                  side: const BorderSide(
                                      color: appColor.textColor2),
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                        builder: (BuildContext context) =>
                                            const EnterScreen()));
                              },
                              child: Text(
                                AppLocalizations.getString('get_started',
                                    languageService.currentLanguage),
                                maxLines: 1,
                                softWrap: false,
                                // --- REFACTORED STYLE ---
                                style: fontStyles.primaryTextStyle.copyWith(
                                  color: appColor.textColor2,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: -0.50,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 48.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: AppLocalizations.getString('by_joining',
                                      languageService.currentLanguage),
                                  // --- REFACTORED STYLE ---
                                  style: fontStyles.caption.copyWith(
                                    color: appColor.textColor2,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w400,
                                    height: 1.41,
                                    letterSpacing: -0.40,
                                  ),
                                ),
                                TextSpan(
                                  text: AppLocalizations.getString(
                                      'terms_of_service',
                                      languageService.currentLanguage),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const TermsConditionsPage(),
                                        ),
                                      );
                                    },
                                  style: fontStyles.caption.copyWith(
                                    color: appColor.textColor2,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    height: 1.41,
                                    letterSpacing: -0.40,
                                  ),
                                ),
                                TextSpan(
                                  text: AppLocalizations.getString(
                                      'and', languageService.currentLanguage),
                                  style: fontStyles.caption.copyWith(
                                    color: appColor.textColor2,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w400,
                                    height: 1.41,
                                    letterSpacing: -0.40,
                                  ),
                                ),
                                TextSpan(
                                  text: AppLocalizations.getString(
                                      'privacy_policy_text',
                                      languageService.currentLanguage),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const PrivacyPolicyPage(),
                                        ),
                                      );
                                    },
                                  style: fontStyles.caption.copyWith(
                                    color: appColor.textColor2,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    height: 1.41,
                                    letterSpacing: -0.40,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
