import 'package:flutter/material.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/core/services/biometric_auth_service.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_border_radius.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_spacing.dart';

/// Earnings card widget with obscured/visible toggle
class EarningsCard extends StatefulWidget {
  final double totalEarnings;
  final bool isVisible;
  final VoidCallback onAuthSuccess;
  final VoidCallback onToggleVisibility;

  const EarningsCard({
    super.key,
    required this.totalEarnings,
    required this.isVisible,
    required this.onAuthSuccess,
    required this.onToggleVisibility,
  });

  @override
  State<EarningsCard> createState() => _EarningsCardState();
}

class _EarningsCardState extends State<EarningsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    if (widget.isVisible) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(EarningsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible != oldWidget.isVisible) {
      if (widget.isVisible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleEyeIconTap() async {
    if (widget.isVisible) {
      widget.onToggleVisibility();
    } else {
      await _authenticateWithBiometrics();
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    final biometricService = getIt<BiometricAuthService>();

    // Try to authenticate - let the system handle availability
    try {
      print('DEBUG: Starting authentication...');
      final authenticated = await biometricService.authenticate(
        reason: 'Authenticate to view your earnings',
        useErrorDialogs: true, // Show system error dialogs
        stickyAuth: true,
      );

      print('DEBUG: Authentication result: $authenticated');
      if (authenticated) {
        widget.onAuthSuccess();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Authentication cancelled or failed')),
          );
        }
      }
    } catch (e) {
      print('DEBUG: Authentication exception: $e');
      // If there's an exception, show error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: DashboardBorderRadius.card,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(DashboardSpacing.cardPadding),
      child: Row(
        children: [
          // Wallet icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.account_balance_wallet,
              size: 24,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: DashboardSpacing.elementSpacing),

          // Earnings info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Total Income',
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Text(
                      widget.isVisible
                          ? '₹ ${widget.totalEarnings.toStringAsFixed(2)}'
                          : '•••••',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Eye icon toggle
          IconButton(
            icon: Icon(
              widget.isVisible ? Icons.visibility : Icons.visibility_off,
              color: colorScheme.onSurfaceVariant,
              size: 22,
            ),
            onPressed: _handleEyeIconTap,
          ),
        ],
      ),
    );
  }
}
