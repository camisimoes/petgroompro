import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import './widgets/add_appointment_bottom_sheet.dart';

class DailyAgendaScreen extends StatefulWidget {
  const DailyAgendaScreen({super.key});

  @override
  State<DailyAgendaScreen> createState() => _DailyAgendaScreenState();
}

class _DailyAgendaScreenState extends State<DailyAgendaScreen> {
  final _data = AppData();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _data.addListener(_refresh);
  }

  @override
  void dispose() {
    _data.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  List<AppointmentModel> get _todayAppointments =>
      _data.getAppointmentsForDay(_selectedDate);

  double get _todayRevenue => _todayAppointments
      .where((a) => a.status == AppointmentStatus.concluido)
      .fold(0.0, (s, a) => s + a.grossValue);

  int get _petsServed => _todayAppointments
      .where((a) => a.status == AppointmentStatus.concluido)
      .map((a) => a.petId)
      .toSet()
      .length;

  void _changeDate(int days) =>
      setState(() => _selectedDate = _selectedDate.add(Duration(days: days)));

  void _openAddAppointment() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddAppointmentBottomSheet(initialDate: _selectedDate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appointments = _todayAppointments;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              color: AppTheme.surfaceLight,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Agenda',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              _formatFullDate(_selectedDate),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => _changeDate(-1),
                      ),
                      GestureDetector(
                        onTap: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (d != null) setState(() => _selectedDate = d);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _isToday(_selectedDate)
                                ? 'Hoje'
                                : '${_selectedDate.day}/${_selectedDate.month}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () => _changeDate(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // KPI strip
                  Row(
                    children: [
                      _KpiChip(
                        label: '${appointments.length} agendamentos',
                        icon: Icons.event_note_outlined,
                        color: AppTheme.info,
                      ),
                      const SizedBox(width: 8),
                      _KpiChip(
                        label: '$_petsServed atendidos',
                        icon: Icons.pets,
                        color: AppTheme.success,
                      ),
                      const SizedBox(width: 8),
                      _KpiChip(
                        label: 'R\$ ${_todayRevenue.toStringAsFixed(0)}',
                        icon: Icons.attach_money,
                        color: AppTheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Appointments list
            Expanded(
              child: appointments.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_available_outlined,
                            size: 56,
                            color: theme.colorScheme.onSurfaceVariant.withAlpha(
                              100,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Nenhum agendamento para este dia',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: _openAddAppointment,
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(
                              'Agendar',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: appointments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) => _AppointmentCard(
                        appointment: appointments[i],
                        data: _data,
                        onStatusChanged: (status) =>
                            _data.updateAppointmentStatus(
                              appointments[i].id,
                              status,
                            ),
                        onDelete: () =>
                            _data.deleteAppointment(appointments[i].id),
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddAppointment,
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  String _formatFullDate(DateTime d) {
    const weekdays = [
      'Segunda',
      'Terça',
      'Quarta',
      'Quinta',
      'Sexta',
      'Sábado',
      'Domingo',
    ];
    const months = [
      'Jan',
      'Fev',
      'Mar',
      'Abr',
      'Mai',
      'Jun',
      'Jul',
      'Ago',
      'Set',
      'Out',
      'Nov',
      'Dez',
    ];
    return '${weekdays[d.weekday - 1]}, ${d.day} de ${months[d.month - 1]} de ${d.year}';
  }
}

class _KpiChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _KpiChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final AppData data;
  final Function(AppointmentStatus) onStatusChanged;
  final VoidCallback onDelete;

  const _AppointmentCard({
    required this.appointment,
    required this.data,
    required this.onStatusChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final pet = data.getPet(appointment.petId);
    final tutor = data.getTutor(appointment.tutorId);
    final statusColor = appointmentStatusColor(appointment.status);
    final statusBg = appointmentStatusBg(appointment.status);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top bar with time and status
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, size: 14, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  '${appointment.dateTime.hour.toString().padLeft(2, '0')}:${appointment.dateTime.minute.toString().padLeft(2, '0')}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    appointmentStatusLabel(appointment.status),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'delete') {
                      onDelete();
                    } else {
                      final status = AppointmentStatus.values.firstWhere(
                        (s) => s.name == v,
                      );
                      onStatusChanged(status);
                    }
                  },
                  itemBuilder: (_) => [
                    ...AppointmentStatus.values.map(
                      (s) => PopupMenuItem(
                        value: s.name,
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: appointmentStatusColor(s),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(appointmentStatusLabel(s)),
                          ],
                        ),
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: Colors.red,
                          ),
                          SizedBox(width: 8),
                          Text('Excluir', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  child: const Icon(
                    Icons.more_vert,
                    size: 20,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Pet photo
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(24),
                    image: pet?.photoUrl != null
                        ? DecorationImage(
                            image: NetworkImage(pet!.photoUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: pet?.photoUrl == null
                      ? const Icon(
                          Icons.pets,
                          color: AppTheme.secondary,
                          size: 22,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet?.name ?? 'Pet',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        tutor?.name ?? '',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.content_cut,
                            size: 13,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              appointment.additionalServiceNames.isNotEmpty
                                  ? '${appointment.serviceName} + ${appointment.additionalServiceNames.join(', ')}'
                                  : appointment.serviceName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (appointment.usesPackage)
                        Row(
                          children: [
                            const Icon(
                              Icons.card_giftcard_outlined,
                              size: 13,
                              color: AppTheme.info,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Usando pacote',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: AppTheme.info,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'R\$ ${appointment.grossValue.toStringAsFixed(2)}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                    if (appointment.cardFeeValue > 0)
                      Text(
                        'Líq: R\$ ${appointment.netValue.toStringAsFixed(2)}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    const SizedBox(height: 4),
                    _PaymentBadge(method: appointment.paymentMethod),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentBadge extends StatelessWidget {
  final PaymentMethod method;
  const _PaymentBadge({required this.method});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (method) {
      PaymentMethod.pix => ('Pix', const Color(0xFF00B4D8)),
      PaymentMethod.cartaoCredito => ('Crédito', const Color(0xFF7C3AED)),
      PaymentMethod.cartaoDebito => ('Débito', const Color(0xFF059669)),
      PaymentMethod.dinheiro => ('Dinheiro', const Color(0xFFF59E0B)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
