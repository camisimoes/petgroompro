import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _data = AppData();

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

  void _editPrice(ServiceModel svc) {
    final ctrl = TextEditingController(text: svc.price.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Editar Preço',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              svc.name,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Novo Valor (R\$)',
                prefixIcon: Icon(Icons.attach_money),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final price = double.tryParse(ctrl.text.replaceAll(',', '.'));
              if (price != null && price >= 0) {
                _data.updateServicePrice(svc.id, price);
              }
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mainSvcs = _data.mainServices;
    final additionalSvcs = _data.additionalServices;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: AppTheme.surfaceLight,
              elevation: 0,
              scrolledUnderElevation: 1,
              title: Text(
                'Serviços',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Info banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.infoContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppTheme.info,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Toque no ícone de edição para alterar o valor de qualquer serviço.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppTheme.info,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Main services
                  Text(
                    'Serviços Principais',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                    ),
                    child: Column(
                      children: mainSvcs.asMap().entries.map((entry) {
                        final i = entry.key;
                        final svc = entry.value;
                        return Column(
                          children: [
                            if (i > 0) const Divider(height: 1),
                            _ServiceTile(
                              svc: svc,
                              onEdit: () => _editPrice(svc),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Additional services
                  Row(
                    children: [
                      Text(
                        'Serviços Adicionais',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Podem ser combinados com outros serviços',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: AppTheme.warning,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.visible,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                    ),
                    child: Column(
                      children: additionalSvcs.asMap().entries.map((entry) {
                        final i = entry.key;
                        final svc = entry.value;
                        return Column(
                          children: [
                            if (i > 0) const Divider(height: 1),
                            _ServiceTile(
                              svc: svc,
                              onEdit: () => _editPrice(svc),
                              isAdditional: true,
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Packages info
                  Text(
                    'Pacotes Disponíveis',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._data.packageTemplates.map(
                    (pkg) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _PackageInfoCard(template: pkg, data: _data),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final ServiceModel svc;
  final VoidCallback onEdit;
  final bool isAdditional;
  const _ServiceTile({
    required this.svc,
    required this.onEdit,
    this.isAdditional = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: isAdditional
              ? AppTheme.secondaryContainer
              : AppTheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          isAdditional ? Icons.add_circle_outline : Icons.content_cut,
          color: isAdditional ? AppTheme.warning : AppTheme.primary,
          size: 18,
        ),
      ),
      title: Text(
        svc.name,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: svc.isConfigurablePrice
          ? Text(
              'Valor configurável',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: const Color(0xFF9E9E9E),
              ),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'R\$ ${svc.price.toStringAsFixed(2)}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(
              Icons.edit_outlined,
              size: 18,
              color: Color(0xFF9E9E9E),
            ),
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}

class _PackageInfoCard extends StatelessWidget {
  final PackageTemplate template;
  final AppData data;
  const _PackageInfoCard({required this.template, required this.data});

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
              const Icon(
                Icons.card_giftcard_outlined,
                color: AppTheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                template.name,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...template.services.entries.map((e) {
            final svc = data.getService(e.key);
            final name = e.key == 'transport'
                ? 'Transporte'
                : (svc?.name ?? e.key);
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 14,
                    color: AppTheme.success,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${e.value}x $name',
                    style: GoogleFonts.plusJakartaSans(fontSize: 13),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 6),
          Text(
            'Valor definido no momento da contratação',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: const Color(0xFF9E9E9E),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
