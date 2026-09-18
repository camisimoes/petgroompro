import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

enum AppointmentStatus { scheduled, arrived, inProgress, done, paid }

extension AppointmentStatusExt on AppointmentStatus {
  String get label {
    switch (this) {
      case AppointmentStatus.scheduled:
        return 'Agendado';
      case AppointmentStatus.arrived:
        return 'Chegou';
      case AppointmentStatus.inProgress:
        return 'Em Andamento';
      case AppointmentStatus.done:
        return 'Concluído';
      case AppointmentStatus.paid:
        return 'Pago';
    }
  }

  Color get color {
    switch (this) {
      case AppointmentStatus.scheduled:
        return AppTheme.statusScheduled;
      case AppointmentStatus.arrived:
        return AppTheme.statusArrived;
      case AppointmentStatus.inProgress:
        return AppTheme.statusInProgress;
      case AppointmentStatus.done:
        return AppTheme.statusDone;
      case AppointmentStatus.paid:
        return AppTheme.statusPaid;
    }
  }

  Color get bgColor {
    switch (this) {
      case AppointmentStatus.scheduled:
        return AppTheme.statusScheduledBg;
      case AppointmentStatus.arrived:
        return AppTheme.statusArrivedBg;
      case AppointmentStatus.inProgress:
        return AppTheme.statusInProgressBg;
      case AppointmentStatus.done:
        return AppTheme.statusDoneBg;
      case AppointmentStatus.paid:
        return AppTheme.statusPaidBg;
    }
  }

  static AppointmentStatus fromString(String v) {
    switch (v) {
      case 'arrived':
        return AppointmentStatus.arrived;
      case 'inProgress':
        return AppointmentStatus.inProgress;
      case 'done':
        return AppointmentStatus.done;
      case 'paid':
        return AppointmentStatus.paid;
      default:
        return AppointmentStatus.scheduled;
    }
  }
}

class StatusBadgeWidget extends StatelessWidget {
  final AppointmentStatus status;
  const StatusBadgeWidget({required this.status, super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: status.color.withAlpha(77)),
      ),
      child: Text(
        status.label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: status.color,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
