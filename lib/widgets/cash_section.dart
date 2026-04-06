import 'package:flutter/material.dart';

class CashSection extends StatefulWidget {
  final double cash;
  final ValueChanged<double> onChanged;

  const CashSection({super.key, required this.cash, required this.onChanged});

  @override
  State<CashSection> createState() => _CashSectionState();
}

class _CashSectionState extends State<CashSection> {
  bool _expanded = true;
  bool _editing = false;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.cash.toStringAsFixed(2));
  }

  @override
  void didUpdateWidget(CashSection old) {
    super.didUpdateWidget(old);
    if (!_editing) {
      _controller.text = widget.cash.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Text('💵', style: TextStyle(fontSize: 22)),
            title: const Text('Efectivo en mano', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$${widget.cash.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: widget.cash >= 0 ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
                Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Monto',
                        prefixText: '\$ ',
                      ),
                      onTap: () => _editing = true,
                      onSubmitted: (v) {
                        _editing = false;
                        final val = double.tryParse(v) ?? widget.cash;
                        widget.onChanged(val);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      _editing = false;
                      final val = double.tryParse(_controller.text) ?? widget.cash;
                      widget.onChanged(val);
                      FocusScope.of(context).unfocus();
                    },
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
