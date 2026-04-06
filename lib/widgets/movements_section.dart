import 'package:flutter/material.dart';
import '../models/models.dart';

class MovementsSection extends StatefulWidget {
  final List<Movement> movements;

  const MovementsSection({super.key, required this.movements});

  @override
  State<MovementsSection> createState() => _MovementsSectionState();
}

class _MovementsSectionState extends State<MovementsSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final recent = widget.movements.take(20).toList();
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Text('📋', style: TextStyle(fontSize: 22)),
            title: const Text('Últimos movimientos', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${widget.movements.length}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(width: 4),
                Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            recent.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Sin movimientos', style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recent.length,
                    itemBuilder: (_, i) {
                      final m = recent[i];
                      final isGasto = m.type == 'gasto';
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          isGasto ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isGasto ? Colors.redAccent : Colors.greenAccent,
                          size: 20,
                        ),
                        title: Text(
                          isGasto
                              ? '${m.origin}${m.category.isNotEmpty ? ' - ${m.category}' : ''}'
                              : m.incomeType.isNotEmpty
                                  ? _incomeLabel(m.incomeType)
                                  : 'Ingreso',
                          style: const TextStyle(fontSize: 14),
                        ),
                        subtitle: m.note.isNotEmpty
                            ? Text(m.note, style: const TextStyle(fontSize: 12, color: Colors.grey))
                            : null,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${isGasto ? "-" : "+"}\$${m.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: isGasto ? Colors.redAccent : Colors.greenAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${m.date.day}/${m.date.month}/${m.date.year}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
        ],
      ),
    );
  }

  String _incomeLabel(String type) {
    switch (type) {
      case 'quincena':
        return 'Quincena';
      case 'tienda':
        return 'Tienda de abarrotes';
      case 'prestamo':
        return 'Préstamo recibido';
      default:
        return 'Otro ingreso';
    }
  }
}
