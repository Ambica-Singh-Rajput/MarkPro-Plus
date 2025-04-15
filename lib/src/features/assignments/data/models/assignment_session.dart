import 'package:cloud_firestore/cloud_firestore.dart';
import 'student_mark.dart';

class AssignmentSession {
  final String id;
  final String subjectName;
  final String branch;
  final String year;
  final String section;
  final String status;
  final List<StudentMark> studentMarks;
  final Map<String, Map<int, double>> assignmentMarks; // studentId -> {assignmentNumber -> marks}
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get computedStatus {
    if (studentMarks.isEmpty) return 'Pending';
    
    bool hasAssignment1 = false;
    bool hasAssignment2 = false;
    
    for (var student in studentMarks) {
      final marks = assignmentMarks[student.studentId] ?? {};
      if (marks.containsKey(1)) hasAssignment1 = true;
      if (marks.containsKey(2)) hasAssignment2 = true;
    }
    
    if (hasAssignment1 && hasAssignment2) return 'Completed';
    if (hasAssignment1 || hasAssignment2) return 'In Progress';
    return 'Pending';
  }

  double? getAverageMarks(String studentId) {
    final marks = assignmentMarks[studentId] ?? {};
    final assignment1 = marks[1];
    final assignment2 = marks[2];
    
    if (assignment1 != null && assignment2 != null) {
      return (assignment1 + assignment2) / 2;
    }
    return null;
  }

  AssignmentSession({
    required this.id,
    required this.subjectName,
    required this.branch,
    required this.year,
    required this.section,
    required this.status,
    required this.studentMarks,
    Map<String, Map<int, double>>? assignmentMarks,
    this.createdAt,
    this.updatedAt,
  }) : this.assignmentMarks = assignmentMarks ?? {};

  factory AssignmentSession.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Convert assignment marks from Firestore format
    final rawAssignmentMarks = data['assignmentMarks'] as Map<String, dynamic>? ?? {};
    final assignmentMarks = <String, Map<int, double>>{};
    
    rawAssignmentMarks.forEach((studentId, assignments) {
      final assignmentMap = (assignments as Map<String, dynamic>? ?? {});
      assignmentMarks[studentId] = {};
      assignmentMap.forEach((assignNum, marks) {
        assignmentMarks[studentId]![int.parse(assignNum)] = (marks as num).toDouble();
      });
    });

    return AssignmentSession(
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
      assignmentMarks: assignmentMarks,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    // Convert assignment marks to Firestore format
    final firestoreAssignmentMarks = <String, Map<String, dynamic>>{};
    assignmentMarks.forEach((studentId, assignments) {
      firestoreAssignmentMarks[studentId] = {};
      assignments.forEach((assignNum, marks) {
        firestoreAssignmentMarks[studentId]![assignNum.toString()] = marks;
      });
    });

    return {
      'subjectName': subjectName,
      'branch': branch,
      'year': year,
      'section': section,
      'status': status,
      'studentMarks': studentMarks.map((mark) => mark.toMap()).toList(),
      'assignmentMarks': firestoreAssignmentMarks,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
