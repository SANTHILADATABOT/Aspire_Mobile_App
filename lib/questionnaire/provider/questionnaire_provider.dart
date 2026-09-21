import 'package:flutter/material.dart';
import 'package:azpire_new/cling_ble_service.dart';
import '../models/questionnaire_master_model.dart';
import '../models/questionnaire_view_model.dart';
import '../repository/questionnaire_repository.dart';
import 'package:oktoast/oktoast.dart';

class QuestionnaireProvider with ChangeNotifier {
  final QuestionnaireRepository _repository = QuestionnaireRepository();
  final Set<int> _expandedQuestions = {0};

  Set<int> get expandedQuestions => _expandedQuestions;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  QuestionnaireMaster? _masterData;
  QuestionnaireMaster? get masterData => _masterData;

  QuestionnaireViewModel? _editingAnswers;
  QuestionnaireViewModel? get editingAnswers => _editingAnswers;

  // Local state for backing form questions map
  final Map<String, dynamic> _formAnswers = {};
  Map<String, dynamic> get formAnswers => _formAnswers;

  // Local state for medications
  List<MedicationModel> _medications = [];
  List<MedicationModel> get medications => _medications;

  void toggleQuestion(int index) {
    if (_expandedQuestions.contains(index)) {
      _expandedQuestions.remove(index);
    } else {
      _expandedQuestions.add(index);
    }

    notifyListeners();
  }

  void openQuestion(int index) {
    _expandedQuestions.add(index);
    notifyListeners();
  }
  /// Check if user has already completed the questionnaire.
  Future<bool> checkIfQuestionnaireExists(String userId) async {
    try {
      return await _repository.checkIfQuestionnaireExists(userId);
    } catch (e) {
      print("Provider checkQuestionnaireExists error: $e");
      rethrow;
    }
  }
  double get completionPercentage {
    if (_masterData == null) return 0;

    int total = _masterData!.questions.length;
    int completed = 0;

    for (final q in _masterData!.questions) {
      switch (q.type) {
        case "multi_select":
          final list = _formAnswers[q.field] as List?;
          if (list != null && list.isNotEmpty) {
            completed++;
          }
          break;

        case "text":
          final value = _formAnswers[q.field]?.toString().trim() ?? "";
          if (value.isNotEmpty) {
            completed++;
          }
          break;

        case "rating":
          bool allAnswered = true;

          for (final sub in q.questions ?? []) {
            final score =
                _formAnswers[sub.code.toLowerCase()] as int? ?? 0;

            if (score == 0) {
              allAnswered = false;
              break;
            }
          }

          if (allAnswered) {
            completed++;
          }
          break;

        case "medication":
        // Medication question itself counts as completed.
          completed++;
          break;

        default:
          final value = _formAnswers[q.field]?.toString().trim() ?? "";

          if (value.isNotEmpty) {
            completed++;
          }
      }
    }

    return total == 0 ? 0 : completed / total;
  }

  int get completedQuestions {
    if (_masterData == null) return 0;

    return (completionPercentage *
        _masterData!.questions.length)
        .round();
  }

  int get totalQuestions {
    if (_masterData == null) return 0;

    return _masterData!.questions.length;
  }
  String _cleanErrorMessage(dynamic e) {
    if (e == null) return "An unexpected error occurred.";
    String msg = e.toString().trim();
    if (msg.startsWith("Exception: ")) {
      msg = msg.substring("Exception: ".length).trim();
    }
    return msg.isNotEmpty ? msg : "An unexpected error occurred.";
  }

  /// Initialize and load questionnaire configuration.
  /// If [userId] is provided and questionnaire exists, loads existing answers (Edit Mode).
  Future<void> loadQuestionnaire(String userId,
      {bool isEditMode = false}) async
  {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Fetch master schema
      _masterData = await _repository.getMasterQuestions();

      // Clear any previous form data
      _formAnswers.clear();
      _medications.clear();

      // 2. Initialize default forms structure from master schema
      if (_masterData != null) {
        for (var question in _masterData!.questions) {
          if (question.type == "multi_select") {
            _formAnswers[question.field] = <String>[];
          } else if (question.type == "text") {
            _formAnswers[question.field] = "";
          } else if (question.type == "medication") {
            // handled separately via _medications
          } else if (question.type == "rating" && question.questions != null) {
            for (var subQ in question.questions!) {
              _formAnswers[subQ.code.toLowerCase()] =
                  0; // rating initially 0 (unselected)
            }
          } else {
            _formAnswers[question.field] = "";
          }
        }
      }

      // 3. In Edit Mode, fetch user responses and populate the form fields
      if (isEditMode) {
        _editingAnswers = await _repository.getUserQuestionnaire(userId);
        if (_editingAnswers != null) {
          // Map response values back to form
          _formAnswers['barriers'] =
              List<String>.from(_editingAnswers!.barriers);
          _formAnswers['motivation_code'] = _editingAnswers!.motivationCode;
          _formAnswers['personal_goal_text'] =
              _editingAnswers!.personalGoalText;
          _formAnswers['stress_code'] = _editingAnswers!.stressCode;
          _formAnswers['tone_code'] = _editingAnswers!.toneCode;
          _formAnswers['routine_code'] = _editingAnswers!.routineCode;
          _formAnswers['support_code'] = _editingAnswers!.supportCode;

          // Copy flat rating response values
          _editingAnswers!.personalityAnswers.forEach((key, val) {
            _formAnswers[key.toLowerCase()] = val;
          });

          // Copy medication list
          _medications =
              List<MedicationModel>.from(_editingAnswers!.medications);
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = _cleanErrorMessage(e);
      notifyListeners();
    }
  }

  /// Update individual question answer key.
  void updateAnswer(String field, dynamic value, int questionIndex) {
    _formAnswers[field] = value;
    if (questionIndex + 1 < _masterData!.questions.length) {
      _expandedQuestions.remove(questionIndex);

      if (questionIndex + 1 < _masterData!.questions.length) {

        _expandedQuestions.add(questionIndex + 1);

      }
    }

    notifyListeners();
  }

  /// Toggle multi-select checkbox item (specifically for barriers list).
  void toggleBarrier(String barrierCode, int questionIndex) {
    List<String> list = List<String>.from(_formAnswers['barriers'] ?? []);
    if (list.contains(barrierCode)) {
      list.remove(barrierCode);
    } else {
      list.add(barrierCode);
    }
    if (questionIndex + 1 < _masterData!.questions.length) {
      _expandedQuestions.remove(questionIndex);

      if (questionIndex + 1 < _masterData!.questions.length) {

        _expandedQuestions.add(questionIndex + 1);

      }
    }
    _formAnswers['barriers'] = list;
    notifyListeners();
  }

  /// Add a medication records
  void addMedication(MedicationModel val) {
    _medications.add(val);
    notifyListeners();
  }

  /// Update existing medication records
  void updateMedication(int index, MedicationModel val, int questionIndex) {
    if (index >= 0 && index < _medications.length) {
      _medications[index] = val;
      if (questionIndex + 1 < _masterData!.questions.length) {
        _expandedQuestions.remove(questionIndex);

        if (questionIndex + 1 < _masterData!.questions.length) {

          _expandedQuestions.add(questionIndex + 1);

        }
      }
      notifyListeners();
    }
  }

  /// Remove medication records
  Future<void> removeMedication(int index) async {
    if (index >= 0 && index < _medications.length) {
      final med = _medications[index];
      if (med.days.isNotEmpty) {
        try {
          int hour24 = med.isAm
              ? (med.hour == 12 ? 0 : med.hour)
              : (med.hour == 12 ? 12 : med.hour + 12);
          await ClingBleService.deleteMedsReminder(
            hour: hour24,
            minute: med.minute,
          );
          print("✅ Medication reminder deleted from watch: ${med.medicineName}");
        } catch (e) {
          print("❌ Failed to delete medication reminder from watch: $e");
        }
      }
      _medications.removeAt(index);
      notifyListeners();
    }
  }

  /// Validate form completion to verify necessary parameters are filled.
  String? validateForm() {
    if (_masterData == null) return "Configuration schema not initialized.";

    for (var q in _masterData!.questions) {
      if (q.type == "medication") continue;

      if (q.type == "multi_select") {
        // Option checklist
        final val = _formAnswers[q.field] as List?;
        if (val == null || val.isEmpty) {
          return "Please select at least one option for '${q.question}'.";
        }
      } else if (q.type == "text") {
        // Input validation
        final val = _formAnswers[q.field]?.toString().trim();
        if (val == null || val.isEmpty) {
          return "Please answer: '${q.question}'.";
        }
      } else if (q.type == "rating" && q.questions != null) {
        // Rating grid checks
        for (var sub in q.questions!) {
          final score = _formAnswers[sub.code.toLowerCase()] as int?;
          if (score == null || score == 0) {
            return "Please rate all statements under: '${q.question}'.";
          }
        }
      } else {
        // Single select categories
        final val = _formAnswers[q.field]?.toString().trim();
        if (val == null || val.isEmpty) {
          return "Please choose an option for '${q.question}'.";
        }
      }
    }
    return null; // All valid
  }

  /// Submits the current form data to save (for first time creation) or update (edit mode)
  /// Returns [true] if successful.
  Future<bool> submitResponse(String userId, {required bool isEditMode}) async {
    final validationError = validateForm();
    if (validationError != null) {
      showToast(validationError);
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Structure submission JSON maps base payload
      final Map<String, dynamic> payload = {
        "user_id": int.tryParse(userId) ?? userId,
        "barriers": _formAnswers['barriers'] ?? [],
        "motivation_code": _formAnswers['motivation_code'] ?? '',
        "personal_goal_text": _formAnswers['personal_goal_text'] ?? '',
        "stress_code": _formAnswers['stress_code'] ?? '',
        "tone_code": _formAnswers['tone_code'] ?? '',
        "routine_code": _formAnswers['routine_code'] ?? '',
        "support_code": _formAnswers['support_code'] ?? '',
        "medications": _medications.map((m) => m.toJson()).toList(),
      };

      // 2. Add flat personality responses at root level
      if (_masterData != null) {
        for (var q in _masterData!.questions) {
          if (q.type == "rating" && q.questions != null) {
            for (var sub in q.questions!) {
              final key = sub.code.toLowerCase();
              payload[sub.code.toLowerCase()] = _formAnswers[key] ?? 0;
            }
          }
        }
      }

      bool success = false;
      if (isEditMode && _editingAnswers != null) {
        success = await _repository.updateResponse(
            _editingAnswers!.questionnaireId, payload);
      } else {
        success = await _repository.saveResponse(payload);
      }

      _isSaving = false;
      if (success) {
        showToast(isEditMode
            ? "Questionnaire updated successfully!"
            : "Questionnaire saved successfully!");
      } else {
        _errorMessage =
            "Submission was not processed correctly. Please try again.";
      }
      notifyListeners();
      return success;
    } catch (e) {
      _isSaving = false;
      _errorMessage = _cleanErrorMessage(e);
      showToast(_errorMessage!);
      notifyListeners();
      return false;
    }
  }
}
