import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: AppHome(),
  ));
}

class AppHome extends StatefulWidget {
  const AppHome({super.key});

  @override
  State<AppHome> createState() => _AppHomeState();
}

class _AppHomeState extends State<AppHome> {
  // À remplacer par les données SQLite (étudiant 2) et les ETA (étudiant 3).
  List<LineItem> lines = demoLines;
  List<ReportItem> reports = demoReports;
  Map<String, Map<String, String>> etas = demoEtas;

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      lines: lines,
      reports: reports,
      etasByLine: etas,
      onReportPressed: () async {
        // 1. await Navigator.push(...) vers le formulaire (étudiant 3)
        // 2. relire les données, recalculer les ETA
        // 3. setState(() { ... }) pour rafraîchir l'accueil
      },
    );
  }
}