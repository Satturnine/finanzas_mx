import 'package:flutter/material.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:convert';
import '../models/models.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  final List<CreditCard> cards;
  final AppConfig config;
  final List<DebitAccount> debitAccounts;
  final List<Movement> movements;
  final double cash;
  final StorageService storage;
  final ValueChanged<List<CreditCard>> onCardsChanged;
  final ValueChanged<AppConfig> onConfigChanged;
  final ValueChanged<List<DebitAccount>> onDebitAccountsChanged;
  final VoidCallback onDataImported;

  const SettingsScreen({
    super.key,
    required this.cards,
    required this.config,
    required this.debitAccounts,
    required this.movements,
    required this.cash,
    required this.storage,
    required this.onCardsChanged,
    required this.onConfigChanged,
    required this.onDebitAccountsChanged,
    required this.onDataImported,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late List<CreditCard> _cards;
  late AppConfig _config;
  late List<DebitAccount> _debitAccounts;

  @override
  void initState() {
    super.initState();
    _cards = List.from(widget.cards);
    _config = widget.config;
    _debitAccounts = List.from(widget.debitAccounts);
  }

  void _editCardDates(int index) {
    final card = _cards[index];
    final cutController = TextEditingController(text: card.cutOffDay.toString());
    final payController = TextEditingController(text: card.paymentDay.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: Text('Fechas - ${card.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cutController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Día de corte (1-31)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: payController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Día de pago (1-31)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final cut = int.tryParse(cutController.text)?.clamp(1, 31) ?? card.cutOffDay;
              final pay = int.tryParse(payController.text)?.clamp(1, 31) ?? card.paymentDay;
              setState(() {
                _cards[index].cutOffDay = cut;
                _cards[index].paymentDay = pay;
              });
              widget.onCardsChanged(_cards);
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _editQuincena() {
    final controller = TextEditingController(text: _config.quincenaAmount.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Monto de quincena'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Monto', prefixText: '\$ '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? _config.quincenaAmount;
              setState(() => _config = AppConfig(quincenaAmount: val, quincenaDays: _config.quincenaDays));
              widget.onConfigChanged(_config);
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _addDebitAccount() {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Nueva cuenta de débito'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Nombre de la cuenta'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              setState(() {
                _debitAccounts.add(DebitAccount(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name,
                ));
              });
              widget.onDebitAccountsChanged(_debitAccounts);
              Navigator.pop(context);
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _exportMovementsCsv() {
    final lines = [Movement.csvHeader()];
    for (final m in widget.movements) {
      lines.add(m.toCsvLine());
    }
    final csv = lines.join('\n');
    final date = DateTime.now();
    widget.storage.downloadFile(csv, 'finanzas_movimientos_${date.year}${date.month}${date.day}.csv');
    _showSnack('Movimientos exportados');
  }

  void _exportStateCsv() {
    final lines = <String>[];
    lines.add('Tipo,Nombre,Saldo');
    lines.add('Efectivo,Efectivo en mano,${widget.cash}');
    for (final a in widget.debitAccounts) {
      lines.add('Debito,${a.name},${a.balance}');
    }
    for (final c in widget.cards) {
      lines.add('TC,${c.name},-${c.pendingDebt}');
    }
    final total = widget.cash +
        widget.debitAccounts.fold(0.0, (s, a) => s + a.balance) -
        widget.cards.fold(0.0, (s, c) => s + c.pendingDebt);
    lines.add('Total,Capital Total,$total');
    lines.add('Fecha,Export,${DateTime.now().toIso8601String()}');
    final csv = lines.join('\n');
    final date = DateTime.now();
    widget.storage.downloadFile(csv, 'finanzas_estado_${date.year}${date.month}${date.day}.csv');
    _showSnack('Estado exportado');
  }

  void _exportFullJson() {
    final json = widget.storage.exportFullBackup();
    final date = DateTime.now();
    widget.storage.downloadFile(json, 'finanzas_backup_${date.year}${date.month}${date.day}.json');
    _showSnack('Backup completo exportado');
  }

  void _importJson() {
    final input = html.FileUploadInputElement()..accept = '.json';
    input.click();
    input.onChange.listen((event) {
      final file = input.files?.first;
      if (file == null) return;
      final reader = html.FileReader();
      reader.readAsText(file);
      reader.onLoadEnd.listen((_) {
        final content = reader.result as String;
        _confirmImport(content);
      });
    });
  }

  void _importCsv() {
    final input = html.FileUploadInputElement()..accept = '.csv';
    input.click();
    input.onChange.listen((event) {
      final file = input.files?.first;
      if (file == null) return;
      final reader = html.FileReader();
      reader.readAsText(file);
      reader.onLoadEnd.listen((_) {
        final content = reader.result as String;
        _importMovementsFromCsv(content);
      });
    });
  }

  void _importMovementsFromCsv(String csv) {
    try {
      final lines = csv.split('\n').where((l) => l.trim().isNotEmpty).toList();
      if (lines.length < 2) {
        _showSnack('Archivo CSV vacío');
        return;
      }
      final movements = <Movement>[];
      for (int i = 1; i < lines.length; i++) {
        final parts = _parseCsvLine(lines[i]);
        if (parts.length >= 3) {
          movements.add(Movement(
            id: DateTime.now().millisecondsSinceEpoch.toString() + i.toString(),
            date: DateTime.tryParse(parts[0]) ?? DateTime.now(),
            type: parts[1],
            amount: double.tryParse(parts[2]) ?? 0,
            origin: parts.length > 3 ? parts[3] : '',
            category: parts.length > 4 ? parts[4] : '',
            incomeType: parts.length > 5 ? parts[5] : '',
            note: parts.length > 6 ? parts[6] : '',
          ));
        }
      }
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E2E),
          title: const Text('Importar movimientos'),
          content: Text('Se encontraron ${movements.length} movimientos. Esto reemplazará los movimientos actuales.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                widget.storage.saveMovements(movements);
                widget.onDataImported();
                Navigator.pop(context);
                _showSnack('${movements.length} movimientos importados');
              },
              child: const Text('Importar'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showSnack('Error al importar CSV');
    }
  }

  List<String> _parseCsvLine(String line) {
    final result = <String>[];
    var current = '';
    var inQuotes = false;
    for (int i = 0; i < line.length; i++) {
      final c = line[i];
      if (c == '"') {
        inQuotes = !inQuotes;
      } else if (c == ',' && !inQuotes) {
        result.add(current);
        current = '';
      } else {
        current += c;
      }
    }
    result.add(current);
    return result;
  }

  void _confirmImport(String jsonStr) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Restaurar backup'),
        content: const Text(
          'Esto reemplazará TODOS los datos actuales con el backup. ¿Continuar?',
          style: TextStyle(color: Colors.amber),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              try {
                widget.storage.importFullBackup(jsonStr);
                widget.onDataImported();
                Navigator.pop(context);
                _showSnack('Backup restaurado exitosamente');
              } catch (e) {
                Navigator.pop(context);
                _showSnack('Error al restaurar backup');
              }
            },
            child: const Text('Restaurar'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // Quincena config
          Card(
            child: ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Monto de quincena'),
              subtitle: Text('\$${_config.quincenaAmount.toStringAsFixed(0)}'),
              trailing: const Icon(Icons.edit),
              onTap: _editQuincena,
            ),
          ),
          // Credit card dates
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.credit_card),
                  title: Text('Fechas de tarjetas', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                ..._cards.asMap().entries.map((entry) {
                  final i = entry.key;
                  final c = entry.value;
                  return ListTile(
                    dense: true,
                    title: Text(c.name),
                    subtitle: Text('Corte: día ${c.cutOffDay} | Pago: día ${c.paymentDay}'),
                    trailing: const Icon(Icons.edit, size: 18),
                    onTap: () => _editCardDates(i),
                  );
                }),
              ],
            ),
          ),
          // Debit accounts management
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_balance),
                  title: const Text('Cuentas de débito', style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: _addDebitAccount,
                  ),
                ),
                ..._debitAccounts.map((a) => ListTile(
                      dense: true,
                      title: Text(a.name),
                      subtitle: Text('\$${a.balance.toStringAsFixed(2)}'),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Backup section
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.backup),
                  title: Text('Backup y Exportación', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '💾 Exporta tu backup cada quincena y guárdalo en Google Drive',
                    style: TextStyle(color: Colors.amber, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 8),
                _backupButton('Exportar movimientos CSV', Icons.table_chart, _exportMovementsCsv),
                _backupButton('Exportar estado actual CSV', Icons.assessment, _exportStateCsv),
                _backupButton('Backup completo JSON', Icons.save, _exportFullJson),
                const Divider(),
                _backupButton('Restaurar desde CSV', Icons.upload_file, _importCsv),
                _backupButton('Restaurar backup JSON', Icons.restore, _importJson),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _backupButton(String label, IconData icon, VoidCallback onTap) {
    return ListTile(
      dense: true,
      leading: Icon(icon, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}
