class AnalyticsResult {
  final String studentId;
  String name;
  final List<double> labMarks;
  final List<double> midMarks;
  final List<double> assignmentMarks;

  double get labAverage => _calculateAverage(labMarks);
  double get midAverage => _calculateAverage(midMarks);
  double get assignmentAverage => _calculateAverage(assignmentMarks);
  double get overallAverage => (labAverage + midAverage + assignmentAverage) / 3;

  AnalyticsResult({
    required this.studentId,
    required this.name,
    required this.labMarks,
    required this.midMarks,
    required this.assignmentMarks,
  });

  // Helper method to calculate average from a list of marks
  double _calculateAverage(List<double> marks) {
    if (marks.isEmpty) return 0.0;
    final sum = marks.reduce((a, b) => a + b);
    return sum / marks.length;
  }

  // Factory method to create an empty result
  factory AnalyticsResult.empty({
    required String studentId,
    required String name,
  }) {
    return AnalyticsResult(
      studentId: studentId,
      name: name,
      labMarks: [],
      midMarks: [],
      assignmentMarks: [],
    );
  }

  // Update student name
  void updateName(String newName) {
    name = newName;
  }

  // Method to get performance level
  String getPerformanceLevel() {
    if (overallAverage >= 85) return 'Excellent';
    if (overallAverage >= 75) return 'Very Good';
    if (overallAverage >= 65) return 'Good';
    if (overallAverage >= 50) return 'Average';
    return 'Needs Improvement';
  }

  // Method to get performance color
  String getPerformanceColor() {
    if (overallAverage >= 85) return '#4CAF50'; // Green
    if (overallAverage >= 75) return '#8BC34A'; // Light Green
    if (overallAverage >= 65) return '#FFC107'; // Amber
    if (overallAverage >= 50) return '#FF9800'; // Orange
    return '#F44336'; // Red
  }

  // Method to check if student is at risk
  bool isAtRisk() {
    return overallAverage < 50 || 
           labAverage < 50 || 
           midAverage < 50 || 
           assignmentAverage < 50;
  }

  // Convert to Map for charts
  Map<String, double> toChartData() {
    return {
      'Labs': labAverage,
      'Mids': midAverage,
      'Assignments': assignmentAverage,
      'Overall': overallAverage,
    };
  }
}
