import '../domain/models/calculation_record.dart';

class HistoryService {
  static const int minGuaranteedCapacity = 30;
  static const int maxCapacity = 50;

  final List<CalculationRecord> _records = [];

  List<CalculationRecord> get allRecords => List.unmodifiable(_records);

  void addRecord(CalculationRecord record) {
    _records.insert(0, record); // el más reciente va primero
    if (_records.length > maxCapacity) {
      _records.removeLast(); // elimina el más antiguo
    }
  }

  void clearHistory() => _records.clear();
}