import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../daily_agenda_screen/widgets/add_appointment_bottom_sheet.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with SingleTickerProviderStateMixin {
  final _data = AppData();
  late TabController _tabController;
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _data.addListener(_refresh);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _data.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  DateTime get _weekStart {
    final d = _selectedDay;
    return d.subtract(Duration(days: d.weekday - 1));
  }

  List<DateTime> get _weekDays =>
      List.generate(7, (i) => _weekStart.add(Duration(days: i)));

  List<DateTime> get _monthDays {
    final first = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final last = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0);
    final startPad = first.weekday - 1;
    final endPad = 7 - last.weekday;
    return [
      ...List.generate(
        startPad,
        (i) => first.subtract(Duration(days: startPad - i)),
      ),
      ...List.generate(
        last.day,
        (i) => DateTime(_focusedMonth.year, _focusedMonth.month, i + 1),
      ),
      ...List.generate(
        endPad == 7 ? 0 : endPad,
        (i) => last.add(Duration(days: i + 1)),
      ),
    ];
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  bool _isToday(DateTime d) => _isSameDay(d, DateTime.now());

  List<AppointmentModel> _apptForDay(DateTime d) =>
      _data.getAppointmentsForDay(d);
  int _apptCount(DateTime d) => _apptForDay(d).length;
  double _dayRevenue(DateTime d) => _apptForDay(d)
      .where((a) => a.status == AppointmentStatus.concluido)
      .fold(0, (s, a) => s + a.grossValue);

  int _peakLevel(DateTime d) {
    final c = _apptCount(d);
    if (c == 0) return 0;
    if (c <= 2) return 1;
    if (c <= 4) return 2;
    return 3;
  }

  Color _peakDotColor(int level) {
    switch (level) {
      case 1:
        return const Color(0xFF86EFAC);
      case 2:
        return AppTheme.secondary;
      case 3:
        return AppTheme.error;
      default:
        return Colors.transparent;
    }
  }

  void _prevMonth() => setState(
    () => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1),
  );
  void _nextMonth() => setState(
    () => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1),
  );
  void _prevWeek() => setState(
    () => _selectedDay = _selectedDay.subtract(const Duration(days: 7)),
  );
  void _nextWeek() =>
      setState(() => _selectedDay = _selectedDay.add(const Duration(days: 7)));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppTheme.surfaceLight,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        Text(
                          'Calendário',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: AppTheme.primary,
                          ),
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => AddAppointmentBottomSheet(
                              initialDate: _selectedDay,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                      Tab(text: 'Semanal'),
                      Tab(text: 'Mensal'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildWeeklyView(theme), _buildMonthlyView(theme)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyView(ThemeData theme) {
    return Column(
      children: [
        // Week navigation
        Container(
          color: AppTheme.surfaceLight,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: _prevWeek,
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _weekDays.map((d) {
                    const days = [
                      'Seg',
                      'Ter',
                      'Qua',
                      'Qui',
                      'Sex',
                      'Sáb',
                      'Dom',
                    ];
                    final isSelected = _isSameDay(d, _selectedDay);
                    final isToday = _isToday(d);
                    final count = _apptCount(d);
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDay = d),
                      child: Container(
                        width: 38,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary
                              : (isToday
                                    ? AppTheme.primaryContainer
                                    : Colors.transparent),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Text(
                              days[d.weekday - 1],
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                color: isSelected
                                    ? Colors.white
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${d.day}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : (isToday
                                          ? AppTheme.primary
                                          : theme.colorScheme.onSurface),
                              ),
                            ),
                            if (count > 0)
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.only(top: 2),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : _peakDotColor(_peakLevel(d)),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: _nextWeek,
              ),
            ],
          ),
        ),
        // Selected day appointments
        Expanded(child: _buildDayAppointments(_selectedDay, theme)),
      ],
    );
  }

  Widget _buildDayAppointments(DateTime day, ThemeData theme) {
    final appts = _apptForDay(day);
    final revenue = _dayRevenue(day);

    return Column(
      children: [
        // Day summary
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _DayStat(label: 'Agendamentos', value: '${appts.length}'),
              _DayStat(
                label: 'Concluídos',
                value:
                    '${appts.where((a) => a.status == AppointmentStatus.concluido).length}',
              ),
              _DayStat(
                label: 'Receita',
                value: 'R\$ ${revenue.toStringAsFixed(0)}',
              ),
            ],
          ),
        ),
        Expanded(
          child: appts.isEmpty
              ? Center(
                  child: Text(
                    'Nenhum agendamento',
                    style: GoogleFonts.plusJakartaSans(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: appts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final a = appts[i];
                    final pet = _data.getPet(a.petId);
                    final statusColor = appointmentStatusColor(a.status);
                    final statusBg = appointmentStatusBg(a.status);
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
                            width: 4,
                            height: 48,
                            decoration: BoxDecoration(
                              color: statusColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${a.dateTime.hour.toString().padLeft(2, '0')}:${a.dateTime.minute.toString().padLeft(2, '0')} — ${pet?.name ?? 'Pet'}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  a.serviceName,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: const Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              appointmentStatusLabel(a.status),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMonthlyView(ThemeData theme) {
    final days = _monthDays;
    final monthRevenue = _data.revenueForPeriod(
      DateTime(_focusedMonth.year, _focusedMonth.month, 1),
      DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0),
    );
    final monthPets = _data.petsServedForPeriod(
      DateTime(_focusedMonth.year, _focusedMonth.month, 1),
      DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: _prevMonth,
              ),
              Text(
                _monthLabel(_focusedMonth),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: _nextMonth,
              ),
            ],
          ),
          // Month summary
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _DayStat(
                  label: 'Receita',
                  value: 'R\$ ${monthRevenue.toStringAsFixed(0)}',
                ),
                _DayStat(label: 'Pets Atendidos', value: '$monthPets'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Day headers
          Row(
            children: ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF9E9E9E),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.9,
            ),
            itemCount: days.length,
            itemBuilder: (ctx, i) {
              final d = days[i];
              final isCurrentMonth = d.month == _focusedMonth.month;
              final isSelected = _isSameDay(d, _selectedDay);
              final isToday = _isToday(d);
              final count = _apptCount(d);
              final level = _peakLevel(d);

              return GestureDetector(
                onTap: () => setState(() => _selectedDay = d),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primary
                        : (isToday
                              ? AppTheme.primaryContainer
                              : Colors.transparent),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${d.day}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: isToday || isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isSelected
                              ? Colors.white
                              : (isCurrentMonth
                                    ? theme.colorScheme.onSurface
                                    : const Color(0xFFCCCCCC)),
                        ),
                      ),
                      if (count > 0 && isCurrentMonth)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : _peakDotColor(level),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: const Color(0xFF86EFAC), label: 'Baixo'),
              const SizedBox(width: 16),
              _LegendDot(color: AppTheme.secondary, label: 'Médio'),
              const SizedBox(width: 16),
              _LegendDot(color: AppTheme.error, label: 'Pico'),
            ],
          ),
          const SizedBox(height: 12),
          // Selected day detail
          _buildDayAppointments(_selectedDay, theme),
        ],
      ),
    );
  }

  String _monthLabel(DateTime d) {
    const months = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];
    return '${months[d.month - 1]} ${d.year}';
  }
}

class _DayStat extends StatelessWidget {
  final String label;
  final String value;
  const _DayStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryDark,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: AppTheme.primary,
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}
