import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../common/Color.dart';
import '../../../common/custom_widget/info_pill_widget.dart';
import '../controller/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      builder: (controller) {
        final size = MediaQuery.of(context).size;
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          resizeToAvoidBottomInset: true,
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => FocusScope.of(context).unfocus(),
            child: Stack(
              children: [
                // Ambient tech grid pattern
                Positioned.fill(
                  child: CustomPaint(painter: _DarkAmbientGridPainter()),
                ),

                // Top-right radial glow orb (Primary Teal)
                Positioned(
                  top: -80,
                  right: -80,
                  child: IgnorePointer(
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primaryColor.withValues(alpha: 0.18),
                            AppColors.primaryColor.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom-left radial glow orb (Accent Violet)
                Positioned(
                  bottom: -60,
                  left: -60,
                  child: IgnorePointer(
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.accentViolet.withValues(alpha: 0.12),
                            AppColors.accentViolet.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Main scrollable content
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 440,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(height: 24),

                                    // Brand Header
                                    _buildBrandHeader(),

                                    const SizedBox(height: 28),

                                    // Main Glassmorphic Login Card
                                    _buildLoginCard(size),

                                    const SizedBox(height: 24),

                                    // App Version Footer Pill
                                    FutureBuilder<PackageInfo>(
                                      future: controller.packageInfo,
                                      builder: (context, snapshot) {
                                        final info = snapshot.data;
                                        if (info == null) {
                                          return const SizedBox.shrink();
                                        }
                                        return InfoPill(
                                          text:
                                              'Dropship v${info.version}+${info.buildNumber}',
                                        );
                                      },
                                    ),

                                    const SizedBox(height: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      children: [
        // Glowing Icon Container
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF172437), Color(0xFF0F1826)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withValues(alpha: 0.24),
                blurRadius: 22,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.local_shipping_rounded,
                size: 38,
                color: AppColors.primaryColor,
              ),
              // Status pulse dot
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.greenTextColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.greenTextColor.withValues(alpha: 0.8),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Brand tag pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_rounded, size: 13, color: AppColors.primaryColor),
              const SizedBox(width: 4),
              Text(
                'DROPSHIP LOGISTICS'.tr,
                style: TextStyle(
                  color: AppColors.primaryLightColor,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Welcome Title
        Text(
          'Login to Dropship'.tr,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 27,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),

        const SizedBox(height: 6),

        // Subtitle
        Text(
          'Enter your credentials to manage your shipments'.tr,
          style: TextStyle(
            color: AppColors.homeTextColor3,
            fontSize: 13.5,
            height: 1.35,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoginCard(Size size) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
      decoration: BoxDecoration(
        color: const Color(0xFF101725).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Form(
        key: controller.loginFormKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Identifier Input Field (Email or Mobile)
            _buildFieldLabel('Email or mobile'.tr),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: const Color(0xFF090E17),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: controller.isIdentifierFocused
                      ? AppColors.primaryColor
                      : const Color(0xFF1E2B3E),
                  width: controller.isIdentifierFocused ? 1.5 : 1.2,
                ),
                boxShadow: controller.isIdentifierFocused
                    ? [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.2),
                          blurRadius: 12,
                        ),
                      ]
                    : [],
              ),
              child: TextFormField(
                controller: controller.identifierController,
                focusNode: controller.identifierFocusNode,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                  AutofillHints.telephoneNumber,
                ],
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                ),
                cursorColor: AppColors.primaryColor,
                decoration: InputDecoration(
                  hintText: 'Enter your email or phone number'.tr,
                  hintStyle: TextStyle(
                    color: AppColors.homeTextColor3.withValues(alpha: 0.5),
                    fontSize: 13.5,
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: controller.isIdentifierFocused
                            ? AppColors.primaryColor.withValues(alpha: 0.18)
                            : const Color(0xFF131D2A),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        CupertinoIcons.device_phone_portrait,
                        size: 18,
                        color: controller.isIdentifierFocused
                            ? AppColors.primaryColor
                            : AppColors.homeTextColor3,
                      ),
                    ),
                  ),
                  suffixIcon: controller.identifierController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.cancel_rounded,
                            size: 18,
                            color: AppColors.homeTextColor3,
                          ),
                          onPressed: () =>
                              controller.identifierController.clear(),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                ),
                validator: (input) => input == null || input.trim().isEmpty
                    ? 'Enter your email or mobile number'.tr
                    : null,
              ),
            ),

            const SizedBox(height: 18),

            // Password Input Field
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFieldLabel('Password'.tr),
                Text(
                  'Min 4 chars'.tr,
                  style: TextStyle(
                    color: AppColors.homeTextColor3.withValues(alpha: 0.7),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: const Color(0xFF090E17),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: controller.isPasswordFocused
                      ? AppColors.primaryColor
                      : const Color(0xFF1E2B3E),
                  width: controller.isPasswordFocused ? 1.5 : 1.2,
                ),
                boxShadow: controller.isPasswordFocused
                    ? [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.2),
                          blurRadius: 12,
                        ),
                      ]
                    : [],
              ),
              child: Obx(
                () => TextFormField(
                  controller: controller.passwordController,
                  focusNode: controller.passwordFocusNode,
                  obscureText: controller.hidePassword.value,
                  maxLength: 15,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => controller.handleLogin(),
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                  ),
                  cursorColor: AppColors.primaryColor,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '••••••••••••',
                    hintStyle: TextStyle(
                      color: AppColors.homeTextColor3.withValues(alpha: 0.4),
                      fontSize: 15,
                      letterSpacing: 2,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: controller.isPasswordFocused
                              ? AppColors.primaryColor.withValues(alpha: 0.18)
                              : const Color(0xFF131D2A),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          CupertinoIcons.lock_fill,
                          size: 18,
                          color: controller.isPasswordFocused
                              ? AppColors.primaryColor
                              : AppColors.homeTextColor3,
                        ),
                      ),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () => controller.hidePassword.toggle(),
                      icon: Icon(
                        controller.hidePassword.value
                            ? CupertinoIcons.eye_slash
                            : CupertinoIcons.eye,
                        size: 20,
                        color: controller.hidePassword.value
                            ? AppColors.homeTextColor3
                            : AppColors.primaryColor,
                      ),
                      tooltip: controller.hidePassword.value
                          ? 'Show password'.tr
                          : 'Hide password'.tr,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                  validator: (input) => (input?.length ?? 0) < 4
                      ? 'Enter at least 4 characters'.tr
                      : null,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Smart Options Row: Remember Me & Forgot Password
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: controller.toggleRememberMe,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 19,
                          height: 19,
                          decoration: BoxDecoration(
                            color: controller.rememberMe
                                ? AppColors.primaryColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: controller.rememberMe
                                  ? AppColors.primaryColor
                                  : const Color(0xFF33455E),
                              width: 1.5,
                            ),
                          ),
                          child: controller.rememberMe
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: Color(0xFF090D13),
                                )
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Remember me'.tr,
                          style: TextStyle(
                            color: AppColors.homeTextColor2,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: controller.showHelpModal,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Forgot Pin?'.tr,
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // High-Impact Glowing Primary Login Button
            Container(
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryColor,
                    AppColors.primarydeepLightColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: controller.handleLogin,
                  borderRadius: BorderRadius.circular(14),
                  splashColor: Colors.white.withValues(alpha: 0.2),
                  highlightColor: Colors.white.withValues(alpha: 0.1),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Login'.tr,
                          style: TextStyle(
                            color: AppColors.textColorBlack,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: AppColors.textColorBlack,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Encrypted Session Security Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.shield_lefthalf_fill,
                  size: 13,
                  color: AppColors.primaryColor.withValues(alpha: 0.85),
                ),
                const SizedBox(width: 6),
                Text(
                  'End-to-end encrypted session'.tr,
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        color: AppColors.homeTextColor2,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Subtle cyber grid pattern for deep ambient background
class _DarkAmbientGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..strokeWidth = 1.0;

    const double step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
