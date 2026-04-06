import 'package:flutter/material.dart';
import '../models/models.dart';

class CardHistoryDialog extends StatelessWidget {
  final CreditCard card;

  const CardHistoryDialog({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final history = card.history.take(6).toList();
    final currentPayments = card.payments.toList();

    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E2E),
      title: Text('Historial - ${card.name}'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current period
              const Text('Período actual',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.tealAccent)),
              const SizedBox(height: 4),
              Text('Monto a pagar: \$${card.amountDueAtCut.toStringAsFixed(2)}'),
              Text('Pagado: \$${card.totalPaidThisPeriod.toStringAsFixed(2)}'),
              Text('Pendiente: \$${card.pendingDebt.toStringAsFixed(2)}',
                  style: TextStyle(
                      color: card.pendingDebt > 0 ? Colors.redAccent : Colors.greenAccent)),
              if (currentPayments.isNotEmpty) ...[
                const SizedBox(height: 8),
                ...currentPayments.map((p) => Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 2),
                      child: Text(
                        '${p.date.day}/${p.date.month} - ${p.typeLabel}: \$${p.amount.toStringAsFixed(2)}${p.note.isNotEmpty ? ' (${p.note})' : ''}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    )),
              ],
              if (history.isNotEmpty) ...[
                const Divider(height: 24),
                const Text('Períodos anteriores',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.tealAccent)),
                const SizedBox(height: 8),
                ...history.map((h) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A3E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Corte: ${h.cutOffDate.day}/${h.cutOffDate.month}/${h.cutOffDate.year}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              _statusChip(h.status),
                            ],
                          ),
                          Text('Monto: \$${h.amountDue.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 13)),
                          ...h.payments.map((p) => Padding(
                                padding: const EdgeInsets.only(left: 8, top: 2),
                                child: Text(
                                  '${p.date.day}/${p.date.month} - ${p.typeLabel}: \$${p.amount.toStringAsFixed(2)}',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                ),
                              )),
                        ],
                      ),
                    )),
              ],
              if (history.isEmpty && currentPayments.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Sin historial registrado', style: TextStyle(color: Colors.grey)),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
      ],
    );
  }

  Widget _statusChip(String status) {
    Color color;
    String label;
    switch (status) {
      case 'pagada':
        color = Colors.greenAccent;
        label = '✅ Pagada';
        break;
      case 'parcial':
        color = Colors.amber;
        label = '🟡 Parcial';
        break;
      case 'vencida':
        color = Colors.redAccent;
        label = '⚠️ Vencida';
        break;
      default:
        color = Colors.grey;
        label = status;
    }
    return Text(label, style: TextStyle(color: color, fontSize: 12));
  }
}
