import 'package:flutter/material.dart';
import 'encuesta_card.dart';

class EncuestaHistorialList extends StatelessWidget {
  final List<Map<String, dynamic>> historial;
  const EncuestaHistorialList({super.key, required this.historial});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: historial.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => EncuestaCard(encuesta: historial[i]),
    );
  }
}