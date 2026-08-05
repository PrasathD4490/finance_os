import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Friend lend/borrow ledger (Khata). Stored as maps — no Hive codegen.
class KhataService {
  KhataService._();
  static final KhataService instance = KhataService._();

  static const boxName = 'khata_book';

  Box get _box {
    if (!Hive.isBoxOpen(boxName)) {
      throw StateError('Khata box is not open');
    }
    return Hive.box(boxName);
  }

  Listenable listenable() => _box.listenable();

  Future<void> addEntry({
    required String person,
    required String type, // give | take
    required double amount,
    String note = '',
  }) async {
    final name = person.trim();
    if (name.isEmpty) throw Exception('Enter a person name.');
    if (type != 'give' && type != 'take') {
      throw Exception('Invalid entry type.');
    }
    if (amount <= 0) throw Exception('Amount must be greater than zero.');

    await _box.add({
      'person': name,
      'type': type,
      'amount': amount,
      'note': note.trim(),
      'date': DateTime.now().toIso8601String(),
      'settled': false,
    });
  }

  Future<void> settlePerson(String person) async {
    final key = person.trim().toLowerCase();
    for (final entry in _box.toMap().entries) {
      final map = Map<String, dynamic>.from(entry.value as Map);
      if ('${map['person']}'.trim().toLowerCase() == key &&
          map['settled'] != true) {
        map['settled'] = true;
        await _box.put(entry.key, map);
      }
    }
  }

  Future<void> deleteEntry(dynamic key) async {
    await _box.delete(key);
  }

  List<Map<String, dynamic>> allEntriesNewestFirst() {
    final rows = <Map<String, dynamic>>[];
    for (final entry in _box.toMap().entries) {
      final map = Map<String, dynamic>.from(entry.value as Map);
      map['_key'] = entry.key;
      rows.add(map);
    }
    rows.sort((a, b) {
      final da = DateTime.tryParse('${a['date']}') ?? DateTime(2000);
      final db = DateTime.tryParse('${b['date']}') ?? DateTime(2000);
      return db.compareTo(da);
    });
    return rows;
  }

  List<Map<String, dynamic>> openEntries() =>
      allEntriesNewestFirst().where((e) => e['settled'] != true).toList();

  /// Net per person: + = they owe you, - = you owe them.
  Map<String, double> balancesByPerson() {
    final map = <String, double>{};
    for (final e in openEntries()) {
      final person = '${e['person']}'.trim();
      if (person.isEmpty) continue;
      final amount = (e['amount'] as num?)?.toDouble() ?? 0;
      final type = '${e['type']}';
      final delta = type == 'give' ? amount : -amount;
      map[person] = (map[person] ?? 0) + delta;
    }
    return map;
  }

  double get totalReceivable {
    var total = 0.0;
    for (final v in balancesByPerson().values) {
      if (v > 0) total += v;
    }
    return total;
  }

  double get totalPayable {
    var total = 0.0;
    for (final v in balancesByPerson().values) {
      if (v < 0) total += -v;
    }
    return total;
  }

  double get netKhata => totalReceivable - totalPayable;
}
