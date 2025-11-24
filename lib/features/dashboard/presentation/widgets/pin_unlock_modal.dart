import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_border_radius.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_spacing.dart';

/// PIN unlock modal for earnings reveal
class PinUnlockModal extends StatefulWidget {
  final Function(String pin) onPinEntered;
  final int pinLength;

  const PinUnlockModal({
    super.key,
    required this.onPinEntered,
    this.pinLength = 4,
  });

  @override
  State<PinUnlockModal> createState() => _PinUnlockModalState();
}

class _PinUnlockModalState extends State<PinUnlockModal>
    with SingleTickerProviderStateMixin {
  final List<String> _pin = [];
  String? _errorMessage;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onNumberPressed(String number) {
    if (_pin.length < widget.pinLength) {
      setState(() {
        _pin.add(number);
        _errorMessage = null;
      });

      if (_pin.length == widget.pinLength) {
        widget.onPinEntered(_pin.join());
      }
    }
  }

  void _onBackspacePressed() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin.removeLast();
        _errorMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: DashboardBorderRadius.modal),
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(DashboardSpacing.cardPadding * 1.5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              'Enter PIN',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your 4-digit PIN to view earnings',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DashboardSpacing.sectionSpacing),

            // PIN circles
            AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_shakeAnimation.value, 0),
                  child: child,
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.pinLength,
                  (index) => Container(
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index < _pin.length
                          ? colorScheme.primary
                          : colorScheme.outlineVariant,
                    ),
                  ),
                ),
              ),
            ),

            // Error message
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: TextStyle(fontSize: 12, color: colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ],

            const SizedBox(height: DashboardSpacing.sectionSpacing),

            // Numeric keypad
            _buildKeypad(colorScheme),

            const SizedBox(height: 12),

            // Help text
            Text(
              'No PIN set? Set it in Profile settings',
              style: TextStyle(
                fontSize: 11,
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad(ColorScheme colorScheme) {
    return Column(
      children: [
        _buildKeypadRow(['1', '2', '3'], colorScheme),
        const SizedBox(height: 12),
        _buildKeypadRow(['4', '5', '6'], colorScheme),
        const SizedBox(height: 12),
        _buildKeypadRow(['7', '8', '9'], colorScheme),
        const SizedBox(height: 12),
        _buildKeypadRow(['', '0', 'backspace'], colorScheme),
      ],
    );
  }

  Widget _buildKeypadRow(List<String> numbers, ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: numbers.map((number) {
        if (number.isEmpty) {
          return const SizedBox(width: 64, height: 64);
        }

        if (number == 'backspace') {
          return _buildKeypadButton(
            colorScheme: colorScheme,
            child: Icon(Icons.backspace_outlined, color: colorScheme.onSurface),
            onPressed: _onBackspacePressed,
          );
        }

        return _buildKeypadButton(
          colorScheme: colorScheme,
          child: Text(
            number,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          onPressed: () => _onNumberPressed(number),
        );
      }).toList(),
    );
  }

  Widget _buildKeypadButton({
    required ColorScheme colorScheme,
    required Widget child,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(32),
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.surfaceContainerHighest,
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}
