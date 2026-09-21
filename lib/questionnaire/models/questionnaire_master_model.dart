class QuestionnaireMaster {
  final List<QuestionModel> questions;

  QuestionnaireMaster({required this.questions});

  factory QuestionnaireMaster.fromJson(Map<String, dynamic> json) {
    var rawData = json['data'] ?? {};
    var list = rawData['questions'] as List? ?? [];
    List<QuestionModel> questionsList =
        list.map((i) => QuestionModel.fromJson(i)).toList();
    return QuestionnaireMaster(questions: questionsList);
  }
}

class QuestionModel {
  final String question;
  final String field;
  final String type;
  final String? instruction;
  final String? placeholder;
  final List<OptionModel>? options;
  final List<OptionModel>? dosageForms;
  final List<OptionModel>? frequencyOptions;
  final List<OptionModel>? ratingScale;
  final List<RatingQuestionModel>? questions; // for rating type sub-questions

  QuestionModel({
    required this.question,
    required this.field,
    required this.type,
    this.instruction,
    this.placeholder,
    this.options,
    this.dosageForms,
    this.frequencyOptions,
    this.ratingScale,
    this.questions,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      question: json['question'] ?? '',
      field: json['field'] ?? '',
      type: json['type'] ?? '',
      instruction: json['instruction'],
      placeholder: json['placeholder'],
      options: json['options'] != null
          ? (json['options'] as List)
              .map((i) => OptionModel.fromJson(i))
              .toList()
          : null,
      dosageForms: json['dosage_forms'] != null
          ? (json['dosage_forms'] as List)
              .map((i) => OptionModel.fromJson(i))
              .toList()
          : null,
      frequencyOptions: json['frequency_options'] != null
          ? (json['frequency_options'] as List)
              .map((i) => OptionModel.fromJson(i))
              .toList()
          : null,
      ratingScale: json['rating_scale'] != null
          ? (json['rating_scale'] as List)
              .map((i) => OptionModel.fromJson(i))
              .toList()
          : null,
      questions: json['questions'] != null
          ? (json['questions'] as List)
              .map((i) => RatingQuestionModel.fromJson(i))
              .toList()
          : null,
    );
  }
}

class OptionModel {
  final String code;
  final String title;

  OptionModel({required this.code, required this.title});

  factory OptionModel.fromJson(Map<String, dynamic> json) {
    return OptionModel(
      code: json['code']?.toString() ?? json['value']?.toString() ?? '',
      title: json['title']?.toString() ?? json['label']?.toString() ?? '',
    );
  }
}

class RatingQuestionModel {
  final String trait;
  final String code;
  final String question;
  final String textcolor;
  final String containercolor;

  RatingQuestionModel(
      {required this.trait, required this.code, required this.question, required this.textcolor, required this.containercolor});

  factory RatingQuestionModel.fromJson(Map<String, dynamic> json) {
    return RatingQuestionModel(
      trait: json['trait'] ?? '',
      code: json['code'] ?? '',
      question: json['question'] ?? '',
      textcolor: json['text_color'] ?? '',
      containercolor: json['container_color'] ?? '',
    );
  }
}
