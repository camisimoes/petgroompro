import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class AgendaKpiStripWidget extends StatelessWidget {
  final int petsScheduled;
  final int petsCheckedIn;
  final double revenueCollected;

  const AgendaKpiStripWidget({
    required this.petsScheduled,
    required this.petsCheckedIn,
    required this.revenueCollected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: _KpiCard(
              label: 'Agendados',
              value: petsScheduled.toString(),
              icon: Icons.calendar_today_rounded,
              color: AppTheme.statusScheduled,
              bgColor: AppTheme.statusScheduledBg,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _KpiCard(
              label: 'Atendidos',
              value: petsCheckedIn.toString(),
              icon: Icons.pets_rounded,
              color: AppTheme.primary,
              bgColor: AppTheme.primaryContainer,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _KpiCard(
              label: 'Recebido',
              value: 'R\$${revenueCollected.toStringAsFixed(0)}',
              icon: Icons.attach_money_rounded,
              color: AppTheme.success,
              bgColor: AppTheme.successContainer,
              isHighlighted: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final bool isHighlighted;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: isHighlighted ? color : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlighted ? color : const Color(0xFFEEEEEE),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isHighlighted ? Colors.white.withAlpha(51) : bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 18,
              color: isHighlighted ? Colors.white : color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isHighlighted ? Colors.white : theme.colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isHighlighted
                  ? Colors.white.withAlpha(217)
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
