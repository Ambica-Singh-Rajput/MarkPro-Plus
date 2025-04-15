import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:html' as html;
import '../models/assignment_session.dart';
import '../models/student_mark.dart';

class AssignmentController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final assignmentSessions = <AssignmentSession>[].obs;
  final isLoading = false.obs;
  final currentAssignmentSession = Rx<AssignmentSession?>(null);
  final studentMarks = <String, Map<int, double>>{}.obs;

  Future<List<StudentMark>> fetchStudents({
    required String branch,
    required String year,
    required String section,
  }) async {
    try {
      final docRef = _firestore
          .collection('students')
          .doc('${branch}_${year}_$section');

      final doc = await docRef.get();
      
      if (!doc.exists) {
        return [];
      }

      final data = doc.data();
      if (data == null) {
        return [];
      }

      final studentsList = List<Map<String, dynamic>>.from(data['students'] ?? []);
      
      return studentsList.map((student) => StudentMark(
        studentId: student['studentId'] ?? '',
        name: student['name'] ?? '',
        marks: null,
      )).toList();
    } catch (e) {
      print('Error fetching students: $e');
      return [];
    }
  }

  Future<DocumentReference> createAssignmentSessionWithStudentList({
    required String subjectName,
    required String branch,
    required String year,
    required String section,
    required List<StudentMark> students,
  }) async {
    isLoading.value = true;

    try {
      final docRef = await _firestore.collection('assignments').add({
        'subjectName': subjectName,
        'branch': branch,
        'year': year,
        'section': section,
        'status': 'Pending',
        'studentMarks': students.map((s) => s.toMap()).toList(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      await fetchAssignmentSessions(branch: branch, year: year, section: section);
      await loadAssignmentSessionById(docRef.id);
      return docRef;
    } catch (e) {
      print('Error creating assignment session: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<DocumentReference> createAssignmentSessionWithStudentListFromExcel({
    required String subjectName,
    required String branch,
    required String year,
    required String section,
    required PlatformFile excelFile,
  }) async {
    isLoading.value = true;

    try {
      final bytes = excelFile.bytes;
      if (bytes == null) throw Exception('Failed to read Excel file');

      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables[excel.tables.keys.first];
      if (sheet == null) throw Exception('No sheet found in Excel file');

      final students = <StudentMark>[];
      for (var row = 1; row < sheet.maxRows; row++) {
        final studentId = sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
            .value
            ?.toString();
        final name = sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
            .value
            ?.toString();

        if (studentId != null && name != null) {
          students.add(StudentMark(
            studentId: studentId,
            name: name,
            marks: null,
          ));
        }
      }

      if (students.isEmpty) {
        throw Exception('No students found in Excel file');
      }

      return await createAssignmentSessionWithStudentList(
        subjectName: subjectName,
        branch: branch,
        year: year,
        section: section,
        students: students,
      );
    } catch (e) {
      print('Error creating assignment session: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAssignmentSessions({
    required String branch,
    required String year,
    required String section,
  }) async {
    isLoading.value = true;

    try {
      final querySnapshot = await _firestore
          .collection('assignments')
          .where('branch', isEqualTo: branch)
          .where('year', isEqualTo: year)
          .where('section', isEqualTo: section)
          .orderBy('createdAt', descending: true)
          .get();

      assignmentSessions.value = querySnapshot.docs
          .map((doc) => AssignmentSession.fromFirestore(doc))
          .toList();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadAssignmentSessionById(String assignmentId) async {
    isLoading.value = true;
    try {
      final docSnapshot = await _firestore.collection('assignments').doc(assignmentId).get();
      if (docSnapshot.exists) {
        currentAssignmentSession.value = AssignmentSession.fromFirestore(docSnapshot);
        studentMarks.clear();
        currentAssignmentSession.value!.assignmentMarks.forEach((studentId, assignments) {
          studentMarks[studentId] = Map<int, double>.from(assignments);
        });
      }
    } finally {
      isLoading.value = false;
    }
  }

  void updateStudentMark({
    required String studentId,
    required int assignmentNumber,
    required double? marks,
  }) {
    if (marks == null) return;
    studentMarks.update(
      studentId,
      (assignments) {
        assignments[assignmentNumber] = marks;
        return assignments;
      },
      ifAbsent: () => {assignmentNumber: marks},
    );
  }

  Future<void> updateAssignmentSessionMarks({
    required String assignmentId,
    required int assignmentNumber,
  }) async {
    isLoading.value = true;
    try {
      final assignmentSession = currentAssignmentSession.value;
      if (assignmentSession == null) return;

      final firestoreAssignmentMarks = <String, Map<String, dynamic>>{};
      studentMarks.forEach((studentId, assignments) {
        firestoreAssignmentMarks[studentId] = {};
        assignments.forEach((assignNum, marks) {
          firestoreAssignmentMarks[studentId]![assignNum.toString()] = marks;
        });
      });

      await _firestore.collection('assignments').doc(assignmentId).update({
        'assignmentMarks': firestoreAssignmentMarks,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await loadAssignmentSessionById(assignmentId);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteAssignmentSession(String assignmentId) async {
    isLoading.value = true;

    try {
      final docRef = _firestore.collection('assignments').doc(assignmentId);
      final doc = await docRef.get();
      final data = doc.data()!;

      await docRef.delete();

      await fetchAssignmentSessions(
        branch: data['branch'],
        year: data['year'],
        section: data['section'],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportAssignmentMarks({
    required String assignmentId,
    required int assignmentNumber,
  }) async {
    try {
      final session = currentAssignmentSession.value;
      if (session == null) return;

      final excel = Excel.createExcel();
      final sheet = excel.sheets[excel.getDefaultSheet()];
      if (sheet == null) return;

      // Add headers
      sheet.appendRow([
        TextCellValue('Student ID'),
        TextCellValue('Name'),
        TextCellValue('Assignment $assignmentNumber'),
      ]);

      // Add student data
      for (final student in session.studentMarks) {
        final marks = session.assignmentMarks[student.studentId]?[assignmentNumber];
        sheet.appendRow([
          TextCellValue(student.studentId),
          TextCellValue(student.name),
          TextCellValue(marks?.toString() ?? '-'),
        ]);
      }

      final excelBytes = excel.encode();
      if (excelBytes == null) return;

      final blob = html.Blob([excelBytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = url
        ..style.display = 'none'
        ..download = '${session.subjectName}_Assignment${assignmentNumber}_${session.branch}_${session.year}_${session.section}.xlsx';
      
      html.document.body?.children.add(anchor);
      anchor.click();
      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);
    } catch (e) {
      print('Error exporting marks: $e');
      rethrow;
    }
  }
}
