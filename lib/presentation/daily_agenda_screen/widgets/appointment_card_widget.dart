import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';
import '../../../widgets/custom_image_widget.dart';
import '../../../widgets/status_badge_widget.dart';

class Appointment {
  final String petName;
  final String petSpecies;
  final String petBreed;
  final String tutorName;
  final String timeSlot;
  final String status;
  final String serviceType;
  final double serviceValue;
  final String petImageUrl;
  final String petImageSemanticLabel;

  const Appointment({
    required this.petName,
    required this.petSpecies,
    required this.petBreed,
    required this.tutorName,
    required this.timeSlot,
    required this.status,
    required this.serviceType,
    required this.serviceValue,
    required this.petImageUrl,
    required this.petImageSemanticLabel,
  });
}

class AppointmentCardWidget extends StatefulWidget {
  final Appointment appointment;
  final Duration animationDelay;
  final Function(String) onStatusChange;

  const AppointmentCardWidget({
    required this.appointment,
    required this.animationDelay,
    required this.onStatusChange,
    super.key,
  });

  @override
  State<AppointmentCardWidget> createState() => _AppointmentCardWidgetState();
}

class _AppointmentCardWidgetState extends State<AppointmentCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(widget.animationDelay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  AppointmentStatus get _status =>
      AppointmentStatusExt.fromString(widget.appointment.status);

  String? _nextStatus() {
    switch (widget.appointment.status) {
      case 'scheduled':
        return 'arrived';
      case 'arrived':
        return 'inProgress';
      case 'inProgress':
        return 'done';
      case 'done':
        return 'paid';
      default:
        return null;
    }
  }

  String? _nextStatusLabel() {
    switch (widget.appointment.status) {
      case 'scheduled':
        return 'Check-in';
      case 'arrived':
        return 'Iniciar';
      case 'inProgress':
        return 'Concluir';
      case 'done':
        return 'Receber';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nextStatus = _nextStatus();
    final nextLabel = _nextStatusLabel();

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(14),
            border: Border(
              left: BorderSide(color: _status.color, width: 4),
              top: const BorderSide(color: Color(0xFFEEEEEE)),
              right: const BorderSide(color: Color(0xFFEEEEEE)),
              bottom: const BorderSide(color: Color(0xFFEEEEEE)),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              splashColor: AppTheme.primaryContainer,
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Pet image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CustomImageWidget(
                            imageUrl: widget.appointment.petImageUrl,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            semanticLabel:
                                widget.appointment.petImageSemanticLabel,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    widget.appointment.petName,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.surfaceVariantLight,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      widget.appointment.petSpecies,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.appointment.petBreed,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person_outline,
                                    size: 12,
                                    color: Color(0xFF9E9E9E),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    widget.appointment.tutorName,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Time + status
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 13,
                                  color: Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  widget.appointment.timeSlot,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            StatusBadgeWidget(status: _status),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(height: 1, color: const Color(0xFFF0F0F0)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const CustomIconWidget(
                          iconName: 'content_cut',
                          color: Color(0xFF6B7280),
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.appointment.serviceType,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          'R\$ ${widget.appointment.serviceValue.toStringAsFixed(2)}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (nextStatus != null) ...[
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 32,
                            child: FilledButton(
                              onPressed: () =>
                                  widget.onStatusChange(nextStatus),
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    _status == AppointmentStatus.done
                                    ? AppTheme.secondary
                                    : AppTheme.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                minimumSize: const Size(0, 32),
                              ),
                              child: Text(
                                nextLabel!,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}