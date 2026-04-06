import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/storage_service.dart';
import '../widgets/cash_section.dart';
import '../widgets/debit_section.dart';
import '../widgets/credit_card_section.dart';
import '../widgets/timeline_section.dart';
import '../widgets/movements_section.dart';
import '../widgets/add_movement_dialog.dart';
import '../screens/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final StorageService _storage = StorageService();

  double _cash = 0;
  List<DebitAccount> _debitAccounts = [];
  List<CreditCard> _cards = [];
  List<Movement> _movements = [];
  AppConfig _config = AppConfig();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _cash = _storage.loadCash();
      _debitAccounts = _storage.loadDebitAccounts();
      _cards = _storage.loadCards();
      _movements = _storage.loadMovements();
      _config = _storage.loadConfig();
    });
  }

  void _saveAll() {
    _storage.saveCash(_cash);
    _storage.saveDebitAccounts(_debitAccounts);
    _storage.saveCards(_cards);
    _storage.saveMovements(_movements);
    _storage.saveConfig(_config);
  }

  double get _totalDebitBalance =>
      _debitAccounts.fold(0.0, (sum, a) => sum + a.balance);

  double get _totalPendingDebt =>
      _cards.fold(0.0, (sum, c) => sum + c.pendingDebt);

  double get _capitalTotal => _cash + _totalDebitBalance - _totalPendingDebt;

  (String, int) get _nextEvent {
    final now = DateTime.now();
    String nextDesc = '';
    int minDays = 999;

    for (final card in _cards) {
      final daysToCut = card.daysToCutOff;
      if (daysToCut < minDays) {
        minDays = daysToCut;
        nextDesc = 'Corte ${card.name}';
      }
      final daysToPay = card.daysToPayment;
      if (daysToPay < minDays) {
        minDays = daysToPay;
        nextDesc = 'Pago ${card.name}';
      }
    }
    return (nextDesc, minDays);
  }

  void _onCashChanged(double value) {
    setState(() => _cash = value);
    _storage.saveCash(_cash);
  }

  void _onDebitChanged(List<DebitAccount> accounts) {
    setState(() => _debitAccounts = accounts);
    _storage.saveDebitAccounts(_debitAccounts);
  }

  void _onCardsChanged(List<CreditCard> cards) {
    setState(() => _cards = cards);
    _storage.saveCards(_cards);
  }

  void _onMovementAdded(Movement movement) {
    setState(() {
      _movements.insert(0, movement);

      if (movement.type == 'gasto') {
        if (movement.origin == 'Efectivo') {
          _cash -= movement.amount;
          _storage.saveCash(_cash);
        } else {
          // Find the matching credit card
          final cardIndex = _cards.indexWhere((c) =>
              c.name == movement.origin ||
              (movement.origin == 'BBVA TC' && c.name == 'BBVA'));
          if (cardIndex >= 0) {
            _cards[cardIndex].currentPeriodSpending += movement.amount;
            _storage.saveCards(_cards);
          }
        }
      } else if (movement.type == 'ingreso') {
        // Add to cash by default
        _cash += movement.amount;
        _storage.saveCash(_cash);
      }
    });
    _storage.saveMovements(_movements);
  }

  void _showAddMovement() async {
    final result = await showModalBottomSheet<Movement>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => AddMovementDialog(
        cards: _cards,
        config: _config,
        onQuincenaSimulate: _showQuincenaSimulator,
      ),
    );
    if (result != null) {
      _onMovementAdded(result);
      if (result.type == 'ingreso' && result.incomeType == 'quincena') {
        _showQuincenaSimulator();
      }
    }
  }

  void _showQuincenaSimulator() {
    final upcomingPayments = _cards.where((c) => c.daysToPayment <= 15 && c.pendingDebt > 0).toList();
    final totalPayments = upcomingPayments.fold(0.0, (sum, c) => sum + c.pendingDebt);
    final freeBalance = _config.quincenaAmount - totalPayments;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Simulador de Quincena'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _simRow('Ingreso quincena:', '\$${_config.quincenaAmount.toStringAsFixed(0)}', Colors.greenAccent),
              const SizedBox(height: 12),
              const Text('Pagos TC próximos 15 días:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              if (upcomingPayments.isEmpty)
                const Text('  Sin pagos pendientes', style: TextStyle(color: Colors.grey)),
              ...upcomingPayments.map((c) => Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(c.name),
                        Text('-\$${c.pendingDebt.toStringAsFixed(0)}',
                            style: const TextStyle(color: Colors.redAccent)),
                      ],
                    ),
                  )),
              const Divider(height: 24),
              _simRow(
                'Saldo libre:',
                '${freeBalance < 0 ? "-" : ""}\$${freeBalance.abs().toStringAsFixed(0)}',
                freeBalance >= 0 ? Colors.greenAccent : Colors.redAccent,
              ),
              if (freeBalance < 0)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Deficit: no alcanza para cubrir TCs',
                      style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
        ],
      ),
    );
  }

  Widget _simRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 15)),
        Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final (nextDesc, nextDays) = _nextEvent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finanzas MX', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.calculate_outlined),
            tooltip: 'Simulador Quincena',
            onPressed: _showQuincenaSimulator,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    cards: _cards,
                    config: _config,
                    debitAccounts: _debitAccounts,
                    movements: _movements,
                    cash: _cash,
                    storage: _storage,
                    onCardsChanged: _onCardsChanged,
                    onConfigChanged: (c) {
                      setState(() => _config = c);
                      _storage.saveConfig(_config);
                    },
                    onDebitAccountsChanged: _onDebitChanged,
                    onDataImported: _loadData,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Sticky header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2E),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              children: [
                const Text('Capital Total', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 2),
                Text(
                  '${_capitalTotal < 0 ? "-" : ""}\$${_capitalTotal.abs().toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _capitalTotal >= 0 ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 4),
                if (nextDesc.isNotEmpty)
                  Text(
                    '$nextDesc en $nextDays días',
                    style: TextStyle(
                      color: nextDays <= 7 ? Colors.redAccent : Colors.grey.shade400,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          // Scrollable content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 80),
              children: [
                CashSection(cash: _cash, onChanged: _onCashChanged),
                DebitSection(accounts: _debitAccounts, onChanged: _onDebitChanged),
                CreditCardSection(cards: _cards, onChanged: _onCardsChanged, storage: _storage),
                TimelineSection(cards: _cards),
                MovementsSection(movements: _movements),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddMovement,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
