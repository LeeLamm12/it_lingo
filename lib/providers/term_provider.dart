import 'package:flutter/foundation.dart';

import '../data/db_helper.dart';
import '../models/term.dart';
import '../services/quiz_service.dart';

class TermProvider extends ChangeNotifier {
  final _db = DbHelper.instance;
  List<Term> _terms = [];
  bool _isLoaded = false;

  List<Term> get terms => List.unmodifiable(_terms);
  bool get isLoaded => _isLoaded;

  Future<void> init() async {
    await _db.seedIfEmpty();
    await load();
  }

  Future<void> load() async {
    _terms = await _db.getAll();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> add(Term t) async {
    await _db.insert(t);
    await load();
  }

  Future<void> update(Term t) async {
    await _db.update(t);
    await load();
  }

  Future<void> remove(Term t) async {
    _terms.removeWhere((x) => x.id == t.id);
    notifyListeners();
    await _db.delete(t.id);
  }

  /// Điểm duy nhất ghi nhận kết quả một câu trả lời Quiz (B2).
  /// Lưu ngay xuống SQLite để giữ lịch sử sai/đúng sau khi tắt mở app.
  /// Sau này có thể gắn ghi nhận streak (B3) ngay tại đây.
  Future<void> recordQuizAnswer(Term term, {required bool isCorrect}) async {
    final latest = _terms.where((t) => t.id == term.id).firstOrNull ?? term;
    final updated = applyQuizAnswer(latest, isCorrect: isCorrect);
    await update(updated);
    // TODO(streak): gắn ghi nhận tiến độ/streak ngày (B3) tại đây.
  }
}
