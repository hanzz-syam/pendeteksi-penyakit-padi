import 'package:flutter/foundation.dart';

import '../models/prediction.dart';

class DetectionRecord {
  DetectionRecord({
    required this.id,
    required this.timestamp,
    required this.imageBytes,
    required this.glcmOutcome,
    required this.cnnOutcome,
    required this.primaryLabel,
    required this.primaryConfidence,
  });

  final String id;
  final DateTime timestamp;
  final Uint8List imageBytes;
  final ModelOutcome glcmOutcome;
  final ModelOutcome cnnOutcome;
  final String primaryLabel;
  final double primaryConfidence;
}

class AppState extends ChangeNotifier {
  String profileName = 'Petani Padi';
  String farmLocation = 'Lahan Utama';
  bool isEnglish = false;
  bool autoSaveHistory = true;
  bool showModelComparison = true;
  String searchQuery = '';

  final List<DetectionRecord> _history = [];
  List<DetectionRecord> get history => List.unmodifiable(_history);

  String tr(String id, String en) => isEnglish ? en : id;

  void setSearchQuery(String query) {
    final trimmed = query.trim();
    if (searchQuery == trimmed) return;
    searchQuery = trimmed;
    notifyListeners();
  }

  void updateProfile({required String name, required String location}) {
    profileName = name.trim().isEmpty ? 'Petani Padi' : name.trim();
    farmLocation = location.trim().isEmpty ? 'Lahan Utama' : location.trim();
    notifyListeners();
  }

  void setLanguage(bool english) {
    if (isEnglish == english) return;
    isEnglish = english;
    notifyListeners();
  }

  void setAutoSaveHistory(bool value) {
    autoSaveHistory = value;
    notifyListeners();
  }

  void setShowModelComparison(bool value) {
    showModelComparison = value;
    notifyListeners();
  }

  void addHistory(DetectionRecord record) {
    if (!autoSaveHistory) return;
    _history.insert(0, record);
    notifyListeners();
  }

  void removeHistory(String id) {
    _history.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}
