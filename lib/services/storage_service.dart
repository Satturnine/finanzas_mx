import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import '../models/models.dart';

class StorageService {
  static const String _keyCards = 'finanzas_tarjetas';
  static const String _keyMovements = 'finanzas_movimientos';
  static const String _keyConfig = 'finanzas_config';
  static const String _keyCash = 'finanzas_saldos_cash';
  static const String _keyDebitAccounts = 'finanzas_saldos_debit';

  // Credit Cards
  List<CreditCard> loadCards() {
    final data = html.window.localStorage[_keyCards];
    if (data == null) return _defaultCards();
    try {
      final list = jsonDecode(data) as List;
      return list.map((e) => CreditCard.fromJson(e)).toList();
    } catch (_) {
      return _defaultCards();
    }
  }

  void saveCards(List<CreditCard> cards) {
    html.window.localStorage[_keyCards] =
        jsonEncode(cards.map((c) => c.toJson()).toList());
  }

  List<CreditCard> _defaultCards() {
    return [
      CreditCard(id: 'nu', name: 'Nu', cutOffDay: 15, paymentDay: 25),
      CreditCard(id: 'mp', name: 'Mercado Pago', cutOffDay: 1, paymentDay: 15),
      CreditCard(id: 'amex', name: 'Amex', cutOffDay: 1, paymentDay: 15),
      CreditCard(id: 'bbva', name: 'BBVA', cutOffDay: 1, paymentDay: 15),
      CreditCard(id: 'santander', name: 'Santander', cutOffDay: 1, paymentDay: 15),
    ];
  }

  // Movements
  List<Movement> loadMovements() {
    final data = html.window.localStorage[_keyMovements];
    if (data == null) return [];
    try {
      final list = jsonDecode(data) as List;
      return list.map((e) => Movement.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  void saveMovements(List<Movement> movements) {
    html.window.localStorage[_keyMovements] =
        jsonEncode(movements.map((m) => m.toJson()).toList());
  }

  // Config
  AppConfig loadConfig() {
    final data = html.window.localStorage[_keyConfig];
    if (data == null) return AppConfig();
    try {
      return AppConfig.fromJson(jsonDecode(data));
    } catch (_) {
      return AppConfig();
    }
  }

  void saveConfig(AppConfig config) {
    html.window.localStorage[_keyConfig] = jsonEncode(config.toJson());
  }

  // Cash
  double loadCash() {
    final data = html.window.localStorage[_keyCash];
    if (data == null) return 0;
    return double.tryParse(data) ?? 0;
  }

  void saveCash(double cash) {
    html.window.localStorage[_keyCash] = cash.toString();
  }

  // Debit Accounts
  List<DebitAccount> loadDebitAccounts() {
    final data = html.window.localStorage[_keyDebitAccounts];
    if (data == null) return _defaultDebitAccounts();
    try {
      final list = jsonDecode(data) as List;
      return list.map((e) => DebitAccount.fromJson(e)).toList();
    } catch (_) {
      return _defaultDebitAccounts();
    }
  }

  void saveDebitAccounts(List<DebitAccount> accounts) {
    html.window.localStorage[_keyDebitAccounts] =
        jsonEncode(accounts.map((a) => a.toJson()).toList());
  }

  List<DebitAccount> _defaultDebitAccounts() {
    return [
      DebitAccount(id: 'bbva_debito', name: 'BBVA Débito'),
      DebitAccount(id: 'nu_debito', name: 'Nu Cuenta'),
    ];
  }

  // Full backup export
  String exportFullBackup() {
    final backup = {
      _keyCards: html.window.localStorage[_keyCards],
      _keyMovements: html.window.localStorage[_keyMovements],
      _keyConfig: html.window.localStorage[_keyConfig],
      _keyCash: html.window.localStorage[_keyCash],
      _keyDebitAccounts: html.window.localStorage[_keyDebitAccounts],
      'export_date': DateTime.now().toIso8601String(),
    };
    return jsonEncode(backup);
  }

  // Full backup import
  void importFullBackup(String jsonStr) {
    final backup = jsonDecode(jsonStr) as Map<String, dynamic>;
    final keys = [_keyCards, _keyMovements, _keyConfig, _keyCash, _keyDebitAccounts];
    for (final key in keys) {
      if (backup.containsKey(key) && backup[key] != null) {
        html.window.localStorage[key] = backup[key].toString();
      }
    }
  }

  // Download helper
  void downloadFile(String content, String filename) {
    final bytes = utf8.encode(content);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', filename)
      ..click();
    html.Url.revokeObjectUrl(url);
  }
}
