import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:html' as html;
import '../models/mid_session.dart';
import '../models/student_mark.dart';

class MidController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final midSessions = <MidSession>[].obs;
  final isLoading = false.obs;
  final currentMidSession = Rx<MidSession?>(null);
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

  Future<DocumentReference> createMidSessionWithStudentList({
    required String subjectName,
    required String branch,
    required String year,
    required String section,
    required List<StudentMark> students,
  }) async {
    isLoading.value = true;

    try {
      final docRef = await _firestore.collection('mids').add({
        'subjectName': subjectName,
        'branch': branch,
        'year': year,
        'section': section,
        'status': 'Pending',
        'studentMarks': students.map((s) => s.toMap()).toList(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      await fetchMidSessions(branch: branch, year: year, section: section);
      await loadMidSessionById(docRef.id);
      return docRef;
    } catch (e) {
      print('Error creating mid session: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<DocumentReference> createMidSessionWithStudentListFromExcel({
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

      return await createMidSessionWithStudentList(
        subjectName: subjectName,
        branch: branch,
        year: year,
        section: section,
        students: students,
      );
    } catch (e) {
      print('Error creating mid session: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMidSessions({
    required String branch,
    required String year,
    required String section,
  }) async {
    isLoading.value = true;

    try {
      final querySnapshot = await _firestore
          .collection('mids')
          .where('branch', isEqualTo: branch)
          .where('year', isEqualTo: year)
          .where('section', isEqualTo: section)
          .orderBy('createdAt', descending: true)
          .get();

      midSessions.value = querySnapshot.docs
          .map((doc) => MidSession.fromFirestore(doc))
          .toList();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMidSessionById(String midId) async {
    isLoading.value = true;
    try {
      final docSnapshot = await _firestore.collection('mids').doc(midId).get();
      if (docSnapshot.exists) {
        currentMidSession.value = MidSession.fromFirestore(docSnapshot);
        studentMarks.clear();
        currentMidSession.value!.internalMarks.forEach((studentId, internals) {
          studentMarks[studentId] = Map<int, double>.from(internals);
        });
      }
    } finally {
      isLoading.value = false;
    }
  }

  void updateStudentMark({
    required String studentId,
    required int internalNumber,
    required double? marks,
  }) {
    if (marks == null) return;
    studentMarks.update(
      studentId,
      (internals) {
        internals[internalNumber] = marks;
        return internals;
      },
      ifAbsent: () => {internalNumber: marks},
    );
  }

  Future<void> updateMidSessionMarks({
    required String midId,
    required int internalNumber,
  }) async {
    isLoading.value = true;
    try {
      final midSession = currentMidSession.value;
      if (midSession == null) return;

      final firestoreInternalMarks = <String, Map<String, dynamic>>{};
      studentMarks.forEach((studentId, internals) {
        firestoreInternalMarks[studentId] = {};
        internals.forEach((intNum, marks) {
          firestoreInternalMarks[studentId]![intNum.toString()] = marks;
        });
      });

      await _firestore.collection('mids').doc(midId).update({
        'internalMarks': firestoreInternalMarks,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await loadMidSessionById(midId);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteMidSession(String midId) async {
    isLoading.value = true;

    try {
      final docRef = _firestore.collection('mids').doc(midId);
      final doc = await docRef.get();
      final data = doc.data()!;

      await docRef.delete();

      await fetchMidSessions(
        branch: data['branch'],
        year: data['year'],
        section: data['section'],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportInternalMarks({
    required String midId,
    required int internalNumber,
  }) async {
    try {
      final session = currentMidSession.value;
      if (session == null) return;

      final excel = Excel.createExcel();
      final sheet = excel.sheets[excel.getDefaultSheet()];
      if (sheet == null) return;

      // Add headers
      sheet.appendRow([
        TextCellValue('Student ID'),
        TextCellValue('Name'),
        TextCellValue('Internal $internalNumber'),
      ]);

      // Add student data
      for (final student in session.studentMarks) {
        final marks = session.internalMarks[student.studentId]?[internalNumber];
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
        ..download = '${session.subjectName}_Internal${internalNumber}_${session.branch}_${session.year}_${session.section}.xlsx';
      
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
