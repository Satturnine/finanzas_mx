import 'dart:convert';

class CreditCard {
  String id;
  String name;
  int cutOffDay;
  int paymentDay;
  double currentPeriodSpending;
  double amountDueAtCut;
  List<CardPayment> payments;
  List<PeriodHistory> history;

  CreditCard({
    required this.id,
    required this.name,
    this.cutOffDay = 1,
    this.paymentDay = 15,
    this.currentPeriodSpending = 0,
    this.amountDueAtCut = 0,
    List<CardPayment>? payments,
    List<PeriodHistory>? history,
  })  : payments = payments ?? [],
        history = history ?? [];

  DateTime get nextCutOff {
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, _clampDay(now.year, now.month, cutOffDay));
    if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
      final m = now.month + 1;
      final y = m > 12 ? now.year + 1 : now.year;
      final month = m > 12 ? 1 : m;
      next = DateTime(y, month, _clampDay(y, month, cutOffDay));
    }
    return next;
  }

  DateTime get nextPaymentDate {
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, _clampDay(now.year, now.month, paymentDay));
    if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
      final m = now.month + 1;
      final y = m > 12 ? now.year + 1 : now.year;
      final month = m > 12 ? 1 : m;
      next = DateTime(y, month, _clampDay(y, month, paymentDay));
    }
    return next;
  }

  int get daysToCutOff => nextCutOff.difference(DateTime.now()).inDays;
  int get daysToPayment => nextPaymentDate.difference(DateTime.now()).inDays;

  double get totalPaidThisPeriod {
    final lastCut = _lastCutOffDate();
    return payments
        .where((p) => p.date.isAfter(lastCut) || p.date.isAtSameMomentAs(lastCut))
        .fold(0.0, (sum, p) => sum + p.amount);
  }

  double get pendingDebt => (amountDueAtCut - totalPaidThisPeriod).clamp(0, double.infinity);

  bool get isPaid => amountDueAtCut > 0 && pendingDebt <= 0;

  bool get isOverdue {
    final now = DateTime.now();
    final lastPayDate = _lastPaymentDueDate();
    return now.isAfter(lastPayDate) && !isPaid && amountDueAtCut > 0;
  }

  String get statusBadge {
    if (amountDueAtCut <= 0) return 'sin_adeudo';
    if (isPaid) return 'pagada';
    if (totalPaidThisPeriod > 0) return 'abonado';
    if (isOverdue) return 'vencida';
    return 'pendiente';
  }

  DateTime _lastCutOffDate() {
    final now = DateTime.now();
    var last = DateTime(now.year, now.month, _clampDay(now.year, now.month, cutOffDay));
    if (last.isAfter(now)) {
      final m = now.month - 1;
      final y = m < 1 ? now.year - 1 : now.year;
      final month = m < 1 ? 12 : m;
      last = DateTime(y, month, _clampDay(y, month, cutOffDay));
    }
    return last;
  }

  DateTime _lastPaymentDueDate() {
    final now = DateTime.now();
    var last = DateTime(now.year, now.month, _clampDay(now.year, now.month, paymentDay));
    if (last.isAfter(now)) {
      final m = now.month - 1;
      final y = m < 1 ? now.year - 1 : now.year;
      final month = m < 1 ? 12 : m;
      last = DateTime(y, month, _clampDay(y, month, paymentDay));
    }
    return last;
  }

  int _clampDay(int year, int month, int day) {
    final maxDay = DateTime(year, month + 1, 0).day;
    return day > maxDay ? maxDay : day;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'cutOffDay': cutOffDay,
        'paymentDay': paymentDay,
        'currentPeriodSpending': currentPeriodSpending,
        'amountDueAtCut': amountDueAtCut,
        'payments': payments.map((p) => p.toJson()).toList(),
        'history': history.map((h) => h.toJson()).toList(),
      };

  factory CreditCard.fromJson(Map<String, dynamic> json) => CreditCard(
        id: json['id'],
        name: json['name'],
        cutOffDay: json['cutOffDay'] ?? 1,
        paymentDay: json['paymentDay'] ?? 15,
        currentPeriodSpending: (json['currentPeriodSpending'] ?? 0).toDouble(),
        amountDueAtCut: (json['amountDueAtCut'] ?? 0).toDouble(),
        payments: (json['payments'] as List?)
                ?.map((p) => CardPayment.fromJson(p))
                .toList() ??
            [],
        history: (json['history'] as List?)
                ?.map((h) => PeriodHistory.fromJson(h))
                .toList() ??
            [],
      );
}

class CardPayment {
  DateTime date;
  double amount;
  String type; // total, minimo, adelanto_parcial, adelanto_total
  String note;

  CardPayment({
    required this.date,
    required this.amount,
    required this.type,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'amount': amount,
        'type': type,
        'note': note,
      };

  factory CardPayment.fromJson(Map<String, dynamic> json) => CardPayment(
        date: DateTime.parse(json['date']),
        amount: (json['amount'] ?? 0).toDouble(),
        type: json['type'] ?? 'total',
        note: json['note'] ?? '',
      );

  String get typeLabel {
    switch (type) {
      case 'total':
        return 'Pago total';
      case 'minimo':
        return 'Pago mínimo';
      case 'adelanto_parcial':
        return 'Adelanto parcial';
      case 'adelanto_total':
        return 'Adelanto total';
      default:
        return type;
    }
  }
}

class PeriodHistory {
  DateTime cutOffDate;
  double amountDue;
  List<CardPayment> payments;
  String status; // pagada, parcial, vencida

  PeriodHistory({
    required this.cutOffDate,
    required this.amountDue,
    required this.payments,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'cutOffDate': cutOffDate.toIso8601String(),
        'amountDue': amountDue,
        'payments': payments.map((p) => p.toJson()).toList(),
        'status': status,
      };

  factory PeriodHistory.fromJson(Map<String, dynamic> json) => PeriodHistory(
        cutOffDate: DateTime.parse(json['cutOffDate']),
        amountDue: (json['amountDue'] ?? 0).toDouble(),
        payments: (json['payments'] as List?)
                ?.map((p) => CardPayment.fromJson(p))
                .toList() ??
            [],
        status: json['status'] ?? 'pendiente',
      );
}

class Movement {
  String id;
  DateTime date;
  String type; // gasto, ingreso
  double amount;
  String origin; // Efectivo, Nu, Mercado Pago, Amex, BBVA TC, Santander
  String category;
  String incomeType; // quincena, tienda, prestamo, otro
  String note;

  Movement({
    required this.id,
    required this.date,
    required this.type,
    required this.amount,
    this.origin = '',
    this.category = '',
    this.incomeType = '',
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'type': type,
        'amount': amount,
        'origin': origin,
        'category': category,
        'incomeType': incomeType,
        'note': note,
      };

  factory Movement.fromJson(Map<String, dynamic> json) => Movement(
        id: json['id'],
        date: DateTime.parse(json['date']),
        type: json['type'],
        amount: (json['amount'] ?? 0).toDouble(),
        origin: json['origin'] ?? '',
        category: json['category'] ?? '',
        incomeType: json['incomeType'] ?? '',
        note: json['note'] ?? '',
      );

  String toCsvLine() {
    return '${date.toIso8601String().split('T')[0]},$type,$amount,"$origin","$category","$incomeType","$note"';
  }

  static String csvHeader() {
    return 'Fecha,Tipo,Monto,Origen,Categoria,TipoIngreso,Nota';
  }
}

class DebitAccount {
  String id;
  String name;
  double balance;

  DebitAccount({
    required this.id,
    required this.name,
    this.balance = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'balance': balance,
      };

  factory DebitAccount.fromJson(Map<String, dynamic> json) => DebitAccount(
        id: json['id'],
        name: json['name'],
        balance: (json['balance'] ?? 0).toDouble(),
      );
}

class AppConfig {
  double quincenaAmount;
  List<int> quincenaDays;

  AppConfig({
    this.quincenaAmount = 12500,
    List<int>? quincenaDays,
  }) : quincenaDays = quincenaDays ?? [14, 29];

  Map<String, dynamic> toJson() => {
        'quincenaAmount': quincenaAmount,
        'quincenaDays': quincenaDays,
      };

  factory AppConfig.fromJson(Map<String, dynamic> json) => AppConfig(
        quincenaAmount: (json['quincenaAmount'] ?? 12500).toDouble(),
        quincenaDays: (json['quincenaDays'] as List?)?.cast<int>() ?? [14, 29],
      );
}
