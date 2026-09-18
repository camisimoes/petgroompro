import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  final _data = AppData();
  late TabController _tabController;
  String _period = 'today';
  DateTime _customStart = DateTime.now().subtract(const Duration(days: 7));
  DateTime _customEnd = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _data.addListener(_refresh);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _data.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  (DateTime, DateTime) get _range {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (_period) {
      case 'today':
        return (today, today);
      case 'week':
        return (
          today.subtract(Duration(days: today.weekday - 1)),
          today
              .subtract(Duration(days: today.weekday - 1))
              .add(const Duration(days: 6)),
        );
      case 'month':
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month + 1, 0),
        );
      case 'custom':
        return (_customStart, _customEnd);
      default:
        return (today, today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (start, end) = _range;
    final grossRevenue = _data.revenueForPeriod(start, end);
    final netRevenue = _data.netRevenueForPeriod(start, end);
    final cardFees = _data.cardFeesForPeriod(start, end);
    final expenses = _data.expensesForPeriod(start, end);
    final balance = netRevenue - expenses;
    final petsServed = _data.petsServedForPeriod(start, end);
    final serviceCounts = _data.serviceCountForPeriod(start, end);
    final paymentBreakdown = _data.paymentMethodBreakdown(start, end);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              color: AppTheme.surfaceLight,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Relatórios',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Period selector
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _PeriodChip(
                          label: 'Hoje',
                          value: 'today',
                          selected: _period == 'today',
                          onTap: () => setState(() => _period = 'today'),
                        ),
                        const SizedBox(width: 8),
                        _PeriodChip(
                          label: 'Semana',
                          value: 'week',
                          selected: _period == 'week',
                          onTap: () => setState(() => _period = 'week'),
                        ),
                        const SizedBox(width: 8),
                        _PeriodChip(
                          label: 'Mês',
                          value: 'month',
                          selected: _period == 'month',
                          onTap: () => setState(() => _period = 'month'),
                        ),
                        const SizedBox(width: 8),
                        _PeriodChip(
                          label: 'Personalizado',
                          value: 'custom',
                          selected: _period == 'custom',
                          onTap: () => _selectCustomRange(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TabBar(
                    controller: _tabController,
                    labelStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                    ),
                    labelColor: AppTheme.primary,
                    unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                    indicatorColor: AppTheme.primary,
                    tabs: const [
                      Tab(text: 'Financeiro'),
                      Tab(text: 'Operacional'),
                      Tab(text: 'Despesas'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _FinancialTab(
                    grossRevenue: grossRevenue,
                    netRevenue: netRevenue,
                    cardFees: cardFees,
                    expenses: expenses,
                    balance: balance,
                    paymentBreakdown: paymentBreakdown,
                    data: _data,
                    start: start,
                    end: end,
                  ),
                  _OperationalTab(
                    petsServed: petsServed,
                    serviceCounts: serviceCounts,
                    appointments: _data.completedAppointments
                        .where(
                          (a) =>
                              a.dateTime.isAfter(
                                start.subtract(const Duration(seconds: 1)),
                              ) &&
                              a.dateTime.isBefore(
                                end.add(const Duration(days: 1)),
                              ),
                        )
                        .toList(),
                  ),
                  _ExpensesTab(data: _data, start: start, end: end),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectCustomRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: DateTimeRange(start: _customStart, end: _customEnd),
    );
    if (range != null) {
      setState(() {
        _customStart = range.start;
        _customEnd = range.end;
        _period = 'custom';
      });
    }
  }
}

// ─── Financial Tab ────────────────────────────────────────────────────────────

class _FinancialTab extends StatelessWidget {
  final double grossRevenue;
  final double netRevenue;
  final double cardFees;
  final double expenses;
  final double balance;
  final Map<String, double> paymentBreakdown;
  final AppData data;
  final DateTime start;
  final DateTime end;

  const _FinancialTab({
    required this.grossRevenue,
    required this.netRevenue,
    required this.cardFees,
    required this.expenses,
    required this.balance,
    required this.paymentBreakdown,
    required this.data,
    required this.start,
    required this.end,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.6,
            children: [
              _KpiCard(
                label: 'Receita Bruta',
                value: 'R\$ ${grossRevenue.toStringAsFixed(2)}',
                icon: Icons.trending_up,
                color: AppTheme.primary,
              ),
              _KpiCard(
                label: 'Receita Líquida',
                value: 'R\$ ${netRevenue.toStringAsFixed(2)}',
                icon: Icons.account_balance_wallet_outlined,
                color: AppTheme.success,
              ),
              _KpiCard(
                label: 'Taxas de Cartão',
                value: 'R\$ ${cardFees.toStringAsFixed(2)}',
                icon: Icons.credit_card_outlined,
                color: AppTheme.warning,
              ),
              _KpiCard(
                label: 'Saldo',
                value: 'R\$ ${balance.toStringAsFixed(2)}',
                icon: Icons.savings_outlined,
                color: balance >= 0 ? AppTheme.success : AppTheme.error,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Monthly chart
          Text(
            'Faturamento Mensal',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _MonthlyChart(data: data),
          const SizedBox(height: 20),
          // Payment breakdown
          if (paymentBreakdown.isNotEmpty) ...[
            Text(
              'Formas de Pagamento',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _PaymentBreakdownCard(breakdown: paymentBreakdown),
          ],
        ],
      ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  final AppData data;
  const _MonthlyChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final spots = List.generate(12, (i) {
      final start = DateTime(now.year, i + 1, 1);
      final end = DateTime(now.year, i + 2, 0);
      return FlSpot(i.toDouble(), data.revenueForPeriod(start, end));
    });

    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1000,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: Color(0xFFEEEEEE), strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  const months = [
                    'J',
                    'F',
                    'M',
                    'A',
                    'M',
                    'J',
                    'J',
                    'A',
                    'S',
                    'O',
                    'N',
                    'D',
                  ];
                  final i = v.toInt();
                  if (i < 0 || i >= 12) return const SizedBox.shrink();
                  return Text(
                    months[i],
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: const Color(0xFF9E9E9E),
                    ),
                  );
                },
                reservedSize: 20,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppTheme.primary,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.primary.withAlpha(30),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentBreakdownCard extends StatelessWidget {
  final Map<String, double> breakdown;
  const _PaymentBreakdownCard({required this.breakdown});

  @override
  Widget build(BuildContext context) {
    final total = breakdown.values.fold(0.0, (s, v) => s + v);
    final colors = [
      const Color(0xFF00B4D8),
      const Color(0xFF7C3AED),
      const Color(0xFF059669),
      const Color(0xFFF59E0B),
    ];
    final entries = breakdown.entries.toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        children: entries.asMap().entries.map((e) {
          final idx = e.key;
          final entry = e.value;
          final pct = total > 0 ? entry.value / total : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colors[idx % colors.length],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          entry.key,
                          style: GoogleFonts.plusJakartaSans(fontSize: 13),
                        ),
                      ],
                    ),
                    Text(
                      'R\$ ${entry.value.toStringAsFixed(2)} (${(pct * 100).toStringAsFixed(0)}%)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: pct,
                  backgroundColor: const Color(0xFFE5E7EB),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colors[idx % colors.length],
                  ),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Operational Tab ──────────────────────────────────────────────────────────

class _OperationalTab extends StatelessWidget {
  final int petsServed;
  final Map<String, int> serviceCounts;
  final List<AppointmentModel> appointments;

  const _OperationalTab({
    required this.petsServed,
    required this.serviceCounts,
    required this.appointments,
  });

  @override
  Widget build(BuildContext context) {
    final sortedServices = serviceCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final totalServices = serviceCounts.values.fold(0, (s, v) => s + v);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'Pets Atendidos',
                  value: '$petsServed',
                  icon: Icons.pets,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiCard(
                  label: 'Serviços Realizados',
                  value: '$totalServices',
                  icon: Icons.content_cut,
                  color: AppTheme.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Serviços Mais Realizados',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (sortedServices.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: Center(
                child: Text(
                  'Nenhum serviço no período',
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF9E9E9E),
                  ),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: Column(
                children: sortedServices.asMap().entries.map((e) {
                  final i = e.key;
                  final entry = e.value;
                  final pct = totalServices > 0
                      ? entry.value / totalServices
                      : 0.0;
                  return Column(
                    children: [
                      if (i > 0) const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${entry.value}x (${(pct * 100).toStringAsFixed(0)}%)',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: pct,
                              backgroundColor: const Color(0xFFE5E7EB),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.primary,
                              ),
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Expenses Tab ─────────────────────────────────────────────────────────────

class _ExpensesTab extends StatelessWidget {
  final AppData data;
  final DateTime start;
  final DateTime end;

  const _ExpensesTab({
    required this.data,
    required this.start,
    required this.end,
  });

  @override
  Widget build(BuildContext context) {
    final expenses =
        data.expenses
            .where(
              (e) =>
                  e.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
                  e.date.isBefore(end.add(const Duration(days: 1))),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    final total = expenses.fold(0.0, (s, e) => s + e.amount);

    return Column(
      children: [
        if (expenses.isNotEmpty)
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total de Despesas',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.error,
                  ),
                ),
                Text(
                  'R\$ ${total.toStringAsFixed(2)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.error,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: expenses.isEmpty
              ? Center(
                  child: Text(
                    'Nenhuma despesa no período',
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: expenses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final e = expenses[i];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFEEEEEE)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: e.color.withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(e.icon, color: e.color, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.description,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  e.category,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: const Color(0xFF9E9E9E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'R\$ ${e.amount.toStringAsFixed(2)}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.error,
                                ),
                              ),
                              Text(
                                '${e.date.day.toString().padLeft(2, '0')}/${e.date.month.toString().padLeft(2, '0')}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: const Color(0xFF9E9E9E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: Color(0xFFCCCCCC),
                            ),
                            onPressed: () => data.deleteExpense(e.id),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        // Add expense FAB area
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => _showAddExpense(context, data),
              icon: const Icon(Icons.add),
              label: Text(
                'Registrar Despesa',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddExpense(BuildContext context, AppData data) {
    final descCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final catCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDDDDD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Nova Despesa',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: catCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Categoria',
                prefixIcon: Icon(Icons.category_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: descCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descrição *',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Valor (R\$) *',
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () {
                  final amount = double.tryParse(
                    amtCtrl.text.replaceAll(',', '.'),
                  );
                  if (descCtrl.text.trim().isEmpty || amount == null) return;
                  data.createExpense(
                    category: catCtrl.text.trim().isNotEmpty
                        ? catCtrl.text.trim()
                        : 'Geral',
                    description: descCtrl.text.trim(),
                    amount: amount,
                    date: DateTime.now(),
                    icon: Icons.receipt_outlined,
                    color: AppTheme.error,
                  );
                  Navigator.pop(ctx);
                },
                style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
                child: Text(
                  'Registrar',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Shared widgets ───────────────────────────────────────────────────────────

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;
  const _PeriodChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.surfaceVariantLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppTheme.primary : const Color(0xFFDDDDDD),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }
}
