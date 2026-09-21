import 'package:azpire_new/Controller/medication_history_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../Model/medication_history_model.dart';

class MedicationHistoryProvider with ChangeNotifier {
  final MedicationHistoryController _controller = MedicationHistoryController();

  List<MedicationHistoryModel> _historyList = [];
  bool _isLoading = false;
  bool _isSyncing = false;
  String? _errorMessage;

  List<MedicationHistoryModel> get historyList => _historyList;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  String? get errorMessage => _errorMessage;

  /// Performs sequential sync and fetch flow while locking concurrent calls.
  Future<void> syncAndFetchHistory(String userId) async {
    // Prevent overlapping sync requests
    if (_isSyncing) {
      print("⚠️ Sync already in progress, ignoring duplicate call.");
      return;
    }

    _isSyncing = true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final currentDate = DateFormat('yyyy-MM-dd').format(now);
      final currentTime = DateFormat('HH:mm').format(now);
      // final currentTime = DateFormat('HH:mm:ss').format(now);

      // Step 1: Sync history
      final syncSuccess = await _controller.syncMedicationHistory(
        userId: userId,
        currentDate: currentDate,
        currentTime: currentTime,
      );

      if (syncSuccess) {
        // Step 2: Fetch history lists
        final fetchedHistory = await _controller.getMedicationHistory(userId);
        _historyList = fetchedHistory;
      } else {
        _errorMessage =
            "Synchronization failed. Please check network connection.";
      }
    } catch (e) {
      _errorMessage = "Failed to sync: ${e.toString()}";
    } finally {
      _isSyncing = false;
      _isLoading = false;
      notifyListeners();
    }
  }
}
