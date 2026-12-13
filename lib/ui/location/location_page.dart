import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:modern_grocery/services/language_service.dart';
import 'package:modern_grocery/ui/location/manual_location.dart';
import 'package:modern_grocery/widgets/responsive.dart';
import 'package:provider/provider.dart';

class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  bool _isRequestingLocation = false;

  Future<void> _handleContinueLocation(LanguageService languageService) async {
    if (_isRequestingLocation) return;
    setState(() => _isRequestingLocation = true);

    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() => _isRequestingLocation = false);
        _showLocationSettingsDialog(
          languageService,
          message: languageService.getString('location_services_disabled_msg'),
          openLocationSettings: true,
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (!mounted) return;
      setState(() => _isRequestingLocation = false);

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ManualLocation()),
        );
      } else {
        _showLocationSettingsDialog(
          languageService,
          message: languageService.getString('location_permission_settings_msg'),
          openLocationSettings: false,
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isRequestingLocation = false);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ManualLocation()),
      );
    }
  }

  void _showLocationSettingsDialog(
    LanguageService languageService, {
    required String message,
    required bool openLocationSettings,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: const BorderSide(color: Color(0xFFF5E9B5), width: 1),
        ),
        title: Text(
          languageService.getString('location_permission_title'),
          style: GoogleFonts.poppins(
            color: const Color(0xFFF5E9B5),
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 14.sp,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManualLocation()),
              );
            },
            child: Text(
              languageService.getString('enter_location_manually'),
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF5E9B5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              if (openLocationSettings) {
                await Geolocator.openLocationSettings();
              } else {
                await Geolocator.openAppSettings();
              }
            },
            child: Text(
              languageService.getString('open_settings'),
              style: GoogleFonts.poppins(
                color: const Color(0xFF0A0808),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          backgroundColor: const Color(0XFF0A0909),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: ResponsiveBody(
                  maxWidth: 520,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 240.w,
                      height: 174.h,
                      child: Image.asset(
                        "assets/Group 5.png",
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(height: 50.h),
                    Text(
                      languageService.getString('select_your_location'),
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFF5E9B5),
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.24,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Text(
                        languageService.getString('location_description'),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: const Color(0xB3FCF8E8),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                          letterSpacing: 0.11,
                        ),
                      ),
                    ),
                    SizedBox(height: 44.h),
                    SizedBox(
                      width: double.infinity,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 340.w,
                          minHeight: 56.h,
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF5E9B5),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 14.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                              side: const BorderSide(
                                  width: 2, color: Color(0xFFFCF8E8)),
                            ),
                          ),
                          onPressed: _isRequestingLocation
                              ? null
                              : () => _handleContinueLocation(languageService),
                          child: _isRequestingLocation
                              ? SizedBox(
                                  width: 24.w,
                                  height: 24.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Color(0xFF0A0808),
                                  ),
                                )
                              : FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    languageService
                                        .getString('allow_location_access'),
                                    maxLines: 1,
                                    softWrap: false,
                                    style: GoogleFonts.poppins(
                                      color: const Color(0xFF0A0808),
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    SizedBox(
                      width: double.infinity,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 340.w,
                          minHeight: 56.h,
                        ),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A0808),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 14.h,
                            ),
                            side: const BorderSide(
                                color: Color(0xFFFCF8E8), width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const ManualLocation()),
                            );
                          },
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              languageService
                                  .getString('enter_location_manually'),
                              maxLines: 1,
                              softWrap: false,
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFFCF8E8),
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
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
