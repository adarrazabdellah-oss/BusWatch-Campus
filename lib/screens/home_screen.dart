import 'package:flutter/material.dart';

import '../widgets/bus_card.dart';
import 'line_detail_screen.dart';

/// Données d'une ligne, telles que l'écran a besoin de les afficher.
/// L'étudiant 2 convertira ses modèles SQLite vers cette classe.
class LineItem {
  final String id;
  final String code;
  final String name;
  final Color color;
  final List<String> stops;

  const LineItem({
    required this.id,
    required this.code,
    required this.name,
    required this.color,
    required this.stops,
  });
}

/// Données d'un signalement à afficher.
class ReportItem {
  final String lineCode;
  final String stopName;
  final String status; // PASSAGE, COMPLET, RETARD ou PANNE
  final int crowdLevel; // 1 à 3
  final String time; // exemple : '08:10'

  const ReportItem({
    required this.lineCode,
    required this.stopName,
    required this.status,
    required this.crowdLevel,
    required this.time,
  });
}

// ----- Données temporaires, uniquement pour tester l'interface -----
const List<LineItem> demoLines = [
  LineItem(
    id: '1',
    code: 'L1',
    name: 'Gare — Centre-Ville — EST Nador',
    color: Color(0xFF1565C0),
    stops: ['Gare', 'Centre-Ville', 'Bibliothèque', 'Cité Universitaire', 'EST Nador'],
  ),
  LineItem(
    id: '2',
    code: 'L2',
    name: 'Cité Universitaire — Faculté',
    color: Color(0xFF00897B),
    stops: ['Cité Universitaire', 'Marché', 'Hôpital', 'Stade', 'Faculté'],
  ),
  LineItem(
    id: '3',
    code: 'L3',
    name: 'Centre-Ville — Faculté',
    color: Color(0xFFEF6C00),
    stops: ['Centre-Ville', 'Poste', 'Parc', 'Lycée', 'Faculté'],
  ),
  LineItem(
    id: '4',
    code: 'L4',
    name: 'Gare — Cité Universitaire',
    color: Color(0xFF6A1B9A),
    stops: ['Gare', 'Municipalité', 'Poste', 'Stade', 'Cité Universitaire'],
  ),
];

const List<ReportItem> demoReports = [
  ReportItem(lineCode: 'L1', stopName: 'Centre-Ville', status: 'PASSAGE', crowdLevel: 2, time: '08:10'),
  ReportItem(lineCode: 'L3', stopName: 'Parc', status: 'RETARD', crowdLevel: 1, time: '08:02'),
  ReportItem(lineCode: 'L2', stopName: 'Hôpital', status: 'COMPLET', crowdLevel: 3, time: '07:55'),
];

// ETA de démonstration (exemple du cahier des charges), non calculées.
const Map<String, Map<String, String>> demoEtas = {
  'L1': {
    'Bibliothèque': '08:16',
    'Cité Universitaire': '08:24',
    'EST Nador': '08:28',
  },
};

class HomeScreen extends StatefulWidget {
  final List<LineItem> lines;
  final List<ReportItem> reports;

  /// Ouvre le formulaire de signalement (étudiant 3).
  final VoidCallback? onReportPressed;

  /// Appelé quand on touche une ligne.
  final void Function(LineItem line)? onLineTap;

  /// ETA par code de ligne, puis par nom d'arrêt (étudiant 3).
  final Map<String, Map<String, String>> etasByLine;

  const HomeScreen({
    super.key,
    this.etasByLine = demoEtas,
    this.lines = demoLines,
    this.reports = demoReports,
    this.onReportPressed,
    this.onLineTap,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color darkBlue = Color(0xFF0D3B66);
  static const Color lightBlue = Color(0xFFE3F2FD);

  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Ignore les majuscules et les accents les plus courants.
  String _normalize(String text) {
    return text.toLowerCase().replaceAll(RegExp('[éèê]'), 'e').trim();
  }

  List<LineItem> get _filteredLines {
    final query = _normalize(_query);
    return widget.lines.where((line) {
      final searchable = [line.code, line.name, ...line.stops];
      return searchable.any((text) => _normalize(text).contains(query));
    }).toList();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lines = _filteredLines;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: darkBlue,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.directions_bus),
            SizedBox(width: 8),
            Text('BusWatch Campus'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: darkBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Signaler un bus'),
        onPressed: widget.onReportPressed ??
                () => _showMessage('Le formulaire sera bientôt disponible.'),
      ),
      body: SafeArea(
        child: Center(
          // Limite la largeur sur tablette ou en mode paysage.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              // Marge en bas pour que le bouton ne cache rien.
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                _buildSearchBar(),
                _buildSectionTitle('Lignes disponibles'),
                if (lines.isEmpty)
                  const Text('Aucune ligne trouvée. Essayez un autre nom d’arrêt.'),
                ...lines.map(_buildLineCard),
                _buildSectionTitle('Derniers signalements'),
                if (widget.reports.isEmpty)
                  const Text('Aucun signalement pour le moment.'),
                ...widget.reports.map(_buildReportCard),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Où est votre bus ?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: darkBlue),
          ),
          SizedBox(height: 6),
          Text(
            'Consultez les lignes du campus et les signalements partagés par les étudiants.',
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value),
      decoration: InputDecoration(
        hintText: 'Rechercher une ligne ou un arrêt',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
          icon: const Icon(Icons.clear),
          tooltip: 'Effacer',
          onPressed: () {
            _searchController.clear();
            setState(() => _query = '');
          },
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkBlue),
      ),
    );
  }

  Widget _buildLineCard(LineItem line) {
    return BusCard(
      code: line.code,
      name: line.name,
      color: line.color,
      onTap: () => _openLine(line),
    );
  }

  void _openLine(LineItem line) {
    if (widget.onLineTap != null) {
      widget.onLineTap!(line);
      return;
    }

    // La liste des signalements est classée du plus récent au plus ancien.
    final reports = widget.reports.where((r) => r.lineCode == line.code);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LineDetailScreen(
          line: line,
          lastReport: reports.isEmpty ? null : reports.first,
          etas: widget.etasByLine[line.code] ?? const {},
        ),
      ),
    );
  }

  Widget _buildReportCard(ReportItem report) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(_statusIcon(report.status), color: _statusColor(report.status)),
        title: Text('${report.lineCode} • ${report.stopName}'),
        subtitle: Text('${report.status} · Affluence ${report.crowdLevel}/3'),
        trailing: Text(report.time),
      ),
    );
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'COMPLET':
        return Icons.groups;
      case 'RETARD':
        return Icons.schedule;
      case 'PANNE':
        return Icons.build;
      default:
        return Icons.check_circle;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'COMPLET':
        return Colors.deepPurple;
      case 'RETARD':
        return Colors.orange;
      case 'PANNE':
        return Colors.red;
      default:
        return Colors.green;
    }
  }
}