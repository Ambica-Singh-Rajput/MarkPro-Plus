import 'package:cloud_firestore/cloud_firestore.dart';
import 'student_mark.dart';

class MidSession {
  final String id;
  final String subjectName;
  final String branch;
  final String year;
  final String section;
  final String status;
  final List<StudentMark> studentMarks;
  final Map<String, Map<int, double>> internalMarks; // studentId -> {internalNumber -> marks}
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get computedStatus {
    if (studentMarks.isEmpty) return 'Pending';
    
    bool hasInternal1 = false;
    bool hasInternal2 = false;
    
    for (var student in studentMarks) {
      final marks = internalMarks[student.studentId] ?? {};
      if (marks.containsKey(1)) hasInternal1 = true;
      if (marks.containsKey(2)) hasInternal2 = true;
    }
    
    if (hasInternal1 && hasInternal2) return 'Completed';
    if (hasInternal1 || hasInternal2) return 'In Progress';
    return 'Pending';
  }

  double? getAverageMarks(String studentId) {
    final marks = internalMarks[studentId] ?? {};
    final internal1 = marks[1];
    final internal2 = marks[2];
    
    if (internal1 != null && internal2 != null) {
      return (internal1 + internal2) / 2;
    }
    return null;
  }

  MidSession({
    required this.id,
    required this.subjectName,
    required this.branch,
    required this.year,
    required this.section,
    required this.status,
    required this.studentMarks,
    Map<String, Map<int, double>>? internalMarks,
    this.createdAt,
    this.updatedAt,
  }) : this.internalMarks = internalMarks ?? {};

  factory MidSession.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Convert internal marks from Firestore format
    final rawInternalMarks = data['internalMarks'] as Map<String, dynamic>? ?? {};
    final internalMarks = <String, Map<int, double>>{};
    
    rawInternalMarks.forEach((studentId, internals) {
      final internalMap = (internals as Map<String, dynamic>? ?? {});
      internalMarks[studentId] = {};
      internalMap.forEach((intNum, marks) {
        internalMarks[studentId]![int.parse(intNum)] = (marks as num).toDouble();
      });
    });

    return MidSession(
      id: doc.id,
      subjectName: data['subjectName'] ?? '',
      branch: data['branch'] ?? '',
      year: data['year'] ?? '',
      section: data['section'] ?? '',
      status: data['status'] ?? 'Pending',
      studentMarks: (data['studentMarks'] as List<dynamic>?)
          ?.map((mark) => StudentMark.fromMap(mark as Map<String, dynamic>))
          .toList() ??
          [],
      internalMarks: internalMarks,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    // Convert internal marks to Firestore format
    final firestoreInternalMarks = <String, Map<String, dynamic>>{};
    internalMarks.forEach((studentId, internals) {
      firestoreInternalMarks[studentId] = {};
      internals.forEach((intNum, marks) {
        firestoreInternalMarks[studentId]![intNum.toString()] = marks;
      });
    });

    return {
      'subjectName': subjectName,
      'branch': branch,
      'year': year,
      'section': section,
      'status': status,
      'studentMarks': studentMarks.map((mark) => mark.toMap()).toList(),
      'internalMarks': firestoreInternalMarks,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
