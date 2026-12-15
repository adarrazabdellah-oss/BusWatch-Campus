import 'package:flutter/material.dart';

/// Carte réutilisable qui affiche une ligne de bus.
class BusCard extends StatelessWidget {
  final String code;
  final String name;
  final Color color;
  final VoidCallback onTap;

  const BusCard({
    super.key,
    required this.code,
    required this.name,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      // Coupe la bande colorée et l'effet du clic aux coins arrondis.
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: color, width: 6)),
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color,
                child: const Icon(Icons.directions_bus, color: Colors.white),
              ),
              const SizedBox(width: 14),
              // Expanded évite que les longs noms débordent.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ligne $code',
                      style: TextStyle(color: color, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(name, style: const TextStyle(fontSize: 15)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Voir les détails',
                onPressed: onTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}