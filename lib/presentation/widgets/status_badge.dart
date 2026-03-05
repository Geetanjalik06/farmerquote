import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase().trim();

    final colors = <String, List<Color>>{
      'pending': [const Color(0xFFFEF9C3), const Color(0xFF854D0E)],
      'preparing': [const Color(0xFFDBEAFE), const Color(0xFF1E40AF)],
      'ready': [const Color(0xFFFED7AA), const Color(0xFF92400E)],
      'delivered': [const Color(0xFFDCFCE7), const Color(0xFF166534)],
    };

    final pair = colors[s] ?? [AppColors.amberLight, AppColors.textMid];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: pair[0],
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        s.isEmpty ? 'unknown' : s,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: pair[1],
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

