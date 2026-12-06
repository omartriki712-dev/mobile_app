import 'package:flutter/foundation.dart';

/// Base class for MVVM ViewModels backed by [ChangeNotifier].
///
/// Guards against notifications after disposal when asynchronous work
/// completes after a page leaves the widget tree.
abstract class BaseViewModel extends ChangeNotifier {
  bool _isDisposed = false;

  bool get isDisposed => _isDisposed;

  @protected
  void notifyStateChanged() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
