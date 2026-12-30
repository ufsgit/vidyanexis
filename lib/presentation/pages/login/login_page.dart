import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/login_controller.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/presentation/widgets/login/login_page_widgets.dart';

class LoginPage extends StatefulWidget {
  static String route = '/login';
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final settingsProvider =
          context.read<SettingsProvider>();
      await settingsProvider.getCompanyDetails();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final loginProvider = context.watch<LoginController>();
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              //   image: DecorationImage(
              //       image: AssetImage('assets/images/On boarding.png'),
              //       fit: BoxFit.cover)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.textBlue800, // Dark Blue
                  AppColors.secondaryBlue, // Blue
                  const Color.fromARGB(255, 0, 19, 68), // Light Green
                ],
              ),
            ),
          ),
          Center(
            child: Container(
              width: 376,
              // height: 340,
              decoration: BoxDecoration(
                  color: AppColors.scaffoldColor,
                  borderRadius: BorderRadius.circular(4)),
              child: SignUpForm(
                passwordController: loginProvider.passWordController,
                userNameController: loginProvider.userNameController,
                onPressed: () {
                  loginProvider.login(
                      context: context,
                      passWord: loginProvider.passWordController.text.trim(),
                      userName: loginProvider.userNameController.text.trim());
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}

class SignUpForm extends StatelessWidget {
  final TextEditingController userNameController;
  final TextEditingController passwordController;
  FocusNode passwordNode = FocusNode();
  final void Function()? onPressed;

  SignUpForm({
    super.key,
    this.onPressed,
    required this.userNameController,
    required this.passwordController,
  });

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final displayLogo = settingsProvider.displayLogo;

    return Form(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center, // Center all children
          children: [
            // Logo with perfect centering
            Center(
              child: settingsProvider.isLogoLoading &&
                      settingsProvider.logo.isEmpty
                  ? const SizedBox(
                      height: 100,
                      width: 100,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : displayLogo.startsWith('http')
                      ? Image.network(
                          displayLogo,
                          height: 100,
                          width: 140,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              AppStyles.logo(),
                              height: 100,
                              width: 140,
                              fit: BoxFit.contain,
                            );
                          },
                        )
                      : Image.asset(
                          displayLogo,
                          height: 100,
                          width: 140,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container();
                          },
                        ),
            ),
            const SizedBox(height: 16),
            // Title with perfect centering and text wrapping
            Center(
              child: Text(
                "Login to ${settingsProvider.displayTitle}",
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textBlack),
                textAlign: TextAlign.center, // Center align the text
                maxLines: 2, // Allow wrapping to 2 lines if title is very long
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 24),
            // Form fields with consistent alignment
            SizedBox(
              width: double.infinity, // Ensure full width
              child: textFieldWidget(
                  context: context,
                  controller: userNameController,
                  labelText: 'User name',
                  onSubmitted: (v) {
                    passwordNode.requestFocus();
                  },
                  height: 54),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity, // Ensure full width
              child: BlocBuilder<LoginController, int>(
                builder: (context, _) {
final loginProvider = context.read<LoginController>();
                  return textFieldWidget(
                    context: context,
                    focusNode: passwordNode,
                    onSubmitted: (value) {
                      loginProvider.login(
                        context: context,
                        passWord: loginProvider.passWordController.text.trim(),
                        userName: loginProvider.userNameController.text.trim(),
                      );
                    },
                    suffixIcon: IconButton(
                      icon: Icon(
                        loginProvider.passwordVisible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textGrey3,
                      ),
                      onPressed: () => loginProvider.togglePasswordVisibility(),
                    ),
                    controller: passwordController,
                    labelText: 'Password',
                    height: 54,
                    obscureText: !loginProvider.passwordVisible,
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            // Button with full width for better visual balance
            SizedBox(
              width: double.infinity,
              child: buttonWidget(
                context: context,
                text: 'Log in',
                backgroundColor: AppColors.appViolet,
                txtColor: AppColors.scaffoldColor,
                height: 40,
                fontSize: 14,
                onPressed: onPressed,
              ),
            )
          ],
        ),
      ),
    );
  }
}
