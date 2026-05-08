import 'package:flutter/material.dart';
import 'package:isango_app/core/theme/app_colors.dart';
import 'package:isango_app/core/theme/app_radii.dart';
import 'package:isango_app/core/theme/app_spacing.dart';
import 'package:isango_app/core/theme/app_text_styles.dart';

typedef ResendVerificationRequest = Future<void> Function();

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, this.onResendVerification});

  final ResendVerificationRequest? onResendVerification;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _isResending = false;
  String? _resendError;
  bool _resendSuccess = false;

  Future<void> _handleResend() async {
    if (_isResending) return;
    setState(() {
      _isResending = true;
      _resendError = null;
      _resendSuccess = false;
    });
    try {
      final hook = widget.onResendVerification;
      if (hook != null) await hook();
      if (!mounted) return;
      setState(() => _resendSuccess = true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _resendError =
          error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mistBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.logisticsNavy),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Verify Email',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.logisticsNavy,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: AppSpacing.lg,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PendingCard(),
                  const SizedBox(height: AppSpacing.md),
                  _WhyVerifyCard(),
                  const SizedBox(height: AppSpacing.lg),
                  if (_resendError != null) ...[
                    _StatusBanner(
                      message: _resendError!,
                      color: AppColors.criticalRed,
                      icon: Icons.error_outline,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ] else if (_resendSuccess) ...[
                    _StatusBanner(
                      message: 'Verification email sent. Check your inbox.',
                      color: AppColors.logisticsNavy,
                      icon: Icons.check_circle_outline,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  FilledButton(
                    key: const Key('verify_resend_button'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppRadii.button),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: _isResending ? null : _handleResend,
                    child: _isResending
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.cardWhite,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.send_outlined, size: 18),
                              SizedBox(width: AppSpacing.xs),
                              Text('Resend Verification Email'),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    "Can't find the email? Check your spam folder or try resending in 2 minutes.",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColors.cardWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: const BorderSide(color: AppColors.softBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.paleSignalBlue,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.mark_email_unread_outlined,
                size: 30,
                color: AppColors.logisticsNavy,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Verification Pending',
              style: AppTextStyles.headline,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              "We've sent a verification link to your student email. Please check your inbox to activate your account.",
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _WhyVerifyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.paleSignalBlue.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(
          color: AppColors.paleSignalBlue,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_outlined,
            color: AppColors.logisticsNavy,
            size: 24,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Why verify your email?',
                  style: AppTextStyles.title,
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'Verification helps unlock trusted account capabilities like RSVPing to exclusive events and receiving priority notifications. Please note that event publishing is reserved for approved roles such as staff, club executives, and class representatives.',
                  style: AppTextStyles.bodyMuted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.message,
    required this.color,
    required this.icon,
  });

  final String message;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.input),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMuted.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
