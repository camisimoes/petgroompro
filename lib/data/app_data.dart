import 'package:flutter/material.dart';

// ─── ENUMS ───────────────────────────────────────────────────────────────────

enum PetSize { pequeno, medio, grande, gigante }

enum PetSex { macho, femea }

enum AppointmentStatus {
  agendado,
  confirmado,
  emAtendimento,
  concluido,
  cancelado,
  naoCompareceu,
}

enum PaymentMethod { pix, cartaoCredito, cartaoDebito, dinheiro }

// ─── MODELS ──────────────────────────────────────────────────────────────────

class TutorModel {
  final String id;
  String name;
  String whatsapp;
  String address;
  String observations;

  TutorModel({
    required this.id,
    required this.name,
    required this.whatsapp,
    this.address = '',
    this.observations = '',
  });

  TutorModel copyWith({
    String? name,
    String? whatsapp,
    String? address,
    String? observations,
  }) => TutorModel(
    id: id,
    name: name ?? this.name,
    whatsapp: whatsapp ?? this.whatsapp,
    address: address ?? this.address,
    observations: observations ?? this.observations,
  );
}

class PetModel {
  final String id;
  String name;
  String tutorId;
  String breed;
  PetSize size;
  PetSex sex;
  String species;
  String? birthMonthYear;
  double? weight;
  String observations;
  String behavior;
  String allergies;
  String? photoUrl;

  PetModel({
    required this.id,
    required this.name,
    required this.tutorId,
    this.breed = '',
    this.size = PetSize.medio,
    this.sex = PetSex.macho,
    this.species = 'Cachorro',
    this.birthMonthYear,
    this.weight,
    this.observations = '',
    this.behavior = '',
    this.allergies = '',
    this.photoUrl,
  });

  PetModel copyWith({
    String? name,
    String? tutorId,
    String? breed,
    PetSize? size,
    PetSex? sex,
    String? species,
    String? birthMonthYear,
    double? weight,
    String? observations,
    String? behavior,
    String? allergies,
    String? photoUrl,
  }) => PetModel(
    id: id,
    name: name ?? this.name,
    tutorId: tutorId ?? this.tutorId,
    breed: breed ?? this.breed,
    size: size ?? this.size,
    sex: sex ?? this.sex,
    species: species ?? this.species,
    birthMonthYear: birthMonthYear ?? this.birthMonthYear,
    weight: weight ?? this.weight,
    observations: observations ?? this.observations,
    behavior: behavior ?? this.behavior,
    allergies: allergies ?? this.allergies,
    photoUrl: photoUrl ?? this.photoUrl,
  );
}

class ServiceModel {
  final String id;
  String name;
  double price;
  bool isAdditional;
  bool isConfigurablePrice;

  ServiceModel({
    required this.id,
    required this.name,
    required this.price,
    this.isAdditional = false,
    this.isConfigurablePrice = false,
  });
}

class PackageTemplate {
  final String id;
  final String name;
  final Map<String, int> services; // serviceId -> quantity

  const PackageTemplate({
    required this.id,
    required this.name,
    required this.services,
  });
}

class PetPackage {
  final String id;
  final String petId;
  final String packageTemplateId;
  final String packageName;
  double pricePaid;
  final DateTime contractDate;
  DateTime? expiryDate;
  Map<String, int> remaining; // serviceId -> remaining count
  Map<String, int> total; // serviceId -> total count
  bool isActive;

  PetPackage({
    required this.id,
    required this.petId,
    required this.packageTemplateId,
    required this.packageName,
    required this.pricePaid,
    required this.contractDate,
    this.expiryDate,
    required this.remaining,
    required this.total,
    this.isActive = true,
  });

  bool get isFinished => remaining.values.every((v) => v <= 0);
}

class PackageUsageRecord {
  final String id;
  final String petPackageId;
  final String appointmentId;
  final String serviceId;
  final String serviceName;
  final DateTime date;

  const PackageUsageRecord({
    required this.id,
    required this.petPackageId,
    required this.appointmentId,
    required this.serviceId,
    required this.serviceName,
    required this.date,
  });
}

class AppointmentModel {
  final String id;
  String petId;
  String tutorId;
  DateTime dateTime;
  String serviceId;
  String serviceName;
  double serviceValue;
  List<String> additionalServiceIds;
  List<String> additionalServiceNames;
  double additionalsValue;
  String? packageId;
  bool usesPackage;
  PaymentMethod paymentMethod;
  double cardFeePercent;
  double grossValue;
  double cardFeeValue;
  double netValue;
  String observations;
  AppointmentStatus status;

  AppointmentModel({
    required this.id,
    required this.petId,
    required this.tutorId,
    required this.dateTime,
    required this.serviceId,
    required this.serviceName,
    required this.serviceValue,
    this.additionalServiceIds = const [],
    this.additionalServiceNames = const [],
    this.additionalsValue = 0,
    this.packageId,
    this.usesPackage = false,
    this.paymentMethod = PaymentMethod.pix,
    this.cardFeePercent = 0,
    this.grossValue = 0,
    this.cardFeeValue = 0,
    this.netValue = 0,
    this.observations = '',
    this.status = AppointmentStatus.agendado,
  });

  AppointmentModel copyWith({
    AppointmentStatus? status,
    PaymentMethod? paymentMethod,
    double? cardFeePercent,
    double? grossValue,
    double? cardFeeValue,
    double? netValue,
    String? packageId,
    bool? usesPackage,
  }) => AppointmentModel(
    id: id,
    petId: petId,
    tutorId: tutorId,
    dateTime: dateTime,
    serviceId: serviceId,
    serviceName: serviceName,
    serviceValue: serviceValue,
    additionalServiceIds: additionalServiceIds,
    additionalServiceNames: additionalServiceNames,
    additionalsValue: additionalsValue,
    packageId: packageId ?? this.packageId,
    usesPackage: usesPackage ?? this.usesPackage,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    cardFeePercent: cardFeePercent ?? this.cardFeePercent,
    grossValue: grossValue ?? this.grossValue,
    cardFeeValue: cardFeeValue ?? this.cardFeeValue,
    netValue: netValue ?? this.netValue,
    observations: observations,
    status: status ?? this.status,
  );
}

class ExpenseModel {
  final String id;
  String category;
  String description;
  double amount;
  DateTime date;
  IconData icon;
  Color color;

  ExpenseModel({
    required this.id,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    required this.icon,
    required this.color,
  });
}

// ─── APP DATA STORE ───────────────────────────────────────────────────────────

class AppData extends ChangeNotifier {
  static final AppData _instance = AppData._internal();
  factory AppData() => _instance;
  AppData._internal() {
    _initMockData();
  }

  // ── Collections ────────────────────────────────────────────────────────────
  final List<TutorModel> tutors = [];
  final List<PetModel> pets = [];
  final List<ServiceModel> services = [];
  final List<PackageTemplate> packageTemplates = [];
  final List<PetPackage> petPackages = [];
  final List<PackageUsageRecord> packageUsageRecords = [];
  final List<AppointmentModel> appointments = [];
  final List<ExpenseModel> expenses = [];

  // Sorted getters
  List<TutorModel> get sortedTutors {
    final sorted = List<TutorModel>.from(tutors);
    sorted.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return sorted;
  }

  List<PetModel> get sortedPets {
    final sorted = List<PetModel>.from(pets);
    sorted.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return sorted;
  }

  // ── ID counters ────────────────────────────────────────────────────────────
  int _tutorCounter = 10;
  int _petCounter = 10;
  int _appointmentCounter = 20;
  int _packageCounter = 10;
  int _expenseCounter = 10;
  int _usageCounter = 10;

  String _nextTutorId() => 'T${++_tutorCounter}';
  String _nextPetId() => 'P${++_petCounter}';
  String _nextAppointmentId() => 'A${++_appointmentCounter}';
  String _nextPackageId() => 'PKG${++_packageCounter}';
  String _nextExpenseId() => 'EXP${++_expenseCounter}';
  String _nextUsageId() => 'USE${++_usageCounter}';

  // ── Init mock data ─────────────────────────────────────────────────────────
  void _initMockData() {
    // Services
    services.addAll([
      ServiceModel(id: 'svc1', name: 'Banho', price: 60.0),
      ServiceModel(id: 'svc2', name: 'Tosa Higiênica', price: 85.0),
      ServiceModel(id: 'svc3', name: 'Tosa Bebê', price: 120.0),
      ServiceModel(id: 'svc4', name: 'Corte de Unhas', price: 20.0),
      ServiceModel(
        id: 'svc5',
        name: 'Hidratação',
        price: 20.0,
        isAdditional: true,
      ),
      ServiceModel(id: 'svc6', name: 'Escovar os Dentes', price: 10.0),
      ServiceModel(
        id: 'svc7',
        name: 'Desembaraço',
        price: 20.0,
        isAdditional: true,
        isConfigurablePrice: true,
      ),
    ]);

    // Package templates
    packageTemplates.addAll([
      const PackageTemplate(
        id: 'pkg_premium',
        name: 'Pacote Premium',
        services: {'svc1': 3, 'svc5': 4, 'svc2': 1},
      ),
      const PackageTemplate(
        id: 'pkg_essencial',
        name: 'Pacote Essencial',
        services: {'svc1': 4},
      ),
      const PackageTemplate(
        id: 'pkg_transporte',
        name: 'Pacote Transporte (Leva e Traz)',
        services: {'transport': 4},
      ),
    ]);

    // Tutors
    final t1 = TutorModel(
      id: 'T1',
      name: 'Camila Ferreira',
      whatsapp: '11982345678',
      address: 'Rua das Flores, 123 - São Paulo',
      observations: 'Prefere horários matutinos',
    );
    final t2 = TutorModel(
      id: 'T2',
      name: 'Rafael Souza',
      whatsapp: '11974562341',
      address: 'Av. Paulista, 456 - São Paulo',
    );
    final t3 = TutorModel(
      id: 'T3',
      name: 'Beatriz Lima',
      whatsapp: '11991238765',
      address: 'Rua Augusta, 789 - São Paulo',
    );
    final t4 = TutorModel(
      id: 'T4',
      name: 'Marcos Oliveira',
      whatsapp: '11967893421',
      address: 'Rua Oscar Freire, 321 - São Paulo',
    );
    tutors.addAll([t1, t2, t3, t4]);

    // Pets
    final p1 = PetModel(
      id: 'P1',
      name: 'Thor',
      tutorId: 'T1',
      breed: 'Golden Retriever',
      size: PetSize.grande,
      sex: PetSex.macho,
      species: 'Cachorro',
      weight: 32.0,
      birthMonthYear: '03/2021',
      photoUrl:
          'https://img.rocket.new/generatedImages/rocket_gen_img_12d05ca5e-1767740929537.png',
      behavior: 'Dócil e brincalhão',
      allergies: 'Nenhuma conhecida',
    );
    final p2 = PetModel(
      id: 'P2',
      name: 'Luna',
      tutorId: 'T2',
      breed: 'Poodle Toy',
      size: PetSize.pequeno,
      sex: PetSex.femea,
      species: 'Cachorro',
      weight: 4.5,
      birthMonthYear: '07/2022',
      photoUrl: 'https://images.unsplash.com/photo-1618206069040-18d7539d4751',
      behavior: 'Ansiosa com estranhos',
      allergies: 'Shampoo com perfume forte',
    );
    final p3 = PetModel(
      id: 'P3',
      name: 'Mia',
      tutorId: 'T3',
      breed: 'Persa',
      size: PetSize.medio,
      sex: PetSex.femea,
      species: 'Gato',
      weight: 4.0,
      birthMonthYear: '11/2020',
      photoUrl:
          'https://img.rocket.new/generatedImages/rocket_gen_img_1db6177af-1772537268557.png',
      behavior: 'Calma mas não gosta de água',
      allergies: 'Nenhuma',
    );
    final p4 = PetModel(
      id: 'P4',
      name: 'Bob',
      tutorId: 'T4',
      breed: 'Shih Tzu',
      size: PetSize.pequeno,
      sex: PetSex.macho,
      species: 'Cachorro',
      weight: 6.0,
      birthMonthYear: '05/2019',
      photoUrl: 'https://images.unsplash.com/photo-1688028005019-78d66e7d0528',
      behavior: 'Agitado',
      allergies: 'Nenhuma',
    );
    pets.addAll([p1, p2, p3, p4]);

    // Pet packages
    final pp1 = PetPackage(
      id: 'PKG1',
      petId: 'P1',
      packageTemplateId: 'pkg_premium',
      packageName: 'Pacote Premium',
      pricePaid: 300.0,
      contractDate: DateTime(2026, 9, 1),
      remaining: {'svc1': 2, 'svc5': 3, 'svc2': 1},
      total: {'svc1': 3, 'svc5': 4, 'svc2': 1},
    );
    final pp2 = PetPackage(
      id: 'PKG2',
      petId: 'P2',
      packageTemplateId: 'pkg_essencial',
      packageName: 'Pacote Essencial',
      pricePaid: 200.0,
      contractDate: DateTime(2026, 8, 15),
      remaining: {'svc1': 3},
      total: {'svc1': 4},
    );
    petPackages.addAll([pp1, pp2]);

    // Appointments
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    appointments.addAll([
      AppointmentModel(
        id: 'A1',
        petId: 'P1',
        tutorId: 'T1',
        dateTime: today.add(const Duration(hours: 8)),
        serviceId: 'svc1',
        serviceName: 'Banho',
        serviceValue: 60.0,
        grossValue: 60.0,
        netValue: 60.0,
        paymentMethod: PaymentMethod.pix,
        status: AppointmentStatus.concluido,
      ),
      AppointmentModel(
        id: 'A2',
        petId: 'P2',
        tutorId: 'T2',
        dateTime: today.add(const Duration(hours: 9, minutes: 30)),
        serviceId: 'svc2',
        serviceName: 'Tosa Higiênica',
        serviceValue: 85.0,
        grossValue: 85.0,
        netValue: 82.45,
        cardFeePercent: 3.0,
        cardFeeValue: 2.55,
        paymentMethod: PaymentMethod.cartaoCredito,
        status: AppointmentStatus.concluido,
      ),
      AppointmentModel(
        id: 'A3',
        petId: 'P3',
        tutorId: 'T3',
        dateTime: today.add(const Duration(hours: 10, minutes: 30)),
        serviceId: 'svc3',
        serviceName: 'Tosa Bebê',
        serviceValue: 120.0,
        grossValue: 120.0,
        netValue: 120.0,
        paymentMethod: PaymentMethod.dinheiro,
        status: AppointmentStatus.emAtendimento,
      ),
      AppointmentModel(
        id: 'A4',
        petId: 'P4',
        tutorId: 'T4',
        dateTime: today.add(const Duration(hours: 14)),
        serviceId: 'svc1',
        serviceName: 'Banho',
        serviceValue: 60.0,
        grossValue: 60.0,
        netValue: 60.0,
        paymentMethod: PaymentMethod.pix,
        status: AppointmentStatus.agendado,
      ),
      AppointmentModel(
        id: 'A5',
        petId: 'P1',
        tutorId: 'T1',
        dateTime: today
            .subtract(const Duration(days: 7))
            .add(const Duration(hours: 9)),
        serviceId: 'svc1',
        serviceName: 'Banho',
        serviceValue: 60.0,
        grossValue: 60.0,
        netValue: 60.0,
        paymentMethod: PaymentMethod.pix,
        status: AppointmentStatus.concluido,
      ),
      AppointmentModel(
        id: 'A6',
        petId: 'P2',
        tutorId: 'T2',
        dateTime: today
            .subtract(const Duration(days: 14))
            .add(const Duration(hours: 10)),
        serviceId: 'svc3',
        serviceName: 'Tosa Bebê',
        serviceValue: 120.0,
        grossValue: 120.0,
        netValue: 116.40,
        cardFeePercent: 3.0,
        cardFeeValue: 3.60,
        paymentMethod: PaymentMethod.cartaoCredito,
        status: AppointmentStatus.concluido,
      ),
    ]);

    // Expenses
    expenses.addAll([
      ExpenseModel(
        id: 'EXP1',
        category: 'Shampoos e Condicionadores',
        description: 'Shampoo neutro 5L + condicionador',
        amount: 87.50,
        date: today,
        icon: Icons.soap,
        color: const Color(0xFF0891B2),
      ),
      ExpenseModel(
        id: 'EXP2',
        category: 'Embalagens',
        description: 'Sacos plásticos e toalhas descartáveis',
        amount: 34.00,
        date: today,
        icon: Icons.shopping_bag_outlined,
        color: const Color(0xFF7C3AED),
      ),
      ExpenseModel(
        id: 'EXP3',
        category: 'Produtos de Limpeza',
        description: 'Desinfetante e detergente profissional',
        amount: 52.00,
        date: today.subtract(const Duration(days: 1)),
        icon: Icons.cleaning_services,
        color: const Color(0xFF059669),
      ),
      ExpenseModel(
        id: 'EXP4',
        category: 'Medicamentos',
        description: 'Repelente e antipulgas',
        amount: 120.00,
        date: today.subtract(const Duration(days: 2)),
        icon: Icons.medical_services_outlined,
        color: const Color(0xFFDC2626),
      ),
      ExpenseModel(
        id: 'EXP5',
        category: 'Acessórios de Tosa',
        description: 'Lâminas de tosa (pacote 5 unid.)',
        amount: 65.00,
        date: today.subtract(const Duration(days: 3)),
        icon: Icons.content_cut,
        color: const Color(0xFFF59E0B),
      ),
    ]);
  }

  // ── Tutor CRUD ─────────────────────────────────────────────────────────────
  void addTutor(TutorModel t) {
    tutors.add(t);
    notifyListeners();
  }

  TutorModel createTutor({
    required String name,
    required String whatsapp,
    String address = '',
    String observations = '',
  }) {
    final t = TutorModel(
      id: _nextTutorId(),
      name: name,
      whatsapp: whatsapp,
      address: address,
      observations: observations,
    );
    tutors.add(t);
    notifyListeners();
    return t;
  }

  void updateTutor(TutorModel updated) {
    final idx = tutors.indexWhere((t) => t.id == updated.id);
    if (idx >= 0) {
      tutors[idx] = updated;
      notifyListeners();
    }
  }

  void deleteTutor(String id) {
    tutors.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  TutorModel? getTutor(String id) => tutors.cast<TutorModel?>().firstWhere(
    (t) => t?.id == id,
    orElse: () => null,
  );

  List<PetModel> getPetsForTutor(String tutorId) =>
      pets.where((p) => p.tutorId == tutorId).toList();

  // ── Pet CRUD ───────────────────────────────────────────────────────────────
  PetModel createPet({
    required String name,
    required String tutorId,
    String breed = '',
    PetSize size = PetSize.medio,
    PetSex sex = PetSex.macho,
    String species = 'Cachorro',
    String? birthMonthYear,
    double? weight,
    String observations = '',
    String behavior = '',
    String allergies = '',
    String? photoUrl,
  }) {
    final p = PetModel(
      id: _nextPetId(),
      name: name,
      tutorId: tutorId,
      breed: breed,
      size: size,
      sex: sex,
      species: species,
      birthMonthYear: birthMonthYear,
      weight: weight,
      observations: observations,
      behavior: behavior,
      allergies: allergies,
      photoUrl: photoUrl,
    );
    pets.add(p);
    notifyListeners();
    return p;
  }

  void updatePet(PetModel updated) {
    final idx = pets.indexWhere((p) => p.id == updated.id);
    if (idx >= 0) {
      pets[idx] = updated;
      notifyListeners();
    }
  }

  void deletePet(String id) {
    pets.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  PetModel? getPet(String id) =>
      pets.cast<PetModel?>().firstWhere((p) => p?.id == id, orElse: () => null);

  // ── Service CRUD ───────────────────────────────────────────────────────────
  void updateServicePrice(String id, double price) {
    final idx = services.indexWhere((s) => s.id == id);
    if (idx >= 0) {
      services[idx].price = price;
      notifyListeners();
    }
  }

  ServiceModel? getService(String id) => services
      .cast<ServiceModel?>()
      .firstWhere((s) => s?.id == id, orElse: () => null);

  List<ServiceModel> get mainServices =>
      services.where((s) => !s.isAdditional).toList();
  List<ServiceModel> get additionalServices =>
      services.where((s) => s.isAdditional).toList();

  // ── Appointment CRUD ───────────────────────────────────────────────────────
  AppointmentModel createAppointment({
    required String petId,
    required String tutorId,
    required DateTime dateTime,
    required String serviceId,
    required String serviceName,
    required double serviceValue,
    List<String> additionalServiceIds = const [],
    List<String> additionalServiceNames = const [],
    double additionalsValue = 0,
    String? packageId,
    bool usesPackage = false,
    PaymentMethod paymentMethod = PaymentMethod.pix,
    double cardFeePercent = 0,
    double grossValue = 0,
    double cardFeeValue = 0,
    double netValue = 0,
    String observations = '',
    AppointmentStatus status = AppointmentStatus.agendado,
  }) {
    final a = AppointmentModel(
      id: _nextAppointmentId(),
      petId: petId,
      tutorId: tutorId,
      dateTime: dateTime,
      serviceId: serviceId,
      serviceName: serviceName,
      serviceValue: serviceValue,
      additionalServiceIds: additionalServiceIds,
      additionalServiceNames: additionalServiceNames,
      additionalsValue: additionalsValue,
      packageId: packageId,
      usesPackage: usesPackage,
      paymentMethod: paymentMethod,
      cardFeePercent: cardFeePercent,
      grossValue: grossValue,
      cardFeeValue: cardFeeValue,
      netValue: netValue,
      observations: observations,
      status: status,
    );
    appointments.add(a);
    notifyListeners();
    return a;
  }

  void updateAppointmentStatus(String id, AppointmentStatus status) {
    final idx = appointments.indexWhere((a) => a.id == id);
    if (idx >= 0) {
      appointments[idx] = appointments[idx].copyWith(status: status);
      if (status == AppointmentStatus.concluido) {
        if (appointments[idx].usesPackage) {
          _deductFromPackage(appointments[idx]);
        }
        // Auto-deduct transport package if pet has one active
        _autoDeductTransportPackage(appointments[idx]);
      }
      notifyListeners();
    }
  }

  void deleteAppointment(String id) {
    appointments.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  List<AppointmentModel> getAppointmentsForDay(DateTime day) {
    return appointments
        .where(
          (a) =>
              a.dateTime.year == day.year &&
              a.dateTime.month == day.month &&
              a.dateTime.day == day.day,
        )
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  List<AppointmentModel> getAppointmentsForPet(String petId) {
    return appointments.where((a) => a.petId == petId).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  // ── Package management ─────────────────────────────────────────────────────
  PetPackage createPetPackage({
    required String petId,
    required String templateId,
    required double pricePaid,
    required DateTime contractDate,
    DateTime? expiryDate,
  }) {
    final template = packageTemplates.firstWhere((t) => t.id == templateId);
    final pkg = PetPackage(
      id: _nextPackageId(),
      petId: petId,
      packageTemplateId: templateId,
      packageName: template.name,
      pricePaid: pricePaid,
      contractDate: contractDate,
      expiryDate: expiryDate,
      remaining: Map.from(template.services),
      total: Map.from(template.services),
    );
    petPackages.add(pkg);
    notifyListeners();
    return pkg;
  }

  List<PetPackage> getActivePackagesForPet(String petId) =>
      petPackages.where((p) => p.petId == petId && p.isActive).toList();

  void _deductFromPackage(AppointmentModel appt) {
    if (appt.packageId == null) return;
    final idx = petPackages.indexWhere((p) => p.id == appt.packageId);
    if (idx < 0) return;
    final pkg = petPackages[idx];
    final svcId = appt.serviceId;
    if (pkg.remaining.containsKey(svcId) && pkg.remaining[svcId]! > 0) {
      pkg.remaining[svcId] = pkg.remaining[svcId]! - 1;
      packageUsageRecords.add(
        PackageUsageRecord(
          id: _nextUsageId(),
          petPackageId: pkg.id,
          appointmentId: appt.id,
          serviceId: svcId,
          serviceName: appt.serviceName,
          date: appt.dateTime,
        ),
      );
      if (pkg.isFinished) pkg.isActive = false;
    }
  }

  void _autoDeductTransportPackage(AppointmentModel appt) {
    // Find active transport package for this pet (not already used via explicit package)
    final transportPkgs = petPackages
        .where(
          (p) =>
              p.petId == appt.petId &&
              p.isActive &&
              p.packageTemplateId == 'pkg_transporte' &&
              p.remaining.containsKey('transport') &&
              p.remaining['transport']! > 0 &&
              p.id !=
                  appt.packageId, // avoid double-deduct if explicitly selected
        )
        .toList();
    if (transportPkgs.isEmpty) return;
    final pkg = transportPkgs.first;
    pkg.remaining['transport'] = pkg.remaining['transport']! - 1;
    packageUsageRecords.add(
      PackageUsageRecord(
        id: _nextUsageId(),
        petPackageId: pkg.id,
        appointmentId: appt.id,
        serviceId: 'transport',
        serviceName: 'Transporte (Leva e Traz)',
        date: appt.dateTime,
      ),
    );
    if (pkg.isFinished) pkg.isActive = false;
  }

  List<PackageUsageRecord> getUsageForPackage(String packageId) =>
      packageUsageRecords.where((r) => r.petPackageId == packageId).toList();

  // ── Expense CRUD ───────────────────────────────────────────────────────────
  ExpenseModel createExpense({
    required String category,
    required String description,
    required double amount,
    required DateTime date,
    required IconData icon,
    required Color color,
  }) {
    final e = ExpenseModel(
      id: _nextExpenseId(),
      category: category,
      description: description,
      amount: amount,
      date: date,
      icon: icon,
      color: color,
    );
    expenses.add(e);
    notifyListeners();
    return e;
  }

  void deleteExpense(String id) {
    expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ── Financial calculations ─────────────────────────────────────────────────
  List<AppointmentModel> get completedAppointments => appointments
      .where((a) => a.status == AppointmentStatus.concluido)
      .toList();

  double revenueForPeriod(DateTime start, DateTime end) {
    return completedAppointments
        .where(
          (a) =>
              a.dateTime.isAfter(start.subtract(const Duration(seconds: 1))) &&
              a.dateTime.isBefore(end.add(const Duration(days: 1))),
        )
        .fold(0.0, (s, a) => s + a.grossValue);
  }

  double netRevenueForPeriod(DateTime start, DateTime end) {
    return completedAppointments
        .where(
          (a) =>
              a.dateTime.isAfter(start.subtract(const Duration(seconds: 1))) &&
              a.dateTime.isBefore(end.add(const Duration(days: 1))),
        )
        .fold(0.0, (s, a) => s + a.netValue);
  }

  double cardFeesForPeriod(DateTime start, DateTime end) {
    return completedAppointments
        .where(
          (a) =>
              a.dateTime.isAfter(start.subtract(const Duration(seconds: 1))) &&
              a.dateTime.isBefore(end.add(const Duration(days: 1))),
        )
        .fold(0.0, (s, a) => s + a.cardFeeValue);
  }

  double expensesForPeriod(DateTime start, DateTime end) {
    return expenses
        .where(
          (e) =>
              e.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
              e.date.isBefore(end.add(const Duration(days: 1))),
        )
        .fold(0.0, (s, e) => s + e.amount);
  }

  int petsServedForPeriod(DateTime start, DateTime end) {
    return completedAppointments
        .where(
          (a) =>
              a.dateTime.isAfter(start.subtract(const Duration(seconds: 1))) &&
              a.dateTime.isBefore(end.add(const Duration(days: 1))),
        )
        .length;
  }

  Map<String, int> serviceCountForPeriod(DateTime start, DateTime end) {
    final map = <String, int>{};
    for (final a in completedAppointments.where(
      (a) =>
          a.dateTime.isAfter(start.subtract(const Duration(seconds: 1))) &&
          a.dateTime.isBefore(end.add(const Duration(days: 1))),
    )) {
      map[a.serviceName] = (map[a.serviceName] ?? 0) + 1;
    }
    return map;
  }

  Map<String, double> paymentMethodBreakdown(DateTime start, DateTime end) {
    final map = <String, double>{};
    for (final a in completedAppointments.where(
      (a) =>
          a.dateTime.isAfter(start.subtract(const Duration(seconds: 1))) &&
          a.dateTime.isBefore(end.add(const Duration(days: 1))),
    )) {
      final label = _paymentLabel(a.paymentMethod);
      map[label] = (map[label] ?? 0) + a.grossValue;
    }
    return map;
  }

  String _paymentLabel(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.pix:
        return 'Pix';
      case PaymentMethod.cartaoCredito:
        return 'Cartão Crédito';
      case PaymentMethod.cartaoDebito:
        return 'Cartão Débito';
      case PaymentMethod.dinheiro:
        return 'Dinheiro';
    }
  }
}

// ─── HELPERS ──────────────────────────────────────────────────────────────────

String appointmentStatusLabel(AppointmentStatus s) {
  switch (s) {
    case AppointmentStatus.agendado:
      return 'Agendado';
    case AppointmentStatus.confirmado:
      return 'Confirmado';
    case AppointmentStatus.emAtendimento:
      return 'Em Atendimento';
    case AppointmentStatus.concluido:
      return 'Concluído';
    case AppointmentStatus.cancelado:
      return 'Cancelado';
    case AppointmentStatus.naoCompareceu:
      return 'Não Compareceu';
  }
}

Color appointmentStatusColor(AppointmentStatus s) {
  switch (s) {
    case AppointmentStatus.agendado:
      return const Color(0xFF6366F1);
    case AppointmentStatus.confirmado:
      return const Color(0xFF0891B2);
    case AppointmentStatus.emAtendimento:
      return const Color(0xFFF59E0B);
    case AppointmentStatus.concluido:
      return const Color(0xFF2E7D32);
    case AppointmentStatus.cancelado:
      return const Color(0xFFB91C1C);
    case AppointmentStatus.naoCompareceu:
      return const Color(0xFF6B7280);
  }
}

Color appointmentStatusBg(AppointmentStatus s) {
  switch (s) {
    case AppointmentStatus.agendado:
      return const Color(0xFFEEF2FF);
    case AppointmentStatus.confirmado:
      return const Color(0xFFE0F2FE);
    case AppointmentStatus.emAtendimento:
      return const Color(0xFFFEF3C7);
    case AppointmentStatus.concluido:
      return const Color(0xFFE8F5E9);
    case AppointmentStatus.cancelado:
      return const Color(0xFFFEE2E2);
    case AppointmentStatus.naoCompareceu:
      return const Color(0xFFF3F4F6);
  }
}

String petSizeLabel(PetSize s) {
  switch (s) {
    case PetSize.pequeno:
      return 'Pequeno';
    case PetSize.medio:
      return 'Médio';
    case PetSize.grande:
      return 'Grande';
    case PetSize.gigante:
      return 'Gigante';
  }
}

String petSexLabel(PetSex s) => s == PetSex.macho ? 'Macho' : 'Fêmea';

String paymentMethodLabel(PaymentMethod m) {
  switch (m) {
    case PaymentMethod.pix:
      return 'Pix';
    case PaymentMethod.cartaoCredito:
      return 'Cartão de Crédito';
    case PaymentMethod.cartaoDebito:
      return 'Cartão de Débito';
    case PaymentMethod.dinheiro:
      return 'Dinheiro';
  }
}
