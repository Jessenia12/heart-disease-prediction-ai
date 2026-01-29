class Prediction {
  final int? id;
  final int age;
  final int sex;
  final int chestPainType;
  final int bp;
  final int cholesterol;
  final int fbsOver120;
  final int ekgResults;
  final int maxHr;
  final int exerciseAngina;
  final double stDepression;
  final int slopeOfSt;
  final int numberOfVesselsFluro;
  final int thallium;
  final int? prediction;
  final String? label;
  final double? confidence;
  final DateTime? timestamp;

  Prediction({
    this.id,
    required this.age,
    required this.sex,
    required this.chestPainType,
    required this.bp,
    required this.cholesterol,
    required this.fbsOver120,
    required this.ekgResults,
    required this.maxHr,
    required this.exerciseAngina,
    required this.stDepression,
    required this.slopeOfSt,
    required this.numberOfVesselsFluro,
    required this.thallium,
    this.prediction,
    this.label,
    this.confidence,
    this.timestamp,
  });

  /// 👉 Para enviar datos al endpoint /predict
  Map<String, dynamic> toJson() {
    return {
      'Age': age,
      'Sex': sex,
      'Chest pain type': chestPainType,
      'BP': bp,
      'Cholesterol': cholesterol,
      'FBS over 120': fbsOver120,
      'EKG results': ekgResults,
      'Max HR': maxHr,
      'Exercise angina': exerciseAngina,
      'ST depression': stDepression,
      'Slope of ST': slopeOfSt,
      'Number of vessels fluro': numberOfVesselsFluro,
      'Thallium': thallium,
    };
  }

  /// 👉 Para leer datos del endpoint /history
  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'],
      age: json['age'] ?? 0,
      sex: json['sex'] ?? 0,
      chestPainType: json['chest_pain_type'] ?? 0,
      bp: json['bp'] ?? 0,
      cholesterol: json['cholesterol'] ?? 0,
      fbsOver120: json['fbs_over_120'] ?? 0,
      ekgResults: json['ekg_results'] ?? 0,
      maxHr: json['max_hr'] ?? 0,
      exerciseAngina: json['exercise_angina'] ?? 0,
      stDepression: (json['st_depression'] ?? 0).toDouble(),
      slopeOfSt: json['slope_of_st'] ?? 0,
      numberOfVesselsFluro: json['number_of_vessels_fluro'] ?? 0,
      thallium: json['thallium'] ?? 0,
      prediction: json['prediction'],
      label: json['label'],
      confidence: json['probability'] != null
          ? (json['probability'] as num).toDouble()
          : null,
      timestamp: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}
