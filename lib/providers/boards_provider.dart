import 'package:flutter/foundation.dart';
import '../models/board.dart';
import '../models/pin.dart';
import '../services/api_service.dart';

class BoardsProvider extends ChangeNotifier {
  final ApiService _api;

  List<Board> _boards = [];
  List<Pin> _pinsForSelectedBoard = [];
  Board? _selectedBoard;
  bool _isLoading = false;
  bool _isLoadingPins = false;
  String? _error;

  BoardsProvider(this._api);

  List<Board> get boards => _boards;
  List<Pin> get pinsForSelectedBoard => _pinsForSelectedBoard;
  Board? get selectedBoard => _selectedBoard;
  bool get isLoading => _isLoading;
  bool get isLoadingPins => _isLoadingPins;
  String? get error => _error;

  Future<void> loadBoards() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _boards = await _api.getAllBoards();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPins(Board board) async {
    _selectedBoard = board;
    _isLoadingPins = true;
    _pinsForSelectedBoard = [];
    notifyListeners();

    try {
      _pinsForSelectedBoard = await _api.getAllPins(board.id);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingPins = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    _boards = [];
    await loadBoards();
  }
}
