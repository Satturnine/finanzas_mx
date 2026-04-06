import 'package:flutter/material.dart';
import '../models/models.dart';

class DebitSection extends StatefulWidget {
  final List<DebitAccount> accounts;
  final ValueChanged<List<DebitAccount>> onChanged;

  const DebitSection({super.key, required this.accounts, required this.onChanged});

  @override
  State<DebitSection> createState() => _DebitSectionState();
}

class _DebitSectionState extends State<DebitSection> {
  bool _expanded = true;

  double get _total => widget.accounts.fold(0.0, (s, a) => s + a.balance);

  void _editBalance(int index) {
    final account = widget.accounts[index];
    final controller = TextEditingController(text: account.balance.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: Text('Editar ${account.name}'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Saldo', prefixText: '\$ '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? account.balance;
              final updated = List<DebitAccount>.from(widget.accounts);
              updated[index] = DebitAccount(id: account.id, name: account.name, balance: val);
              widget.onChanged(updated);
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Text('🏦', style: TextStyle(fontSize: 22)),
            title: const Text('Cuentas de débito', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$${_total.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _total >= 0 ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
                Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            ...widget.accounts.asMap().entries.map((entry) {
              final i = entry.key;
              final a = entry.value;
              return ListTile(
                dense: true,
                title: Text(a.name),
                trailing: Text(
                  '\$${a.balance.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: a.balance >= 0 ? Colors.greenAccent : Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => _editBalance(i),
              );
            }),
        ],
      ),
    );
  }
}
