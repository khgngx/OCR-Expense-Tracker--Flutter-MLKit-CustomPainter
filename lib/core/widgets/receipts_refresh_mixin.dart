import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../app_scope.dart';
import '../../data/repositories/receipt_repository.dart';

/// Reloads a screen's data once on first build and again after every
/// repository write, so lists and charts stay current without manual refresh.
mixin ReceiptsRefreshMixin<T extends StatefulWidget> on State<T> {
  ReceiptRepository? _repository;
  StreamSubscription<void>? _changesSub;

  Future<void> reload();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repository = AppScope.of(context).receiptRepository;
    if (identical(repository, _repository) && _changesSub != null) {
      return;
    }
    _changesSub?.cancel();
    _repository = repository;
    _changesSub = repository.changes.listen((_) {
      if (mounted) {
        reload();
      }
    });
    reload();
  }

  @override
  void dispose() {
    _changesSub?.cancel();
    _changesSub = null;
    _repository = null;
    super.dispose();
  }
}
