import 'package:flutter/material.dart';
import '../models/models.dart';

class TimelineSection extends StatefulWidget {
  final List<CreditCard> cards;

  const TimelineSection({super.key, required this.cards});

  @override
  State<TimelineSection> createState() => _TimelineSectionState();
}

class _TimelineSectionState extends State<TimelineSection> {
  bool _expanded = false;

  List<_TimelineEvent> get _events {
    final events = <_TimelineEvent>[];
    for (final card in widget.cards) {
      events.add(_TimelineEvent(
        date: card.nextCutOff,
        label: 'Corte ${card.name}',
        type: 'corte',
        days: card.daysToCutOff,
      ));
      events.add(_TimelineEvent(
        date: card.nextPaymentDate,
        label: 'Pago ${card.name}',
        type: 'pago',
        days: card.daysToPayment,
      ));
    }
    events.sort((a, b) => a.date.compareTo(b.date));
    return events.where((e) => e.days <= 30).toList();
  }

  @override
  Widget build(BuildContext context) {
    final events = _events;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Text('📅', style: TextStyle(fontSize: 22)),
            title: const Text('Próximos 30 días', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded)
            events.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Sin eventos próximos', style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: events.length,
                    itemBuilder: (_, i) {
                      final e = events[i];
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          e.type == 'corte' ? Icons.content_cut : Icons.payment,
                          color: e.urgencyColor,
                          size: 20,
                        ),
                        title: Text(e.label),
                        trailing: Text(
                          '${e.days} días (${e.date.day}/${e.date.month})',
                          style: TextStyle(color: e.urgencyColor, fontWeight: FontWeight.w600),
                        ),
                      );
                    },
                  ),
        ],
      ),
    );
  }
}

class _TimelineEvent {
  final DateTime date;
  final String label;
  final String type;
  final int days;

  _TimelineEvent({
    required this.date,
    required this.label,
    required this.type,
    required this.days,
  });

  Color get urgencyColor {
    if (days < 7) return Colors.redAccent;
    if (days < 15) return Colors.amber;
    return Colors.greenAccent;
  }
}
