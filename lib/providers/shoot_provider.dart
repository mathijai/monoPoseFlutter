import 'package:flutter/foundation.dart';
import '../models/pin.dart';

class ShootProvider extends ChangeNotifier {
  final List<Pin> pins;
  int _currentIndex = 0;
  bool _isInfoVisible = true;

  ShootProvider(this.pins);

  int get currentIndex => _currentIndex;
  bool get isInfoVisible => _isInfoVisible;
  Pin? get currentPin => pins.isEmpty ? null : pins[_currentIndex];

  String get frameCounterText {
    if (pins.isEmpty) return '00/00';
    final current = (_currentIndex + 1).toString().padLeft(2, '0');
    final total = pins.length.toString().padLeft(2, '0');
    return '$current/$total';
  }

  void onPageChanged(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void toggleInfo() {
    _isInfoVisible = !_isInfoVisible;
    notifyListeners();
  }
}
