import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../common/Color.dart';

/// Background, glow and scrolling shared by login, register and forgot password.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.children,
    this.showBack = false,
    this.maxWidth = 440,
  });

  final List<Widget> children;
  final bool showBack;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _DarkAmbientGridPainter()),
            ),
            Positioned(
              top: -80,
              right: -80,
              child: _glow(AppColors.primaryColor.withValues(alpha: 0.18)),
            ),
            Positioned(
              bottom: -60,
              left: -60,
              child: _glow(AppColors.accentViolet.withValues(alpha: 0.12)),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: children,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (showBack)
              SafeArea(
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.maybePop(context),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.homeTextColor2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _glow(Color color) => IgnorePointer(
    child: Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    ),
  );
}

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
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
            ],
          ),
          child: Icon(icon, size: 34, color: AppColors.primaryColor),
        ),
        const SizedBox(height: 14),
        Text(
          'ResellerBrain',
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.homeTextColor3,
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class AuthCard extends StatelessWidget {
  const AuthCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

InputDecoration authDecoration({
  String? hint,
  IconData? icon,
  Widget? suffix,
  String? error,
  String? helper,
  Color? helperColor,
}) {
  OutlineInputBorder border(Color color, [double width = 1.2]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    filled: true,
    fillColor: const Color(0xFF090E17),
    hintText: hint,
    hintStyle: TextStyle(
      color: AppColors.homeTextColor3.withValues(alpha: 0.6),
      fontSize: 13.5,
      fontWeight: FontWeight.w400,
    ),
    prefixIcon: icon == null
        ? null
        : Icon(icon, size: 19, color: AppColors.homeTextColor3),
    suffixIcon: suffix,
    errorText: error,
    errorMaxLines: 3,
    errorStyle: TextStyle(color: AppColors.redTextColor, fontSize: 12),
    helperText: helper,
    helperMaxLines: 3,
    helperStyle: TextStyle(
      color: helperColor ?? AppColors.homeTextColor3,
      fontSize: 11.5,
      fontWeight: FontWeight.w400,
    ),
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    enabledBorder: border(const Color(0xFF1E2B3E)),
    disabledBorder: border(const Color(0xFF172130)),
    focusedBorder: border(AppColors.primaryColor, 1.5),
    errorBorder: border(AppColors.redTextColor),
    focusedErrorBorder: border(AppColors.redTextColor, 1.5),
  );
}

final authInputStyle = TextStyle(
  color: AppColors.homeTextColor1,
  fontSize: 14.5,
  fontWeight: FontWeight.w500,
);

class AuthLabel extends StatelessWidget {
  const AuthLabel(this.text, {super.key, this.isRequired = false, this.note});

  final String text;
  final bool isRequired;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (isRequired)
              TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.redTextColor),
              ),
            if (note != null)
              TextSpan(
                text: '  $note',
                style: TextStyle(
                  color: AppColors.homeTextColor3,
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                ),
              ),
          ],
        ),
        style: TextStyle(
          color: AppColors.homeTextColor2,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// A labelled text field. Give [onToggleObscure] to make it a password field.
class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    this.isRequired = false,
    this.note,
    this.hint,
    this.icon,
    this.error,
    this.helper,
    this.helperColor,
    this.obscure = false,
    this.onToggleObscure,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final bool isRequired;
  final String? note;
  final String? hint;
  final IconData? icon;
  final String? error;
  final String? helper;
  final Color? helperColor;
  final bool obscure;
  final VoidCallback? onToggleObscure;
  final bool enabled;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthLabel(label, isRequired: isRequired, note: note),
          TextField(
            controller: controller,
            enabled: enabled,
            obscureText: obscure,
            maxLines: maxLines,
            maxLength: maxLength,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            autocorrect: false,
            autofillHints: autofillHints,
            onChanged: onChanged,
            onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
            style: authInputStyle,
            cursorColor: AppColors.primaryColor,
            decoration: authDecoration(
              hint: hint,
              icon: icon,
              error: error,
              helper: helper,
              helperColor: helperColor,
              suffix: onToggleObscure == null
                  ? null
                  : IconButton(
                      onPressed: onToggleObscure,
                      tooltip: obscure ? 'Show password' : 'Hide password',
                      icon: Icon(
                        obscure ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                        size: 20,
                        color: obscure
                            ? AppColors.homeTextColor3
                            : AppColors.primaryColor,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The big button. [onTap] null shows it switched off.
class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
    this.loadingLabel,
    this.icon = Icons.arrow_forward_rounded,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final String? loadingLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null && !loading;
    return Opacity(
      opacity: off ? 0.45 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryColor, AppColors.primarydeepLightColor],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            if (!off)
              BoxShadow(
                color: AppColors.primaryColor.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: FilledButton(
          onPressed: loading ? null : onTap,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: AppColors.textColorBlack,
            disabledForegroundColor: AppColors.textColorBlack,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading) ...[
                SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.textColorBlack,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  loading ? loadingLabel ?? label : label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!loading) ...[const SizedBox(width: 8), Icon(icon, size: 20)],
            ],
          ),
        ),
      ),
    );
  }
}

class AuthOutlineButton extends StatelessWidget {
  const AuthOutlineButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.primaryColor;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: tint,
        disabledForegroundColor: AppColors.homeTextColor3,
        side: BorderSide(color: tint.withValues(alpha: 0.45)),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

enum AuthTone { error, success, warning, info }

class AuthBanner extends StatelessWidget {
  const AuthBanner(
    this.text, {
    super.key,
    this.tone = AuthTone.error,
    this.title,
    this.child,
  });

  final String text;
  final AuthTone tone;
  final String? title;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (tone) {
      AuthTone.error => (AppColors.redTextColor, Icons.error_outline_rounded),
      AuthTone.success => (
        AppColors.greenTextColor,
        Icons.check_circle_outline_rounded,
      ),
      AuthTone.warning => (AppColors.golden, Icons.schedule_rounded),
      AuthTone.info => (AppColors.accentBlue, Icons.info_outline_rounded),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: TextStyle(
                        color: color,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 13,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (child != null) ...[const SizedBox(height: 10), child!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Divider(color: Colors.white.withValues(alpha: 0.1)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'অথবা',
              style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12),
            ),
          ),
          line,
        ],
      ),
    );
  }
}

class AuthFooter extends StatelessWidget {
  const AuthFooter({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Text(
      '© ${DateTime.now().year} ResellerBrain। সর্বস্বত্ব সংরক্ষিত।',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.homeTextColor3, fontSize: 11.5),
    ),
  );
}

/// Subtle grid pattern behind the page.
class _DarkAmbientGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..strokeWidth = 1.0;

    const step = 32.0;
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
