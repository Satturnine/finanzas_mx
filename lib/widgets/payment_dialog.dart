import 'package:flutter/material.dart';
import '../models/models.dart';

class PaymentDialog extends StatefulWidget {
  final CreditCard card;

  const PaymentDialog({super.key, required this.card});

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  String _paymentType = 'total';
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.card.pendingDebt.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onTypeChanged(String type) {
    setState(() {
      _paymentType = type;
      if (type == 'total' || type == 'adelanto_total') {
        _amountController.text = widget.card.pendingDebt.toStringAsFixed(2);
      } else {
        _amountController.text = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade600,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('Registrar pago - ${widget.card.name}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Deuda pendiente: \$${widget.card.pendingDebt.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            const Text('Tipo de pago:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _typeChip('total', 'Pago total'),
                _typeChip('minimo', 'Pago mínimo'),
                _typeChip('adelanto_parcial', 'Adelanto parcial'),
                _typeChip('adelanto_total', 'Adelanto total'),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Monto', prefixText: '\$ '),
              enabled: _paymentType == 'minimo' || _paymentType == 'adelanto_parcial',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Nota (opcional)', hintText: 'ej. transferí desde BBVA débito'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(_amountController.text) ?? 0;
                  if (amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ingresa un monto válido')),
                    );
                    return;
                  }
                  Navigator.pop(
                    context,
                    CardPayment(
                      date: DateTime.now(),
                      amount: amount,
                      type: _paymentType,
                      note: _noteController.text.trim(),
                    ),
                  );
                },
                child: const Text('Confirmar pago', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _typeChip(String value, String label) {
    final selected = _paymentType == value;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, color: selected ? Colors.black : null)),
      selected: selected,
      onSelected: (_) => _onTypeChanged(value),
      selectedColor: Colors.tealAccent.shade400,
    );
  }
}
