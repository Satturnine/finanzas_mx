import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import 'payment_dialog.dart';
import 'card_history_dialog.dart';

class CreditCardSection extends StatefulWidget {
  final List<CreditCard> cards;
  final ValueChanged<List<CreditCard>> onChanged;
  final StorageService storage;

  const CreditCardSection({
    super.key,
    required this.cards,
    required this.onChanged,
    required this.storage,
  });

  @override
  State<CreditCardSection> createState() => _CreditCardSectionState();
}

class _CreditCardSectionState extends State<CreditCardSection> {
  bool _expanded = true;

  Color _urgencyColor(int days) {
    if (days < 7) return Colors.redAccent;
    if (days <= 15) return Colors.amber;
    return Colors.greenAccent;
  }

  String _urgencyDot(int days) {
    if (days < 7) return '🔴';
    if (days <= 15) return '🟡';
    return '🟢';
  }

  Widget _statusBadge(CreditCard card) {
    switch (card.statusBadge) {
      case 'pagada':
        return _badge('✅ Pagada', Colors.greenAccent);
      case 'abonado':
        return _badge(
          '🟡 Abonado \$${card.totalPaidThisPeriod.toStringAsFixed(0)}, pendiente \$${card.pendingDebt.toStringAsFixed(0)}',
          Colors.amber,
        );
      case 'vencida':
        return _badge('⚠️ Vencida, revisar', Colors.redAccent);
      case 'sin_adeudo':
        return _badge('Sin adeudo', Colors.grey);
      default:
        return _badge('Pendiente', Colors.grey.shade400);
    }
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  void _editAmountDue(int index) {
    final card = widget.cards[index];
    final controller = TextEditingController(text: card.amountDueAtCut.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: Text('Monto a pagar - ${card.name}'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Monto del corte', prefixText: '\$ '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? card.amountDueAtCut;
              final updated = List<CreditCard>.from(widget.cards);
              updated[index].amountDueAtCut = val;
              widget.onChanged(updated);
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog(int index) async {
    final card = widget.cards[index];
    final result = await showModalBottomSheet<CardPayment>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => PaymentDialog(card: card),
    );
    if (result != null) {
      final updated = List<CreditCard>.from(widget.cards);
      updated[index].payments.add(result);
      if (result.type == 'total' || result.type == 'adelanto_total') {
        updated[index].amountDueAtCut = result.amount;
      }
      widget.onChanged(updated);
    }
  }

  void _showHistory(CreditCard card) {
    showDialog(
      context: context,
      builder: (_) => CardHistoryDialog(card: card),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Text('💳', style: TextStyle(fontSize: 22)),
            title: const Text('Tarjetas de crédito', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            ...widget.cards.asMap().entries.map((entry) {
              final i = entry.key;
              final card = entry.value;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A3E),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(card.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        _statusBadge(card),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Spending & amount due
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Gasto período', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              Text('\$${card.currentPeriodSpending.toStringAsFixed(2)}',
                                  style: const TextStyle(fontSize: 14)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _editAmountDue(i),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text('A pagar ', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                    const Icon(Icons.edit, size: 12, color: Colors.grey),
                                  ],
                                ),
                                Text('\$${card.amountDueAtCut.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Dates row
                    Row(
                      children: [
                        Text('${_urgencyDot(card.daysToCutOff)} Corte: ${card.daysToCutOff}d',
                            style: TextStyle(fontSize: 12, color: _urgencyColor(card.daysToCutOff))),
                        const SizedBox(width: 16),
                        Text('${_urgencyDot(card.daysToPayment)} Pago: ${card.daysToPayment}d',
                            style: TextStyle(fontSize: 12, color: _urgencyColor(card.daysToPayment))),
                      ],
                    ),
                    if (card.pendingDebt > 0) ...[
                      const SizedBox(height: 4),
                      Text('Deuda pendiente: \$${card.pendingDebt.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                    const SizedBox(height: 8),
                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 36,
                            child: ElevatedButton.icon(
                              onPressed: () => _showPaymentDialog(i),
                              icon: const Icon(Icons.payment, size: 16),
                              label: const Text('Registrar pago', style: TextStyle(fontSize: 12)),
                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 36,
                          child: OutlinedButton(
                            onPressed: () => _showHistory(card),
                            child: const Text('Historial', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          if (_expanded) const SizedBox(height: 8),
        ],
      ),
    );
  }
}
