import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../data/app_data.dart';
import '../pet_detail_screen/pet_detail_screen.dart';

class PetsScreen extends StatefulWidget {
  const PetsScreen({super.key});

  @override
  State<PetsScreen> createState() => _PetsScreenState();
}

class _PetsScreenState extends State<PetsScreen> {
  final _data = AppData();
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _data.addListener(_refresh);
  }

  @override
  void dispose() {
    _data.removeListener(_refresh);
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  List<PetModel> get _filtered {
    final sorted = _data.sortedPets;
    if (_query.isEmpty) return sorted;
    final q = _query.toLowerCase();
    return sorted.where((p) {
      final tutor = _data.getTutor(p.tutorId);
      return p.name.toLowerCase().contains(q) ||
          p.breed.toLowerCase().contains(q) ||
          (tutor?.name.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  void _openAddPet() => _showPetForm(null);

  void _showPetForm(PetModel? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PetFormSheet(existing: existing, data: _data),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppTheme.surfaceLight,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pets',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_data.pets.length}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Buscar pet, raça ou tutor...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.pets_outlined,
                            size: 56,
                            color: theme.colorScheme.onSurfaceVariant.withAlpha(
                              100,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _query.isEmpty
                                ? 'Nenhum pet cadastrado'
                                : 'Nenhum resultado',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) {
                        final pet = filtered[i];
                        final tutor = _data.getTutor(pet.tutorId);
                        return _PetCard(
                          pet: pet,
                          tutorName: tutor?.name ?? 'Tutor não encontrado',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PetDetailScreen(petId: pet.id),
                            ),
                          ),
                          onEdit: () => _showPetForm(pet),
                          onDelete: () => _confirmDelete(pet),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPet,
        icon: const Icon(Icons.add),
        label: Text(
          'Novo Pet',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.secondary,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _confirmDelete(PetModel pet) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Excluir Pet',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Deseja excluir ${pet.name}?',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              _data.deletePet(pet.id);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  final PetModel pet;
  final String tutorName;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PetCard({
    required this.pet,
    required this.tutorName,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Icon(
                  Icons.pets,
                  color: AppTheme.secondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pet.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      pet.breed.isNotEmpty ? pet.breed : pet.species,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 12,
                          color: Color(0xFF9E9E9E),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            tutorName,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFF9E9E9E),
                            ),
                            overflow: TextOverflow.ellipsis,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      petSizeLabel(pet.size),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') {
                        onEdit();
                      } else if (v == 'delete')
                        onDelete();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Editar'),
                          ],
                        ),
                      ),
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
                            Text(
                              'Excluir',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                    child: const Icon(
                      Icons.more_vert,
                      color: Color(0xFF9E9E9E),
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Pet Form Sheet ───────────────────────────────────────────────────────────

class _PetFormSheet extends StatefulWidget {
  final PetModel? existing;
  final AppData data;
  const _PetFormSheet({this.existing, required this.data});

  @override
  State<_PetFormSheet> createState() => _PetFormSheetState();
}

class _PetFormSheetState extends State<_PetFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _breedCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _birthCtrl;
  late TextEditingController _obsCtrl;
  late TextEditingController _behaviorCtrl;
  late TextEditingController _allergiesCtrl;
  late TextEditingController _tutorSearchCtrl;
  String _selectedTutorId = '';
  PetSize _size = PetSize.medio;
  PetSex _sex = PetSex.macho;
  String _species = 'Cachorro';

  static const List<String> _speciesOptions = [
    'Cachorro',
    'Gato',
    'Coelho',
    'Hamster',
    'Pássaro',
    'Outro',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _breedCtrl = TextEditingController(text: e?.breed ?? '');
    _weightCtrl = TextEditingController(text: e?.weight?.toString() ?? '');
    _birthCtrl = TextEditingController(text: e?.birthMonthYear ?? '');
    _obsCtrl = TextEditingController(text: e?.observations ?? '');
    _behaviorCtrl = TextEditingController(text: e?.behavior ?? '');
    _allergiesCtrl = TextEditingController(text: e?.allergies ?? '');
    _selectedTutorId =
        e?.tutorId ??
        (widget.data.tutors.isNotEmpty ? widget.data.tutors.first.id : '');
    final initialTutor = widget.data.getTutor(_selectedTutorId);
    _tutorSearchCtrl = TextEditingController(text: initialTutor?.name ?? '');
    _size = e?.size ?? PetSize.medio;
    _sex = e?.sex ?? PetSex.macho;
    _species = e?.species ?? 'Cachorro';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _weightCtrl.dispose();
    _birthCtrl.dispose();
    _obsCtrl.dispose();
    _behaviorCtrl.dispose();
    _allergiesCtrl.dispose();
    _tutorSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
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
                widget.existing == null ? 'Novo Pet' : 'Editar Pet',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              // Tutor searchable autocomplete
              _buildTutorAutocomplete(),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nome do Pet *',
                  prefixIcon: Icon(Icons.pets),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nome obrigatório' : null,
              ),
              const SizedBox(height: 12),
              // Species
              _buildSpeciesSelector(),
              const SizedBox(height: 12),
              TextFormField(
                controller: _breedCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Raça',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildSizeSelector()),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSexSelector()),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Peso (kg)',
                        prefixIcon: Icon(Icons.monitor_weight_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _birthCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nasc. (MM/AAAA)',
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _behaviorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Comportamento',
                  prefixIcon: Icon(Icons.psychology_outlined),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _allergiesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Alergias / Sensibilidades',
                  prefixIcon: Icon(Icons.warning_amber_outlined),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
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
                    backgroundColor: AppTheme.secondary,
                  ),
                  child: Text(
                    widget.existing == null
                        ? 'Cadastrar Pet'
                        : 'Salvar Alterações',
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

  Widget _buildTutorAutocomplete() {
    return Autocomplete<TutorModel>(
      initialValue: TextEditingValue(text: _tutorSearchCtrl.text),
      displayStringForOption: (t) => t.name,
      optionsBuilder: (textEditingValue) {
        final sorted = widget.data.sortedTutors;
        if (textEditingValue.text.isEmpty) return sorted;
        final q = textEditingValue.text.toLowerCase();
        return sorted.where((t) => t.name.toLowerCase().contains(q));
      },
      onSelected: (t) {
        setState(() => _selectedTutorId = t.id);
        _tutorSearchCtrl.text = t.name;
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Tutor Responsável *',
            prefixIcon: Icon(Icons.person_outline),
            suffixIcon: Icon(Icons.search, size: 18),
          ),
          validator: (_) =>
              _selectedTutorId.isEmpty ? 'Selecione o tutor' : null,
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
                  final tutor = options.elementAt(index);
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.person_outline, size: 18),
                    title: Text(
                      tutor.name,
                      style: GoogleFonts.plusJakartaSans(fontSize: 13),
                    ),
                    onTap: () => onSelected(tutor),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTutorId.isEmpty) return;
    final weight = double.tryParse(_weightCtrl.text.replaceAll(',', '.'));
    if (widget.existing == null) {
      widget.data.createPet(
        name: _nameCtrl.text.trim(),
        tutorId: _selectedTutorId,
        breed: _breedCtrl.text.trim(),
        size: _size,
        sex: _sex,
        species: _species,
        birthMonthYear: _birthCtrl.text.trim().isNotEmpty
            ? _birthCtrl.text.trim()
            : null,
        weight: weight,
        observations: _obsCtrl.text.trim(),
        behavior: _behaviorCtrl.text.trim(),
        allergies: _allergiesCtrl.text.trim(),
      );
    } else {
      widget.data.updatePet(
        widget.existing!.copyWith(
          name: _nameCtrl.text.trim(),
          tutorId: _selectedTutorId,
          breed: _breedCtrl.text.trim(),
          size: _size,
          sex: _sex,
          species: _species,
          birthMonthYear: _birthCtrl.text.trim().isNotEmpty
              ? _birthCtrl.text.trim()
              : null,
          weight: weight,
          observations: _obsCtrl.text.trim(),
          behavior: _behaviorCtrl.text.trim(),
          allergies: _allergiesCtrl.text.trim(),
        ),
      );
    }
    Navigator.pop(context);
  }

  Widget _buildSpeciesSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Espécie',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: _speciesOptions.map((s) {
            final sel = _species == s;
            return ChoiceChip(
              label: Text(s, style: GoogleFonts.plusJakartaSans(fontSize: 12)),
              selected: sel,
              onSelected: (_) => setState(() => _species = s),
              selectedColor: AppTheme.primaryContainer,
              checkmarkColor: AppTheme.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSizeSelector() {
    return DropdownButtonFormField<PetSize>(
      initialValue: _size,
      decoration: const InputDecoration(
        labelText: 'Porte',
        prefixIcon: Icon(Icons.straighten_outlined),
      ),
      items: PetSize.values
          .map((s) => DropdownMenuItem(value: s, child: Text(petSizeLabel(s))))
          .toList(),
      onChanged: (v) => setState(() => _size = v ?? PetSize.medio),
    );
  }

  Widget _buildSexSelector() {
    return DropdownButtonFormField<PetSex>(
      initialValue: _sex,
      decoration: const InputDecoration(
        labelText: 'Sexo',
        prefixIcon: Icon(Icons.transgender_outlined),
      ),
      items: PetSex.values
          .map((s) => DropdownMenuItem(value: s, child: Text(petSexLabel(s))))
          .toList(),
      onChanged: (v) => setState(() => _sex = v ?? PetSex.macho),
    );
  }
}