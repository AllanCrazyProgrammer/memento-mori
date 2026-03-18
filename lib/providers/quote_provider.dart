import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/quotes_data.dart';
import '../models/quote.dart';

class QuoteProvider extends ChangeNotifier {
  late StoicQuote _todayQuote;

  QuoteProvider() {
    final dayOfYear =
        DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    _todayQuote = stoicQuotes[dayOfYear % stoicQuotes.length];
  }

  StoicQuote get todayQuote => _todayQuote;

  void refresh() {
    _todayQuote = stoicQuotes[Random().nextInt(stoicQuotes.length)];
    notifyListeners();
  }
}
