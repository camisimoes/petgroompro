import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../../../data/app_data.dart';

class AddAppointmentBottomSheet extends StatefulWidget {
  final DateTime? initialDate;
  const AddAppointmentBottomSheet({this.initialDate, super.key});

  @override
  State<AddAppointmentBottomSheet> createState() =>
      _AddAppointmentBottomSheetState();
}

class _AddAppointmentBottomSheetState extends State<AddAppointmentBottomSheet> {
  final _data = AppData();
  final _formKey = GlobalKey<FormState>();
  final _obsCtrl = TextEditingController();
  final _cardFeeCtrl = TextEditingController();
  final _petSearchCtrl = TextEditingController();

  String? _selectedPetId;
  String? _selectedServiceId;
  final List<String> _selectedAdditionalIds = [];
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  PaymentMethod _paymentMethod = PaymentMethod.pix;
  bool _usesPackage = false;
  String? _selectedPackageId;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _selectedTime = TimeOfDay.now();
    if (_data.services.isNotEmpty) {
      _selectedServiceId = _data.mainServices.isNotEmpty
          ? _data.mainServices.first.id
          : null;
    }
    final allPets = _data.mainServices.isNotEmpty ? [] : [];
    if (_data.getPetsForTutor('').length >= 0) {
      // ... Remove this block ...
    }
    // ... Add this block ...
    if (_data.getPet('') != null) {}
  }

  @override
  void dispose() {
    _obsCtrl.dispose();
    _cardFeeCtrl.dispose();
    _petSearchCtrl.dispose();
    super.dispose();
  }

  double get _baseValue {
    final svc = _data.getService(_selectedServiceId ?? '');
    return svc?.price ?? 0;
  }

  double get _additionalsValue => _selectedAdditionalIds.fold(0.0, (s, id) {
    final svc = _data.getService(id);
    return s + (svc?.price ?? 0);
  });

  double get _totalGross => _baseValue + _additionalsValue;

  double get _cardFeePercent =>
      double.tryParse(_cardFeeCtrl.text.replaceAll(',', '.')) ?? 0;

  double get _cardFeeValue => _isCard ? _totalGross * _cardFeePercent / 100 : 0;

  double get _netValue => _totalGross - _cardFeeValue;

  bool get _isCard =>
      _paymentMethod == PaymentMethod.cartaoCredito ||
      _paymentMethod == PaymentMethod.cartaoDebito;

  List<PetPackage> get _availablePackages {
    if (_selectedPetId == null) return [];
    return _data.getActivePackagesForPet(_selectedPetId!).where((p) {
      if (_selectedServiceId == null) return false;
      return p.remaining.containsKey(_selectedServiceId!) &&
          p.remaining[_selectedServiceId!]! > 0;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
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
                'Novo Agendamento',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),

              // Pet searchable autocomplete
              _buildPetAutocomplete(theme),
              const SizedBox(height: 12),

              // Service selector
              DropdownButtonFormField<String>(
                initialValue: _selectedServiceId,
                decoration: const InputDecoration(
                  labelText: 'Serviço *',
                  prefixIcon: Icon(Icons.content_cut),
                ),
                items: _data.mainServices
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(
                          '${s.name}  •  R\$ ${s.price.toStringAsFixed(0)}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() {
                  _selectedServiceId = v;
                  _selectedPackageId = null;
                  _usesPackage = false;
                }),
                validator: (v) => v == null ? 'Selecione o serviço' : null,
              ),
              const SizedBox(height: 12),

              // Additional services
              Text(
                'Adicionais',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: _data.additionalServices.map((s) {
                  final sel = _selectedAdditionalIds.contains(s.id);
                  return FilterChip(
                    label: Text(
                      '${s.name}  +R\$ ${s.price.toStringAsFixed(0)}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12),
                    ),
                    selected: sel,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _selectedAdditionalIds.add(s.id);
                      } else {
                        _selectedAdditionalIds.remove(s.id);
                      }
                    }),
                    selectedColor: AppTheme.primary.withAlpha(30),
                    checkmarkColor: AppTheme.primary,
                    side: BorderSide(
                      color: sel ? AppTheme.primary : const Color(0xFFDDDDDD),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              // Date & Time
              Row(
                children: [
                  Expanded(
                    child: _DatePickerField(
                      date: _selectedDate,
                      onChanged: (d) => setState(() => _selectedDate = d),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimePickerField(
                      time: _selectedTime,
                      onChanged: (t) => setState(() => _selectedTime = t),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Package option
              if (_availablePackages.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.infoContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.card_giftcard_outlined,
                            color: AppTheme.info,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Usar Pacote',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.info,
                            ),
                          ),
                          const Spacer(),
                          Switch(
                            value: _usesPackage,
                            onChanged: (v) => setState(() {
                              _usesPackage = v;
                              if (!v) _selectedPackageId = null;
                            }),
                            activeThumbColor: AppTheme.info,
                          ),
                        ],
                      ),
                      if (_usesPackage) ...[
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedPackageId,
                          decoration: const InputDecoration(
                            labelText: 'Selecionar Pacote',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          items: _availablePackages
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p.id,
                                  child: Text(
                                    '${p.packageName} (${p.remaining[_selectedServiceId!]} restantes)',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedPackageId = v),
                          validator: (v) => _usesPackage && v == null
                              ? 'Selecione o pacote'
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Payment method
              Text(
                'Forma de Pagamento',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              _buildPaymentSelector(),
              const SizedBox(height: 12),

              // Card fee
              if (_isCard) ...[
                TextFormField(
                  controller: _cardFeeCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Taxa do Cartão (%)',
                    prefixIcon: Icon(Icons.percent),
                    suffixText: '%',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
              ],

              // Value summary
              _buildValueSummary(theme),
              const SizedBox(height: 12),

              // Observations
              TextFormField(
                controller: _obsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Observações',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                  ),
                  child: Text(
                    'Agendar',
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
      ),
    );
  }

  Widget _buildPetAutocomplete(ThemeData theme) {
    return Autocomplete<PetModel>(
      initialValue: TextEditingValue(text: _petSearchCtrl.text),
      displayStringForOption: (p) {
        final tutor = _data.getTutor(p.tutorId);
        return '${p.name}${tutor != null ? ' (${tutor.name})' : ''}';
      },
      optionsBuilder: (textEditingValue) {
        final sortedPets = List<PetModel>.from(
          _data.pets,
        )..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        if (textEditingValue.text.isEmpty) return sortedPets;
        final q = textEditingValue.text.toLowerCase();
        return sortedPets.where((p) {
          final tutor = _data.getTutor(p.tutorId);
          return p.name.toLowerCase().contains(q) ||
              (tutor?.name.toLowerCase().contains(q) ?? false);
        });
      },
      onSelected: (p) {
        setState(() {
          _selectedPetId = p.id;
          _selectedPackageId = null;
          _usesPackage = false;
        });
        final tutor = _data.getTutor(p.tutorId);
        _petSearchCtrl.text =
            '${p.name}${tutor != null ? ' (${tutor.name})' : ''}';
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          decoration: const InputDecoration(
            labelText: 'Pet *',
            prefixIcon: Icon(Icons.pets),
            suffixIcon: Icon(Icons.search, size: 18),
          ),
          validator: (_) => _selectedPetId == null ? 'Selecione o pet' : null,
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final pet = options.elementAt(index);
                  final tutor = _data.getTutor(pet.tutorId);
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.pets, size: 18),
                    title: Text(
                      pet.name,
                      style: GoogleFonts.plusJakartaSans(fontSize: 13),
                    ),
                    subtitle: tutor != null
                        ? Text(
                            tutor.name,
                            style: GoogleFonts.plusJakartaSans(fontSize: 11),
                          )
                        : null,
                    onTap: () => onSelected(pet),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaymentSelector() {
    return Row(
      children: PaymentMethod.values.map((m) {
        final sel = _paymentMethod == m;
        final label = _shortLabel(m);
        final icon = _paymentIcon(m);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => setState(() {
                _paymentMethod = m;
                if (!_isCard) _cardFeeCtrl.clear();
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: sel
                      ? AppTheme.primaryContainer
                      : AppTheme.surfaceVariantLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: sel ? AppTheme.primary : const Color(0xFFDDDDDD),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      icon,
                      size: 18,
                      color: sel ? AppTheme.primary : const Color(0xFF9E9E9E),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                        color: sel ? AppTheme.primary : const Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildValueSummary(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _ValueRow('Serviço', 'R\$ ${_baseValue.toStringAsFixed(2)}'),
          if (_additionalsValue > 0)
            _ValueRow(
              'Adicionais',
              '+ R\$ ${_additionalsValue.toStringAsFixed(2)}',
            ),
          _ValueRow(
            'Valor Bruto',
            'R\$ ${_totalGross.toStringAsFixed(2)}',
            bold: true,
          ),
          if (_isCard && _cardFeePercent > 0) ...[
            _ValueRow(
              'Taxa (${_cardFeePercent.toStringAsFixed(1)}%)',
              '- R\$ ${_cardFeeValue.toStringAsFixed(2)}',
              color: AppTheme.error,
            ),
            const Divider(height: 12),
            _ValueRow(
              'Valor Líquido',
              'R\$ ${_netValue.toStringAsFixed(2)}',
              bold: true,
              color: AppTheme.primary,
            ),
          ],
        ],
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPetId == null) return;
    final pet = _data.getPet(_selectedPetId!);
    if (pet == null) return;
    final tutor = _data.getTutor(pet.tutorId);
    final svc = _data.getService(_selectedServiceId!);
    if (svc == null) return;

    final additionalNames = _selectedAdditionalIds
        .map((id) => _data.getService(id)?.name ?? '')
        .where((n) => n.isNotEmpty)
        .toList();
    final dt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    _data.createAppointment(
      petId: pet.id,
      tutorId: tutor?.id ?? pet.tutorId,
      dateTime: dt,
      serviceId: svc.id,
      serviceName: svc.name,
      serviceValue: svc.price,
      additionalServiceIds: List.from(_selectedAdditionalIds),
      additionalServiceNames: additionalNames,
      additionalsValue: _additionalsValue,
      packageId: _usesPackage ? _selectedPackageId : null,
      usesPackage: _usesPackage && _selectedPackageId != null,
      paymentMethod: _paymentMethod,
      cardFeePercent: _cardFeePercent,
      grossValue: _totalGross,
      cardFeeValue: _cardFeeValue,
      netValue: _netValue,
      observations: _obsCtrl.text.trim(),
    );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Agendamento criado com sucesso!',
          style: GoogleFonts.plusJakartaSans(color: Colors.white),
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  String _shortLabel(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.pix:
        return 'Pix';
      case PaymentMethod.cartaoCredito:
        return 'Crédito';
      case PaymentMethod.cartaoDebito:
        return 'Débito';
      case PaymentMethod.dinheiro:
        return 'Dinheiro';
    }
  }

  IconData _paymentIcon(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.pix:
        return Icons.qr_code_rounded;
      case PaymentMethod.cartaoCredito:
        return Icons.credit_card;
      case PaymentMethod.cartaoDebito:
        return Icons.credit_card_outlined;
      case PaymentMethod.dinheiro:
        return Icons.money_outlined;
    }
  }
}

class _ValueRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  const _ValueRow(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: const Color(0xFF4A4A4A),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: color ?? const Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final DateTime date;
  final Function(DateTime) onChanged;
  const _DatePickerField({required this.date, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (d != null) onChanged(d);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariantLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: Color(0xFF6B7280),
            ),
            const SizedBox(width: 8),
            Text(
              '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
              style: GoogleFonts.plusJakartaSans(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimePickerField extends StatelessWidget {
  final TimeOfDay time;
  final Function(TimeOfDay) onChanged;
  const _TimePickerField({required this.time, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final t = await showTimePicker(context: context, initialTime: time);
        if (t != null) onChanged(t);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariantLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time, size: 16, color: Color(0xFF6B7280)),
            const SizedBox(width: 8),
            Text(
              time.format(context),
              style: GoogleFonts.plusJakartaSans(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
