import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

class FinancialKpiGridWidget extends StatelessWidget {
  final double revenueToday;
  final double revenueMonth;
  final int petsServedToday;
  final double pendingPayments;
  final double expensesToday;
  final double netProfitToday;

  const FinancialKpiGridWidget({
    required this.revenueToday,
    required this.revenueMonth,
    required this.petsServedToday,
    required this.pendingPayments,
    required this.expensesToday,
    required this.netProfitToday,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                label: 'Faturamento Hoje',
                value: 'R\$ ${revenueToday.toStringAsFixed(2)}',
                icon: Icons.today_rounded,
                color: AppTheme.primary,
                bgColor: AppTheme.primaryContainer,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                label: 'Faturamento Mensal',
                value: 'R\$ ${revenueMonth.toStringAsFixed(0)}',
                icon: Icons.calendar_month_rounded,
                color: AppTheme.info,
                bgColor: AppTheme.infoContainer,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                label: 'Pets Atendidos',
                value: petsServedToday.toString(),
                icon: Icons.pets_rounded,
                color: AppTheme.statusArrived,
                bgColor: AppTheme.statusArrivedBg,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                label: 'Pagamentos Pendentes',
                value: 'R\$ ${pendingPayments.toStringAsFixed(0)}',
                icon: Icons.pending_actions_rounded,
                color: AppTheme.warning,
                bgColor: AppTheme.warningContainer,
                isAlert: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                label: 'Gastos Hoje',
                value: 'R\$ ${expensesToday.toStringAsFixed(2)}',
                icon: Icons.shopping_cart_outlined,
                color: AppTheme.error,
                bgColor: AppTheme.errorContainer,
                isAlert: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                label: 'Lucro Líquido',
                value: 'R\$ ${netProfitToday.toStringAsFixed(2)}',
                icon: Icons.account_balance_wallet_outlined,
                color: AppTheme.success,
                bgColor: AppTheme.successContainer,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final bool isAlert;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isAlert ? bgColor : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAlert ? color.withAlpha(77) : const Color(0xFFEEEEEE),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isAlert ? color.withAlpha(31) : bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              if (isAlert)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isAlert ? color : theme.colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: isAlert
                  ? color.withAlpha(204)
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
