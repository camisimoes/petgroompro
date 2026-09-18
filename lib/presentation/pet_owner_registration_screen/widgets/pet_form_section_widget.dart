import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_export.dart';

class PetFormSectionWidget extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController breedController;
  final TextEditingController weightController;
  final TextEditingController ageController;
  final TextEditingController colorController;
  final TextEditingController notesController;
  final String selectedSpecies;
  final Function(String) onSpeciesChanged;
  final String? petImageUrl;
  final Function(String) onImageSelected;
  final bool isTablet;

  const PetFormSectionWidget({
    required this.nameController,
    required this.breedController,
    required this.weightController,
    required this.ageController,
    required this.colorController,
    required this.notesController,
    required this.selectedSpecies,
    required this.onSpeciesChanged,
    required this.petImageUrl,
    required this.onImageSelected,
    required this.isTablet,
    super.key,
  });

  static const List<String> _speciesOptions = [
    'Cachorro',
    'Gato',
    'Coelho',
    'Hamster',
    'Pássaro',
    'Outro',
  ];

  // Sample pet image URLs for demo selection
  static const List<Map<String, String>> _sampleImages = [
    {
      'url': 'https://images.unsplash.com/photo-1692050751434-e72e29ddcc5d',
      'semanticLabel': 'Golden Retriever dog with fluffy golden coat',
    },
    {
      'url': 'https://images.unsplash.com/photo-1626283639028-47f6f70d3fed',
      'semanticLabel': 'Labrador dog with golden coat sitting outdoors',
    },
    {
      'url': 'https://images.unsplash.com/photo-1719092469973-884d215efb38',
      'semanticLabel': 'White Poodle dog with curly fur',
    },
    {
      'url': 'https://images.unsplash.com/photo-1688028005019-78d66e7d0528',
      'semanticLabel': 'Shih Tzu dog with black and white fur',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: AppTheme.secondary.withAlpha(26),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.secondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.pets_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dados do Pet',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.warning,
                      ),
                    ),
                    Text(
                      'Informações do animal',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: AppTheme.warning.withAlpha(204),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photo picker
                _buildPhotoPicker(context, theme),
                const SizedBox(height: 16),
                // Species selector
                _buildSpeciesSelector(theme),
                const SizedBox(height: 12),
                // Fields
                isTablet ? _buildTabletFields(theme) : _buildPhoneFields(theme),
                const SizedBox(height: 12),
                // Notes
                _buildField(
                  controller: notesController,
                  label: 'Observações de Saúde',
                  icon: Icons.medical_information_outlined,
                  maxLines: 3,
                  hint: 'Alergias, medicamentos, comportamento especial...',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoPicker(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Foto do Pet',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            // Current photo or placeholder
            GestureDetector(
              onTap: () => _showImagePicker(context),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceVariantLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: petImageUrl != null
                        ? AppTheme.primary
                        : const Color(0xFFDDDDDD),
                    width: petImageUrl != null ? 2 : 1,
                  ),
                ),
                child: petImageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: CustomImageWidget(
                          imageUrl: petImageUrl!,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          semanticLabel: 'Foto do pet selecionada',
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            color: theme.colorScheme.onSurfaceVariant,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Foto',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(width: 12),
            // Sample quick-select images
            Expanded(
              child: SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _sampleImages.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final img = _sampleImages[i];
                    final isSelected = petImageUrl == img['url'];
                    return GestureDetector(
                      onTap: () => onImageSelected(img['url']!),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: CustomImageWidget(
                            imageUrl: img['url']!,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            semanticLabel: img['semanticLabel']!,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showImagePicker(BuildContext context) {
    // TODO: Replace with image_picker package for production
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Adicionar Foto',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _PickerOption(
              icon: Icons.camera_alt_outlined,
              label: 'Tirar Foto',
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
            _PickerOption(
              icon: Icons.photo_library_outlined,
              label: 'Escolher da Galeria',
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeciesSelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Espécie *',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _speciesOptions.map((species) {
            final isSelected = selectedSpecies == species;
            return GestureDetector(
              onTap: () => onSpeciesChanged(species),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primary
                      : AppTheme.surfaceVariantLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primary
                        : const Color(0xFFDDDDDD),
                  ),
                ),
                child: Text(
                  species,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPhoneFields(ThemeData theme) {
    return Column(
      children: [
        _buildField(
          controller: nameController,
          label: 'Nome do Pet *',
          icon: Icons.pets_rounded,
          validator: (v) => v == null || v.trim().isEmpty
              ? 'Nome do pet é obrigatório'
              : null,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 12),
        _buildField(
          controller: breedController,
          label: 'Raça',
          icon: Icons.category_outlined,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildField(
                controller: weightController,
                label: 'Peso (kg)',
                icon: Icons.monitor_weight_outlined,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildField(
                controller: ageController,
                label: 'Idade (anos)',
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildField(
          controller: colorController,
          label: 'Cor / Pelagem',
          icon: Icons.palette_outlined,
          textCapitalization: TextCapitalization.words,
        ),
      ],
    );
  }

  Widget _buildTabletFields(ThemeData theme) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildField(
                controller: nameController,
                label: 'Nome do Pet *',
                icon: Icons.pets_rounded,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Nome do pet é obrigatório'
                    : null,
                textCapitalization: TextCapitalization.words,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildField(
                controller: breedController,
                label: 'Raça',
                icon: Icons.category_outlined,
                textCapitalization: TextCapitalization.words,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildField(
                controller: weightController,
                label: 'Peso (kg)',
                icon: Icons.monitor_weight_outlined,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildField(
                controller: ageController,
                label: 'Idade (anos)',
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildField(
                controller: colorController,
                label: 'Cor / Pelagem',
                icon: Icons.palette_outlined,
                textCapitalization: TextCapitalization.words,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int maxLines = 1,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          color: const Color(0xFFBBBBBB),
        ),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF6B7280)),
        filled: true,
        fillColor: AppTheme.surfaceVariantLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.secondary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF6B7280),
        ),
      ),
    );
  }
}

class _PickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppTheme.surfaceVariantLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.primary, size: 22),
              const SizedBox(width: 12),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
