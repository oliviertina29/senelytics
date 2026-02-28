import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:senelytics/simulation_models.dart';
import 'package:senelytics/providers.dart';
import 'package:senelytics/apsim_models.dart';
import 'package:senelytics/apsim_engine.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedSims = ref.watch(savedSimulationsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Senelytics',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.primary.withValues(alpha: 0.7),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30,
                      top: 20,
                      child: Icon(
                        Icons.grass,
                        size: 150,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 60,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Simulation Agricole APSIM',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildMenuCard(
                  context,
                  icon: Icons.add_circle_outline,
                  label: 'Nouvelle Simulation',
                  subtitle: 'Créer une nouvelle simulation de culture',
                  onTap: () => context.push('/config'),
                  color: theme.colorScheme.primary,
                  iconBgColor: const Color(0xFFE8F5E9),
                ),
                const SizedBox(height: 12),
                _buildMenuCard(
                  context,
                  icon: Icons.compare_arrows,
                  label: 'Comparer Scénarios',
                  subtitle: 'Comparer plusieurs simulations ensemble',
                  onTap: () => context.push('/compare'),
                  color: theme.colorScheme.tertiary,
                  iconBgColor: const Color(0xFFFFF3E0),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Simulations Sauvegardées",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${savedSims.length}',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ]),
            ),
          ),
          savedSims.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.eco_outlined,
                          size: 80,
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Aucune simulation enregistrée",
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Créez votre première simulation!",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final sim = savedSims[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildSimulationCard(context, sim),
                        );
                      },
                      childCount: savedSims.length,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
    required Color iconBgColor,
  }) {
    return Card(
      elevation: 2,
      shadowColor: color.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSimulationCard(BuildContext context, SimulationSession sim) {
    final theme = Theme.of(context);
    final yieldValue = sim.finalYield;
    final yieldColor = yieldValue > 3000
        ? Colors.green
        : yieldValue > 1500
            ? Colors.orange
            : Colors.red;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => context.push('/visualize', extra: sim),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.grass,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sim.params.crop,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            sim.params.location,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 2),
                        Text(
                          _formatDate(sim.createdAt),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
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
                    yieldValue.toStringAsFixed(0),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: yieldColor,
                    ),
                  ),
                  Text(
                    'kg/ha',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

// ============================================================
// ÉCRAN DE CONFIGURATION APSIM COMPLET
// ============================================================

class ConfigScreen extends ConsumerStatefulWidget {
  const ConfigScreen({super.key});

  @override
  ConsumerState<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends ConsumerState<ConfigScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  // Localisation
  String _location = 'Bamako';
  double _latitude = 12.65;
  double _longitude = -8.0;

  // Sol
  String _soilType = 'Sandy loam';
  double _clayContent = 15;
  double _siltContent = 25;
  double _sandContent = 60;
  double _organicCarbon = 0.8;
  double _totalNitrogen = 0.08;
  double _fieldCapacity = 25;
  double _wiltingPoint = 10;
  double _bulkDensity = 1.5;
  double _soilDepth = 1200;

  // Culture
  String _crop = 'Mil';
  double _thermalTimeEmergence = 100;
  double _thermalTimeFlowering = 900;
  double _thermalTimeMaturity = 1600;
  double _radiationUseEfficiency = 1.5;
  double _harvestIndex = 0.35;
  double _kcMid = 1.0;
  double _rootDepthMax = 1500;

  // Pratiques
  DateTime _sowingDate = DateTime.now();
  double _sowingDepth = 30;
  double _plantDensity = 25;
  double _fertilizerAmount = 50;
  String _fertilizerType = 'Urée (46-0-0)';
  DateTime _fertilizerDate = DateTime.now().add(const Duration(days: 30));
  double _irrigationAmount = 0;
  String _residueManagement = 'Export';
  String _previousCrop = 'Aucune';

  // Durée
  int _simulationDuration = 120;

  final List<Map<String, dynamic>> _locations = [
    {'name': 'Bamako', 'lat': 12.65, 'lon': -8.0, 'alt': 350},
    {'name': 'Sikasso', 'lat': 11.42, 'lon': -5.7, 'alt': 410},
    {'name': 'Ségou', 'lat': 13.43, 'lon': -4.2, 'alt': 290},
    {'name': 'Mopti', 'lat': 14.50, 'lon': -4.2, 'alt': 270},
    {'name': 'Kayes', 'lat': 14.44, 'lon': -11.44, 'alt': 230},
    {'name': 'Koulikoro', 'lat': 12.86, 'lon': -7.56, 'alt': 340},
    {'name': 'Gao', 'lat': 16.27, 'lon': -0.05, 'alt': 260},
    {'name': 'Kidal', 'lat': 18.44, 'lon': 1.41, 'alt': 510},
  ];

  final List<Map<String, dynamic>> _soilTypes = [
    {
      'name': 'Sandy loam',
      'clay': 15,
      'silt': 25,
      'sand': 60,
      'oc': 0.8,
      'fc': 25,
      'wp': 10,
      'bd': 1.5
    },
    {
      'name': 'Loam',
      'clay': 20,
      'silt': 35,
      'sand': 45,
      'oc': 1.2,
      'fc': 30,
      'wp': 15,
      'bd': 1.4
    },
    {
      'name': 'Sandy clay loam',
      'clay': 25,
      'silt': 15,
      'sand': 60,
      'oc': 0.7,
      'fc': 28,
      'wp': 14,
      'bd': 1.55
    },
    {
      'name': 'Clay loam',
      'clay': 35,
      'silt': 30,
      'sand': 35,
      'oc': 1.5,
      'fc': 35,
      'wp': 18,
      'bd': 1.3
    },
    {
      'name': 'Silt loam',
      'clay': 10,
      'silt': 55,
      'sand': 35,
      'oc': 1.8,
      'fc': 32,
      'wp': 16,
      'bd': 1.35
    },
  ];

  final List<String> _crops = [
    'Mil',
    'Sorgho',
    'Maïs',
    'Arachide',
    'Riz',
    'Cotonnier'
  ];
  final List<String> _fertilizerTypes = [
    'Urée (46-0-0)',
    'DAP (18-46-0)',
    'NPK (10-20-10)',
    'NPK (15-15-15)',
    "Nitrate d'ammonium (33-0-0)",
    'Fumier'
  ];
  final List<String> _residueOptions = [
    'Export',
    'Incorporation',
    'Brulis',
    'Broyage'
  ];
  final List<String> _previousCropOptions = [
    'Aucune',
    'Mil',
    'Sorgho',
    'Maïs',
    'Arachide',
    'Niébé',
    'Cotonnier',
    'Jachère'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _updateSoilFromType(String type) {
    final soil = _soilTypes.firstWhere((s) => s['name'] == type);
    setState(() {
      _clayContent = soil['clay'];
      _siltContent = soil['silt'];
      _sandContent = soil['sand'];
      _organicCarbon = soil['oc'];
      _fieldCapacity = soil['fc'];
      _wiltingPoint = soil['wp'];
      _bulkDensity = soil['bd'];
    });
  }

  void _updateCropFromType(String crop) {
    setState(() {
      switch (crop) {
        case 'Mil':
          _thermalTimeEmergence = 100;
          _thermalTimeFlowering = 900;
          _thermalTimeMaturity = 1600;
          _radiationUseEfficiency = 1.5;
          _harvestIndex = 0.35;
          _kcMid = 1.0;
          _rootDepthMax = 1500;
          break;
        case 'Sorgho':
          _thermalTimeEmergence = 120;
          _thermalTimeFlowering = 950;
          _thermalTimeMaturity = 1700;
          _radiationUseEfficiency = 1.6;
          _harvestIndex = 0.40;
          _kcMid = 1.1;
          _rootDepthMax = 1800;
          break;
        case 'Maïs':
          _thermalTimeEmergence = 120;
          _thermalTimeFlowering = 1000;
          _thermalTimeMaturity = 1800;
          _radiationUseEfficiency = 1.8;
          _harvestIndex = 0.50;
          _kcMid = 1.2;
          _rootDepthMax = 2000;
          break;
        case 'Arachide':
          _thermalTimeEmergence = 100;
          _thermalTimeFlowering = 700;
          _thermalTimeMaturity = 1400;
          _radiationUseEfficiency = 1.4;
          _harvestIndex = 0.45;
          _kcMid = 1.0;
          _rootDepthMax = 1200;
          break;
        case 'Riz':
          _thermalTimeEmergence = 80;
          _thermalTimeFlowering = 850;
          _thermalTimeMaturity = 1500;
          _radiationUseEfficiency = 1.6;
          _harvestIndex = 0.45;
          _kcMid = 1.2;
          _rootDepthMax = 1000;
          break;
        case 'Cotonnier':
          _thermalTimeEmergence = 100;
          _thermalTimeFlowering = 800;
          _thermalTimeMaturity = 1500;
          _radiationUseEfficiency = 1.2;
          _harvestIndex = 0.35;
          _kcMid = 1.1;
          _rootDepthMax = 1600;
          break;
      }
    });
  }

  Future<void> _startSimulation() async {
    setState(() => _isLoading = true);
    try {
      final locationData = _locations.firstWhere((l) => l['name'] == _location);
      final soil = SoilParameters(
        soilType: _soilType,
        organicCarbon: _organicCarbon,
        totalNitrogen: _totalNitrogen,
        clayContent: _clayContent,
        siltContent: _siltContent,
        sandContent: _sandContent,
        saturation: _fieldCapacity + 10,
        fieldCapacity: _fieldCapacity,
        wiltingPoint: _wiltingPoint,
        bulkDensity: _bulkDensity,
        nitrateN: 30,
        ammoniumN: 10,
        soilDepth: _soilDepth,
      );
      final crop = CropParameters(
        cropType: _crop,
        thermalTimeToEmergence: _thermalTimeEmergence,
        thermalTimeToFlowering: _thermalTimeFlowering,
        thermalTimeToMaturity: _thermalTimeMaturity,
        radiationUseEfficiency: _radiationUseEfficiency,
        conversionEfficiency: 0.72,
        harvestIndex: _harvestIndex,
        kcMid: _kcMid,
        kcEnd: 0.4,
        rootDepthMax: _rootDepthMax,
        nitrogenUptakeMax: 3.0,
        criticalNConcentration: 0.02,
        baseTemp: 10,
        optTemp: 30,
        maxTemp: 45,
      );
      final fertilizerApp = FertilizerApplication(
        date: _fertilizerDate,
        amount: _fertilizerAmount,
        type: _fertilizerType.contains('Urée')
            ? FertilizerType.urea
            : _fertilizerType.contains('DAP')
                ? FertilizerType.dap
                : _fertilizerType.contains('NPK')
                    ? FertilizerType.npk
                    : _fertilizerType.contains('Fumier')
                        ? FertilizerType.manure
                        : FertilizerType.urea,
        method: ApplicationMethod.broadcast,
      );
      final management = ManagementPractices(
        sowingDate: _sowingDate,
        sowingDepth: _sowingDepth,
        plantDensity: _plantDensity,
        fertilizerApplications: [fertilizerApp],
        irrigationApplications: _irrigationAmount > 0
            ? [
                IrrigationApplication(
                    date: _sowingDate.add(const Duration(days: 45)),
                    amount: _irrigationAmount,
                    method: 'aspersion')
              ]
            : [],
        tillageOperations: [],
        residueManagement: _residueOptions.indexOf(_residueManagement) / 3,
        previousCrop: _previousCrop,
      );
      final apsimParams = ApsimSimulationParams(
        id: 'sim_${DateTime.now().millisecondsSinceEpoch}',
        location: _location,
        latitude: locationData['lat'],
        longitude: locationData['lon'],
        altitude: locationData['alt'],
        soil: soil,
        weather: [],
        crop: crop,
        management: management,
        startDate: _sowingDate,
        duration: _simulationDuration,
      );
      final result = runApsimSimulation(apsimParams);
      final session = SimulationSession(
        id: apsimParams.id,
        params: SimulationParams(
            id: apsimParams.id,
            location: _location,
            crop: _crop,
            sowingDate: _sowingDate,
            fertilizerDose: _fertilizerAmount,
            plantDensity: _plantDensity),
        results: result.dailyResults
            .map((r) => SimulationDayResult(
                day: r.day,
                height: r.plantHeight,
                biomass: r.totalBiomass,
                lai: r.leafAreaIndex,
                waterStress: r.waterStress,
                nitrogenStress: r.nitrogenStress))
            .toList(),
        createdAt: DateTime.now(),
      );
      await ref.read(savedSimulationsProvider.notifier).save(session);
      if (mounted) context.pushReplacement('/visualize', extra: session);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Erreur: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle Simulation APSIM')),
      body: _isLoading
          ? const Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Simulation en cours...'),
                  Text('Calcul des processus biophysiques')
                ]))
          : TabBarView(controller: _tabController, children: [
              _buildLocationTab(),
              _buildSoilTab(),
              _buildCropTab(),
              _buildPracticesTab()
            ]),
      bottomNavigationBar: _isLoading
          ? null
          : SafeArea(
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                      onPressed: _startSimulation,
                      style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          backgroundColor:
                              Theme.of(context).colorScheme.primary),
                      child: const Text('LANCER SIMULATION APSIM',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold))))),
    );
  }

  Widget _buildLocationTab() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _buildSectionTitle('Sélection de la localité'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                        value: _location,
                        decoration: const InputDecoration(
                            labelText: 'Station météo',
                            prefixIcon: Icon(Icons.location_city)),
                        items: _locations
                            .map((l) => DropdownMenuItem(
                                value: l['name'] as String,
                                child: Text('${l['name']} (${l['alt']}m)')))
                            .toList(),
                        onChanged: (v) {
                          final loc =
                              _locations.firstWhere((l) => l['name'] == v);
                          setState(() {
                            _location = v!;
                            _latitude = loc['lat'];
                            _longitude = loc['lon'];
                          });
                        }),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(
                          child: _buildInfoChip(
                              'Latitude', '${_latitude.toStringAsFixed(2)}°')),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _buildInfoChip(
                              'Longitude', '${_longitude.toStringAsFixed(2)}°'))
                    ]),
                  ]))),
      const SizedBox(height: 24),
      _buildSectionTitle('Paramètres de simulation'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Date de semis'),
                    subtitle: Text(_sowingDate.toString().split(' ')[0]),
                    onTap: () async {
                      final date = await showDatePicker(
                          context: context,
                          initialDate: _sowingDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030));
                      if (date != null) setState(() => _sowingDate = date);
                    }),
                const Divider(),
                _slider('Durée', _simulationDuration.toDouble(), 60, 180,
                    (v) => setState(() => _simulationDuration = v.toInt())),
              ]))),
    ]);
  }

  Widget _buildSoilTab() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _buildSectionTitle('Type de sol'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<String>(
                  value: _soilType,
                  decoration: const InputDecoration(
                      labelText: 'Texture du sol',
                      prefixIcon: Icon(Icons.landscape)),
                  items: _soilTypes
                      .map((s) => DropdownMenuItem(
                          value: s['name'] as String,
                          child: Text(s['name'] as String)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      // Vérification de sécurité
                      setState(() => _soilType = v);
                      _updateSoilFromType(
                          v); // Maintenant 'v' est garanti non-nul
                    }
                  }))),
      const SizedBox(height: 24),
      _buildSectionTitle('Composition du sol'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _slider('Argile', _clayContent, 0, 60,
                    (v) => setState(() => _clayContent = v)),
                _slider('Limon', _siltContent, 0, 60,
                    (v) => setState(() => _siltContent = v)),
                _slider('Sable', _sandContent, 0, 90,
                    (v) => setState(() => _sandContent = v)),
              ]))),
      const SizedBox(height: 24),
      _buildSectionTitle('Propriétés hydriques'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _slider('Capacité au champ', _fieldCapacity, 15, 45,
                    (v) => setState(() => _fieldCapacity = v)),
                _slider('Point de flétrissement', _wiltingPoint, 5, 25,
                    (v) => setState(() => _wiltingPoint = v)),
                _slider('Densité apparente', _bulkDensity, 1.0, 2.0,
                    (v) => setState(() => _bulkDensity = v)),
                _slider('Profondeur du sol', _soilDepth, 500, 2000,
                    (v) => setState(() => _soilDepth = v)),
              ]))),
      const SizedBox(height: 24),
      _buildSectionTitle('Matière organique'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _slider('Carbone organique', _organicCarbon, 0.2, 3.0,
                    (v) => setState(() => _organicCarbon = v)),
                _slider('Azote total', _totalNitrogen, 0.02, 0.3,
                    (v) => setState(() => _totalNitrogen = v)),
              ]))),
    ]);
  }

  Widget _buildCropTab() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _buildSectionTitle('Sélection de la culture'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<String>(
                  value: _crop,
                  decoration: const InputDecoration(
                      labelText: 'Espèce cultivée',
                      prefixIcon: Icon(Icons.grass)),
                  items: _crops
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _crop = v);
                      _updateCropFromType(v); // Correction ici aussi
                    }
                  }))),
      const SizedBox(height: 24),
      _buildSectionTitle('Paramètres phénologiques'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _slider('Tmp-Tps semis-levée', _thermalTimeEmergence, 50, 200,
                    (v) => setState(() => _thermalTimeEmergence = v)),
                _slider('Tmp-Tps semis-floraison', _thermalTimeFlowering, 600,
                    1200, (v) => setState(() => _thermalTimeFlowering = v)),
                _slider('Tmp-Tps semis-maturité', _thermalTimeMaturity, 1200,
                    2200, (v) => setState(() => _thermalTimeMaturity = v)),
              ]))),
      const SizedBox(height: 24),
      _buildSectionTitle('Paramètres de croissance'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _slider('Efficacité radiative', _radiationUseEfficiency, 1.0,
                    2.5, (v) => setState(() => _radiationUseEfficiency = v)),
                _slider('Indice de récolte', _harvestIndex, 0.25, 0.6,
                    (v) => setState(() => _harvestIndex = v)),
                _slider('Kc mi-saison', _kcMid, 0.8, 1.5,
                    (v) => setState(() => _kcMid = v)),
                _slider('Profondeur racinaire', _rootDepthMax, 800, 2500,
                    (v) => setState(() => _rootDepthMax = v)),
              ]))),
    ]);
  }

  Widget _buildPracticesTab() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _buildSectionTitle('Opérations de semis'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _slider('Profondeur de semis', _sowingDepth, 10, 80,
                    (v) => setState(() => _sowingDepth = v)),
                _slider('Densité de semis', _plantDensity, 10, 50,
                    (v) => setState(() => _plantDensity = v)),
              ]))),
      const SizedBox(height: 24),
      _buildSectionTitle('Fertilisation'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                DropdownButtonFormField<String>(
                    value: _fertilizerType,
                    decoration: const InputDecoration(
                        labelText: "Type d'engrais",
                        prefixIcon: Icon(Icons.science)),
                    items: _fertilizerTypes
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (v) => setState(() => _fertilizerType = v!)),
                const SizedBox(height: 16),
                _slider("Dose d'engrais", _fertilizerAmount, 0, 200,
                    (v) => setState(() => _fertilizerAmount = v)),
                ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text("Date d'application"),
                    subtitle: Text(_fertilizerDate.toString().split(' ')[0]),
                    onTap: () async {
                      final date = await showDatePicker(
                          context: context,
                          initialDate: _fertilizerDate,
                          firstDate: _sowingDate,
                          lastDate: _sowingDate.add(const Duration(days: 90)));
                      if (date != null) setState(() => _fertilizerDate = date);
                    }),
              ]))),
      const SizedBox(height: 24),
      _buildSectionTitle('Irrigation'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _slider('Apport irrigation', _irrigationAmount, 0, 200,
                    (v) => setState(() => _irrigationAmount = v)),
                if (_irrigationAmount > 0)
                  const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text("Application estimée à 45 jours après semis",
                          style: TextStyle(fontSize: 12, color: Colors.grey))),
              ]))),
      const SizedBox(height: 24),
      _buildSectionTitle('Gestion des résidus'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                DropdownButtonFormField<String>(
                    value: _residueManagement,
                    decoration: const InputDecoration(
                        labelText: 'Gestion des résidus',
                        prefixIcon: Icon(Icons.recycling)),
                    items: _residueOptions
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (v) => setState(() => _residueManagement = v!)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                    value: _previousCrop,
                    decoration: const InputDecoration(
                        labelText: 'Culture précédente',
                        prefixIcon: Icon(Icons.history)),
                    items: _previousCropOptions
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) => setState(() => _previousCrop = v!)),
              ]))),
      const SizedBox(height: 40),
    ]);
  }

  Widget _buildSectionTitle(String title) => Text(title,
      style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)));

  Widget _slider(String label, double value, double min, double max,
      Function(double) onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
                maxLines: 2)),
        Text('${value.toStringAsFixed(1)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ]),
      Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: ((max - min) * 10).toInt(),
          onChanged: onChanged),
    ]);
  }

  Widget _buildInfoChip(String label, String value) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(8)),
      child: Column(children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold))
      ]));
}
