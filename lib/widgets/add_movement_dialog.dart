import 'package:flutter/material.dart';
import '../models/models.dart';

class AddMovementDialog extends StatefulWidget {
  final List<CreditCard> cards;
  final AppConfig config;
  final VoidCallback onQuincenaSimulate;

  const AddMovementDialog({
    super.key,
    required this.cards,
    required this.config,
    required this.onQuincenaSimulate,
  });

  @override
  State<AddMovementDialog> createState() => _AddMovementDialogState();
}

class _AddMovementDialogState extends State<AddMovementDialog> {
  String _type = 'gasto';
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _origin = 'Efectivo';
  String _category = '';
  String _incomeType = 'quincena';
  DateTime _date = DateTime.now();

  final _origins = ['Efectivo', 'Nu', 'Mercado Pago', 'Amex', 'BBVA TC', 'Santander'];
  final _incomeTypes = [
    ('quincena', 'Quincena'),
    ('tienda', 'Tienda de abarrotes'),
    ('prestamo', 'Préstamo recibido'),
    ('otro', 'Otro'),
  ];
  final _categories = [
    '',
    'Comida',
    'Transporte',
    'Servicios',
    'Entretenimiento',
    'Salud',
    'Ropa',
    'Hogar',
    'Educación',
    'Otro',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.tealAccent,
              onPrimary: Colors.black,
              surface: Color(0xFF1E1E2E),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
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
            const Text('Nuevo movimiento',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            // Type toggle
            Row(
              children: [
                Expanded(
                  child: _toggleButton('Gasto', 'gasto', Colors.redAccent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _toggleButton('Ingreso', 'ingreso', Colors.greenAccent),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Amount
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Monto', prefixText: '\$ '),
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 12),
            // Origin / Income type
            if (_type == 'gasto') ...[
              DropdownButtonFormField<String>(
                value: _origin,
                decoration: const InputDecoration(labelText: 'Origen'),
                items: _origins.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                onChanged: (v) => setState(() => _origin = v ?? 'Efectivo'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Categoría (opcional)'),
                items: _categories
                    .map((c) => DropdownMenuItem(
                        value: c, child: Text(c.isEmpty ? 'Sin categoría' : c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? ''),
              ),
            ] else ...[
              DropdownButtonFormField<String>(
                value: _incomeType,
                decoration: const InputDecoration(labelText: 'Tipo de ingreso'),
                items: _incomeTypes
                    .map((t) => DropdownMenuItem(value: t.$1, child: Text(t.$2)))
                    .toList(),
                onChanged: (v) => setState(() => _incomeType = v ?? 'otro'),
              ),
            ],
            const SizedBox(height: 12),
            // Date
            GestureDetector(
              onTap: _selectDate,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Fecha'),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${_date.day}/${_date.month}/${_date.year}'),
                    const Icon(Icons.calendar_today, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Note
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Nota (opcional)'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _type == 'gasto' ? Colors.redAccent : Colors.greenAccent,
                  foregroundColor: Colors.black,
                ),
                child: Text(
                  _type == 'gasto' ? 'Registrar gasto' : 'Registrar ingreso',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _toggleButton(String label, String type, Color color) {
    final selected = _type == type;
    return GestureDetector(
      onTap: () => setState(() => _type = type),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.2) : const Color(0xFF2A2A3E),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? color : Colors.transparent, width: 2),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? color : Colors.grey,
                fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _submit() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto válido')),
      );
      return;
    }

    final movement = Movement(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: _date,
      type: _type,
      amount: amount,
      origin: _type == 'gasto' ? _origin : '',
      category: _type == 'gasto' ? _category : '',
      incomeType: _type == 'ingreso' ? _incomeType : '',
      note: _noteController.text.trim(),
    );

    Navigator.pop(context, movement);
  }
}
