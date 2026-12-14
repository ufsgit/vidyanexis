import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/login_controller.dart';
import 'package:vidyanexis/controller/models/side_bar_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/presentation/pages/home/homepage.dart';
import 'package:vidyanexis/presentation/pages/login/login_page.dart';

class CustomSidebar extends StatefulWidget {
  final List<SidebarOption> options;
  final String title;
  final String userName;
  final String logo;
  final double? width;
  final bool isDrawer;
  final String? appVersion;
  final void Function()? onPressed;

  const CustomSidebar({
    super.key,
    required this.options,
    this.title = 'KRE',
    this.width,
    this.isDrawer = false,
    required this.userName,
    this.onPressed,
    this.appVersion,
    required this.logo,
  });

  @override
  State<CustomSidebar> createState() => _CustomSidebarState();
}

class _CustomSidebarState extends State<CustomSidebar> {
  bool isReportsExpanded = false;
  bool _isLoggingOut = false;

  bool _isReportOption(SidebarOption option) {
    final title = option.title;
    return title.contains('Report') ||
        title.contains('Summary') ||
        title == 'Sales Pipeline' ||
        title == 'Task Calendar' ||
        title == 'Source category Summary' ||
        title == 'Overdue Task' ||
        title == 'Overdue Tasks';
  }

  List<SidebarOption> getNonReportOptions() {
    return widget.options
        .where((option) => !_isReportOption(option))
        .toList();
  }

  List<SidebarOption> getReportOptions() {
    return widget.options
        .where((option) => _isReportOption(option))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final nonReportOptions = getNonReportOptions();
    final reportOptions = getReportOptions();

    return Container(
      width: widget.width,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo Section
          SizedBox(
            height: 64,
            child: Row(
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: Row(
                      children: [
                        widget.logo.startsWith('assets/')
                            ? Image.asset(
                                widget.logo,
                                height: 80,
                                width: 80,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container();
                                },
                              )
                            : Image.network(
                                widget.logo,
                                height: 80,
                                width: 80,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(
                                    AppStyles.logo(),
                                    height: 80,
                                    width: 80,
                                    fit: BoxFit.contain,
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
                if (widget.isDrawer)
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
              ],
            ),
          ),
          // Main Menu Items
          Expanded(
            child: Consumer<SidebarProvider>(
              builder: (context, provider, child) {
                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // Regular menu items
                    ...List.generate(nonReportOptions.length, (index) {
                      return _buildMenuItem(
                          context, provider, nonReportOptions[index], index);
                    }),

                    // Reports Section
                    if (reportOptions.isNotEmpty)
                      Container(
                        // decoration: BoxDecoration(
                        //   color: isReportsExpanded
                        //       ? AppColors.lightBlueColor
                        //       : AppColors.whiteColor,
                        //   borderRadius: BorderRadius.circular(4),
                        // ),
                        child: ExpansionTile(
                          tilePadding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          childrenPadding: const EdgeInsets.all(0),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                          onExpansionChanged: (expanded) {
                            setState(() {
                              isReportsExpanded = expanded;
                            });
                          },
                          leading: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1E4F4),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SvgPicture.asset(
                              'assets/images/Reports.svg',
                              width: 18,
                              height: 18,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFFB832C7),
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                          title: Text(
                            'Reports',
                            style: GoogleFonts.inter(
                              color: isReportsExpanded
                                  ? AppColors.primaryBlue
                                  : AppColors.textGrey4,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          children: reportOptions.map((option) {
                            return _buildSubmenuItem(
                                context,
                                provider,
                                option,
                                nonReportOptions.length +
                                    reportOptions.indexOf(option));
                          }).toList(),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          _buildLogoutButton(context),
          // Version Number
          Center(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Version ${AppStyles.versionNumber()}",
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _getMenuIconPalette(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('dashboard')) {
      return (const Color(0xFFE6EEFB), const Color(0xFF1D6FE8));
    } else if (lower.contains('lead')) {
      return (const Color(0xFFE8E6F7), const Color(0xFF5B4CE6));
    } else if (lower.contains('task')) {
      return (const Color(0xFFE2F2E6), const Color(0xFF16A34A));
    } else if (lower.contains('customer')) {
      return (const Color(0xFFF7EADF), const Color(0xFFEA8C00));
    } else if (lower.contains('setting')) {
      return (const Color(0xFFF1E4F4), const Color(0xFFB832C7));
    } else if (lower.contains('expense') ||
        lower.contains('travel') ||
        lower.contains('payment') ||
        lower.contains('agency')) {
      return (const Color(0xFFFAE3E6), const Color(0xFFE12D4D));
    }
    const palettes = [
      (Color(0xFFE6EEFB), Color(0xFF1D6FE8)),
      (Color(0xFFE8E6F7), Color(0xFF5B4CE6)),
      (Color(0xFFF1E4F4), Color(0xFFB832C7)),
      (Color(0xFFFAE3E6), Color(0xFFE12D4D)),
      (Color(0xFFE2F2E6), Color(0xFF16A34A)),
      (Color(0xFFF7EADF), Color(0xFFEA8C00)),
    ];
    return palettes[title.hashCode.abs() % palettes.length];
  }

  Widget _buildMenuItem(BuildContext context, SidebarProvider provider,
      SidebarOption option, int index) {
    final bool isSelected = provider.selectedName == option.title;
    final palette = _getMenuIconPalette(option.title);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.lightBlueColor
              : AppColors.whiteColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            provider.selectOption(name: option.title, index: index);
            context.go(HomePage.route);
            if (widget.isDrawer) {
              Navigator.of(context).pop();
            }
          },
          child: Row(
            children: [
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: palette.$1,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(
                  option.iconPath,
                  width: 18,
                  height: 18,
                  colorFilter: ColorFilter.mode(
                    palette.$2,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                option.title,
                style: GoogleFonts.inter(
                  color: isSelected
                      ? AppColors.primaryBlue
                      : AppColors.textGrey4,
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmenuItem(BuildContext context, SidebarProvider provider,
      SidebarOption option, int index) {
    final bool isSelected = provider.selectedName == option.title ||
        provider.selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.only(left: 54, right: 0, top: 0, bottom: 0),
      child: InkWell(
        onTap: () {
          provider.selectOption(name: option.title, index: index);
          context.go(HomePage.route);
          if (widget.isDrawer) {
            Navigator.of(context).pop();
          }
        },
        child: Container(
          height: 35,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.lightBlueColor
                : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              option.title,
              style: GoogleFonts.inter(
                color: isSelected
                    ? AppColors.primaryBlue
                    : AppColors.textGrey4,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Tooltip(
      message: 'Logout',
      child: Center(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.whiteColor,
            foregroundColor: AppColors.textRed,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: BorderSide(
                color: AppColors.textRed,
              ),
            ),
          ),
          child: const Text('Logout'),
          onPressed: _isLoggingOut
              ? null
              : () {
                  setState(() => _isLoggingOut = true);
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Logout'),
                        content: const Text('Are you sure you want to log out?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () async {
                              final loginController =
                                  Provider.of<LoginController>(context,
                                      listen: false);
                              final router = GoRouter.of(context);

                              Navigator.of(context).pop();

                              SharedPreferences prefs =
                                  await SharedPreferences.getInstance();

                              // Backup attendance state
                              String? userId = prefs.getString('userId');
                              bool? isCheckedIn;
                              String? checkInDate;
                              String? checkInTime;
                              int? attendanceId;

                              if (userId != null) {
                                isCheckedIn =
                                    prefs.getBool('is_checked_in_$userId');
                                checkInDate =
                                    prefs.getString('check_in_date_$userId');
                                checkInTime =
                                    prefs.getString('check_in_time_$userId');
                                attendanceId =
                                    prefs.getInt('attendance_id_$userId');
                                await loginController.logout(
                                    userId: int.tryParse(userId) ?? 0);
                              }

                              // Backup branding state
                              String? cachedLogo =
                                  prefs.getString('cached_company_logo');
                              String? cachedTitle =
                                  prefs.getString('cached_company_title');
                              String? baseUrl =
                                  prefs.getString('company_base_url');
                              int? cachedJbDefault =
                                  prefs.getInt('cached_jb_default');

                              await prefs.clear();
                              HttpRequest.clearCachedToken();
                              SettingsProvider().clearSessionCaches();

                              // Restore attendance state
                              if (userId != null) {
                                if (isCheckedIn != null) {
                                  await prefs.setBool(
                                      'is_checked_in_$userId', isCheckedIn);
                                }
                                if (checkInDate != null) {
                                  await prefs.setString(
                                      'check_in_date_$userId', checkInDate);
                                }
                                if (checkInTime != null) {
                                  await prefs.setString(
                                      'check_in_time_$userId', checkInTime);
                                }
                                if (attendanceId != null) {
                                  await prefs.setInt(
                                      'attendance_id_$userId', attendanceId);
                                }
                              }

                              // Restore branding state
                              if (cachedLogo != null) {
                                await prefs.setString(
                                    'cached_company_logo', cachedLogo);
                              }
                              if (cachedTitle != null) {
                                await prefs.setString(
                                    'cached_company_title', cachedTitle);
                              }
                              if (baseUrl != null) {
                                await prefs.setString(
                                    'company_base_url', baseUrl);
                              }
                              if (cachedJbDefault != null) {
                                await prefs.setInt(
                                    'cached_jb_default', cachedJbDefault);
                              }

                              if (context.mounted) {
                                final sideBarProvider =
                                    Provider.of<SidebarProvider>(context, listen: false);
                                sideBarProvider.initLandingPage(
                                  jbDefault: cachedJbDefault ?? 0,
                                  force: true,
                                );
                                router.go(LoginPage.route);
                              }
                            },
                            child: const Text(
                              'Confirm',
                              style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      );
                    },
                  ).whenComplete(() {
                    if (mounted) setState(() => _isLoggingOut = false);
                  });
                },
        ),
      ),
    );
  }
}
