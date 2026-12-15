import 'package:flutter/material.dart';

import 'home_screen.dart'; // pour LineItem et ReportItem

class LineDetailScreen extends StatelessWidget {
  final LineItem line;

  /// Dernier signalement de la ligne (null s'il n'y en a pas).
  final ReportItem? lastReport;

  /// Résultats du calcul ETA : nom de l'arrêt -> heure 'HH:mm'.
  /// Le calcul est fait par l'étudiant 3, pas par cet écran.
  final Map<String, String> etas;

  const LineDetailScreen({
    super.key,
    required this.line,
    this.lastReport,
    this.etas = const {},
  });

  static const Color darkBlue = Color(0xFF0D3B66);
  static const Color lightBlue = Color(0xFFE3F2FD);

  @override
  Widget build(BuildContext context) {
    // Position du bus dans la liste (-1 si inconnue).
    final busIndex =
    lastReport == null ? -1 : line.stops.indexOf(lastReport!.stopName);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: darkBlue,
        foregroundColor: Colors.white,
        title: Text('Ligne ${line.code}'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  line.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                  ),
                ),
                const SizedBox(height: 12),
                _buildReportSummary(),
                const SizedBox(height: 20),
                for (int i = 0; i < line.stops.length; i++)
                  _buildStop(i, busIndex),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportSummary() {
    final report = lastReport;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: report == null
          ? const Text('Aucun signalement récent sur cette ligne.')
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dernier bus signalé : ${report.stopName} à ${report.time}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text('État : ${report.status}'),
          Text(
            'Affluence : ${report.crowdLevel}/3 '
                '(${_crowdLabel(report.crowdLevel)})',
          ),
        ],
      ),
    );
  }

  String _crowdLabel(int level) {
    if (level == 1) return 'faible';
    if (level == 2) return 'moyenne';
    return 'élevée';
  }

  /// Une ligne de la timeline : point + trait à gauche, texte à droite.
  Widget _buildStop(int index, int busIndex) {
    final name = line.stops[index];
    final isBusHere = index == busIndex;
    final isPassed = index < busIndex;
    final isLast = index == line.stops.length - 1;
    final color = isPassed ? Colors.grey : line.color;

    String info = '';
    if (isBusHere) {
      info = 'Bus signalé ici à ${lastReport!.time}';
    } else if (isPassed) {
      info = 'Déjà passé';
    } else if (busIndex >= 0) {
      info = 'ETA : ${etas[name] ?? 'non disponible'}';
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Icon(
                  isBusHere ? Icons.directions_bus : Icons.radio_button_checked,
                  color: color,
                  size: isBusHere ? 32 : 24,
                ),
                if (!isLast)
                  Expanded(child: Container(width: 3, color: color)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                      isBusHere ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  if (info.isNotEmpty) Text(info),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}