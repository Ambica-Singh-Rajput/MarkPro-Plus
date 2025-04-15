import 'package:cloud_firestore/cloud_firestore.dart';
import 'student_mark.dart';

class LabSession {
  final String id;
  final String subjectName;
  final int experimentCount;
  final String branch;
  final String year;
  final String section;
  final String status;
  final List<StudentMark> studentMarks;
  final Map<String, Map<int, double>> experimentMarks; // studentId -> {experimentNumber -> marks}
  final DateTime? createdAt;
  final DateTime? updatedAt;

  LabSession({
    required this.id,
    required this.subjectName,
    required this.experimentCount,
    required this.branch,
    required this.year,
    required this.section,
    required this.status,
    required this.studentMarks,
    Map<String, Map<int, double>>? experimentMarks,
    this.createdAt,
    this.updatedAt,
  }) : this.experimentMarks = experimentMarks ?? {};

  factory LabSession.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Convert experiment marks from Firestore format
    final rawExperimentMarks = data['experimentMarks'] as Map<String, dynamic>? ?? {};
    final experimentMarks = <String, Map<int, double>>{};
    
    rawExperimentMarks.forEach((studentId, experiments) {
      final experimentMap = (experiments as Map<String, dynamic>? ?? {});
      experimentMarks[studentId] = {};
      experimentMap.forEach((expNum, marks) {
        experimentMarks[studentId]![int.parse(expNum)] = (marks as num).toDouble();
      });
    });

    return LabSession(
      id: doc.id,
      subjectName: data['subjectName'] ?? '',
      experimentCount: data['experimentCount'] ?? 0,
      branch: data['branch'] ?? '',
      year: data['year'] ?? '',
      section: data['section'] ?? '',
      status: data['status'] ?? 'Pending',
      studentMarks: (data['studentMarks'] as List<dynamic>?)
          ?.map((mark) => StudentMark.fromMap(mark as Map<String, dynamic>))
          .toList() ??
          [],
      experimentMarks: experimentMarks,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    // Convert experiment marks to Firestore format
    final firestoreExperimentMarks = <String, Map<String, dynamic>>{};
    experimentMarks.forEach((studentId, experiments) {
      firestoreExperimentMarks[studentId] = {};
      experiments.forEach((expNum, marks) {
        firestoreExperimentMarks[studentId]![expNum.toString()] = marks;
      });
    });

    return {
      'subjectName': subjectName,
      'experimentCount': experimentCount,
      'branch': branch,
      'year': year,
      'section': section,
      'status': status,
      'studentMarks': studentMarks.map((mark) => mark.toMap()).toList(),
      'experimentMarks': firestoreExperimentMarks,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
