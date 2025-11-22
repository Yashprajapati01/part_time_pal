import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PillTopNavBar extends StatefulWidget {
  final int initialPill;
  final Function(int)? onPillChanged;

  const PillTopNavBar({
    super.key,
    this.initialPill = 0,
    this.onPillChanged,
  });

  @override
  State<PillTopNavBar> createState() => _PillTopNavBarState();
}

class _PillTopNavBarState extends State<PillTopNavBar> {
  late int _selectedPill;

  @override
  void initState() {
    super.initState();
    _selectedPill = widget.initialPill;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Animated selection indicator
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            left: _selectedPill == 0 ? 0 : MediaQuery.of(context).size.width / 2 - 24,
            right: _selectedPill == 1 ? 0 : MediaQuery.of(context).size.width / 2 - 24,
            top: 0,
            bottom: 0,
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),

          // Pills
          Row(
            children: [
              // Jobs pill
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(50),
                  onTap: () {
                    if (_selectedPill != 0) {
                      setState(() => _selectedPill = 0);
                      widget.onPillChanged?.call(0);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Jobs',
                        style: TextStyle(
                          color: _selectedPill == 0
                              ? colorScheme.primary
                              : colorScheme.onPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          fontFamily: GoogleFonts.poppins().fontFamily,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Talents pill
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(50),
                  onTap: () {
                    if (_selectedPill != 1) {
                      setState(() => _selectedPill = 1);
                      widget.onPillChanged?.call(1);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Talents',
                        style: TextStyle(
                          color: _selectedPill == 1
                              ? colorScheme.primary
                              : colorScheme.onPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          fontFamily: GoogleFonts.poppins().fontFamily,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

