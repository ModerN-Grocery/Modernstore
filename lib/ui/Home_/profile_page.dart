import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:modern_grocery/bloc/User/userprofile/userprofile_bloc.dart';
import 'package:modern_grocery/main.dart';
import 'package:modern_grocery/services/language_service.dart';
import 'package:modern_grocery/ui/auth_/enter_screen.dart';
import 'package:modern_grocery/ui/order/my_orders_page.dart';
import 'package:modern_grocery/ui/settings/Edit_profile.dart';
import 'package:modern_grocery/ui/settings/about_us_page.dart';
import 'package:modern_grocery/ui/settings/help_desk_page.dart';
import 'package:modern_grocery/ui/settings/language_page.dart';
import 'package:modern_grocery/ui/settings/privacy_policy_page.dart';
import 'package:modern_grocery/ui/settings/terms_conditions_page.dart';
import 'package:modern_grocery/widgets/responsive.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'my_address_page.dart';
import '../../widgets/utils.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with AutomaticKeepAliveClientMixin {
  bool _isLoggedIn = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadSessionAndProfile();
  }

  Future<void> _loadSessionAndProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final hasSession = token != null && token.isNotEmpty;
    if (!mounted) return;
    setState(() => _isLoggedIn = hasSession);
    if (hasSession) {
      BlocProvider.of<UserprofileBloc>(context).add(fetchUserprofile());
    }
  }

  Future<void> _logoutUser(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('role');
    await prefs.remove('userType');
    await prefs.remove('isAdmin');
    await prefs.clear();

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const EnterScreen()),
      (_) => false,
    );
  }

  void _showDeleteAccountDialog(
      BuildContext context, LanguageService languageService) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Colors.redAccent, size: 28),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                languageService.getString("delete_account"),
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          languageService.getString("delete_account_confirm"),
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 14.sp,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              languageService.getString("cancel"),
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await _deleteUserAccount(context, languageService);
            },
            child: Text(
              languageService.getString("delete_permanently"),
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteUserAccount(
      BuildContext context, LanguageService languageService) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: Color(0xFFF5E9B5)),
      ),
    );

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token != null && token.isNotEmpty) {
      try {
        await http.delete(
          Uri.parse('$basePath/user/delete-account'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 10));
      } catch (e) {
        debugPrint('Delete account request attempted: $e');
      }
    }

    await prefs.clear();

    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    Utils.showToast(languageService.getString("account_deleted_success"));

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const EnterScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer<LanguageService>(
      builder: (context, languageService, child) {
        return Scaffold(
          backgroundColor: const Color(0XFF0A0909),
          appBar: AppBar(
            backgroundColor: const Color(0XFF0A0909),
            elevation: 0,
            leading: BackButton(color: Color(0xffffffff)),
            title: Text(
              languageService.getString("my_account"),
              textAlign: TextAlign.center, // Ensures centering within Expanded
              style: GoogleFonts.poppins(
                color: const Color(0xFFFCF8E8),
                fontSize: 24.sp,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.24,
              ),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: ResponsiveBody(
              maxWidth: 680,
              child: Column(
              children: [
                SizedBox(height: 24.h),

              
                // User Avatar and Name (centered)
                BlocBuilder<UserprofileBloc, UserprofileState>(
                  builder: (context, state) {
                    if (state is Userprofileloading) {
                      return SizedBox(
                        height: 150.h,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFFCF8E8),
                          ),
                        ),
                      );
                    }

                    String userName = _isLoggedIn
                        ? languageService.getString("user_name")
                        : languageService.getString("guest_user");
                    String? profileImageUrl;

                    if (state is Userprofileloaded) {
                      userName = state.user.user.name ?? userName;
                      if (state.user.user.profileImage != null &&
                          state.user.user.profileImage!.isNotEmpty) {
                        profileImageUrl = state.user.user.profileImage;
                      }
                    }

                    return Center(
                      child: Column(
                        // mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 40.r,
                            backgroundColor: const Color(0xFF1C1C1C),
                            backgroundImage:
                                const AssetImage('assets/Icon/Customer profile.png'),
                            foregroundImage: (profileImageUrl != null)
                                ? NetworkImage(profileImageUrl)
                                : null,
                            onForegroundImageError: profileImageUrl != null
                                ? (_, __) {
                                    // Gracefully falls back to backgroundImage on 404
                                  }
                                : null,
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            userName,
                            textAlign: TextAlign.center, // Centers the name
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFFCF8E8),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                SizedBox(height: 55.h),
                // Sections
                buildSection(
                    languageService, languageService.getString("general"), [
                  if (_isLoggedIn) ...[
                    buildListTile(
                        Icons.person, languageService.getString("profile"),
                        onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => EditProfilePage()),
                      );
                    }),
                    buildListTile(Icons.shopping_bag_outlined,
                        languageService.getString("my_orders"), onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const MyOrdersPage()),
                      );
                    }),
                    buildListTile(Icons.location_on,
                        languageService.getString("my_address"), onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const MyAddressPage()),
                      );
                    }),
                  ],
                  buildListTile(
                      Icons.language, languageService.getString("language"),
                      onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LanguagePage()),
                    );
                  }),
                ]),
                buildSection(languageService,
                    languageService.getString("account_settings"), [
                  if (_isLoggedIn) ...[
                    buildListTile(
                        Icons.logout, languageService.getString("logout"),
                        onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: Colors.black,
                          title: Text(
                            languageService.getString("logout"),
                            style: GoogleFonts.poppins(color: Colors.white),
                          ),
                          content: Text(
                            languageService.getString("logout_confirm"),
                            style: GoogleFonts.poppins(color: Colors.white70),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: Text(
                                languageService.getString("cancel"),
                                style: GoogleFonts.poppins(color: Colors.white),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                _logoutUser(context);
                              },
                              child: Text(
                                languageService.getString("logout"),
                                style: GoogleFonts.poppins(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    buildListTile(
                        Icons.delete_forever,
                        languageService.getString("delete_account"),
                        iconColor: Colors.redAccent,
                        textColor: Colors.redAccent,
                        onTap: () {
                      _showDeleteAccountDialog(context, languageService);
                    }),
                  ] else
                    buildListTile(
                        Icons.login, languageService.getString("sign_in"),
                        onTap: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const EnterScreen()),
                        (_) => false,
                      );
                    }),
                ]),
                buildSection(
                    languageService, languageService.getString("help_desk"), [
                  buildListTile(
                      Icons.support, languageService.getString("help_support"),
                      onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => HelpDeskPage()),
                    );
                  }),
                  buildListTile(
                      Icons.info, languageService.getString("about_us"),
                      onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AboutUsPage()),
                    );
                  }),
                  buildListTile(Icons.description,
                      languageService.getString("terms_conditions"), onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const TermsConditionsPage()),
                    );
                  }),
                  buildListTile(Icons.privacy_tip,
                      languageService.getString("privacy_policy"), onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const PrivacyPolicyPage()),
                    );
                  }),
                ]),
              ],
            ),
            ),
          ),
        );
      },
    );
  }

  Widget buildSection(
      LanguageService languageService, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            color: const Color(0xFFFCF8E8),
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 10.h),
        Material(
          color: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
            side: const BorderSide(color: Color(0xffC4C1B4)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
        SizedBox(height: 20.h),
      ],
    );
  }

  Widget buildListTile(IconData icon, String text,
      {VoidCallback? onTap, Color? iconColor, Color? textColor}) {
    return ListTile(
      leading:
          Icon(icon, color: iconColor ?? const Color(0xFFFCF8E8), size: 24.sp),
      title: Text(
        text,
        style: GoogleFonts.poppins(
          color: textColor ?? const Color(0xFFFCF8E8),
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        color: textColor ?? Colors.white,
        size: 16.sp,
      ),
      onTap: onTap,
    );
  }
}
