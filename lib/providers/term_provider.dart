import 'package:flutter/foundation.dart';

import '../data/db_helper.dart';
import '../models/term.dart';

class TermProvider extends ChangeNotifier {
  final _db = DbHelper.instance;
  List<Term> _terms = [];

  List<Term> get terms => List.unmodifiable(_terms);

  Future<void> init() async {
    await _db.seedIfEmpty();
    await load();
  }

  Future<void> load() async {
    _terms = await _db.getAll();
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
}
