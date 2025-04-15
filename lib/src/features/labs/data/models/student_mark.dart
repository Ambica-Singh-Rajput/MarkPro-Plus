class StudentMark {
  final String studentId;
  final String name;
  final double? marks;

  StudentMark({
    required this.studentId,
    required this.name,
    this.marks,
  });

  factory StudentMark.fromMap(Map<String, dynamic> map) {
    return StudentMark(
      studentId: map['studentId'] ?? '',
      name: map['name'] ?? '',
      marks: map['marks']?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'name': name,
      'marks': marks,
    };
  }
}
