import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:html' as html;
import '../models/lab_session.dart';
import '../models/student_mark.dart';

class LabController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final labSessions = <LabSession>[].obs;
  final isLoading = false.obs;
  final currentLabSession = Rx<LabSession?>(null);
  final studentMarks = <String, Map<int, double>>{}.obs;

  Future<List<StudentMark>> fetchStudents({
    required String branch,
    required String year,
    required String section,
  }) async {
    try {
      // Get the document with ID like "CSE_3rd_A"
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

      // Get the students array from the document
      final studentsList = List<Map<String, dynamic>>.from(data['students'] ?? []);
      
      // Convert each student map to StudentMark object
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

  Future<void> createLabSessionWithStudentList({
    required String subjectName,
    required int experimentCount,
    required String branch,
    required String year,
    required String section,
    required List<StudentMark> students,
  }) async {
    isLoading.value = true;

    try {
      // Create lab session with student list
      final docRef = await _firestore.collection('labs').add({
        'subjectName': subjectName,
        'experimentCount': experimentCount,
        'branch': branch,
        'year': year,
        'section': section,
        'status': 'Pending',
        'studentMarks': students.map((s) => s.toMap()).toList(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Fetch the created lab session
      await fetchLabSessions(branch: branch, year: year, section: section);
      await loadLabSessionById(docRef.id);
    } catch (e) {
      print('Error creating lab session: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createLabSessionWithStudentListFromExcel({
    required String subjectName,
    required int experimentCount,
    required String branch,
    required String year,
    required String section,
    required PlatformFile excelFile,
  }) async {
    isLoading.value = true;

    try {
      // Read Excel file
      final bytes = excelFile.bytes;
      if (bytes == null) throw Exception('Failed to read Excel file');

      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables[excel.tables.keys.first];
      if (sheet == null) throw Exception('No sheet found in Excel file');

      // Extract student data (assuming columns: ID, Name)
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

      await createLabSessionWithStudentList(
        subjectName: subjectName,
        experimentCount: experimentCount,
        branch: branch,
        year: year,
        section: section,
        students: students,
      );
    } catch (e) {
      print('Error creating lab session: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchLabSessions({
    required String branch,
    required String year,
    required String section,
  }) async {
    isLoading.value = true;

    try {
      final querySnapshot = await _firestore
          .collection('labs')
          .where('branch', isEqualTo: branch)
          .where('year', isEqualTo: year)
          .where('section', isEqualTo: section)
          .orderBy('createdAt', descending: true)
          .get();

      labSessions.value = querySnapshot.docs
          .map((doc) => LabSession.fromFirestore(doc))
          .toList();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadLabSessionById(String labId) async {
    try {
      final doc = await _firestore.collection('labs').doc(labId).get();
      if (!doc.exists) return;

      final session = LabSession.fromFirestore(doc);
      currentLabSession.value = session;

      // Update student marks map
      studentMarks.clear();
      session.experimentMarks.forEach((studentId, experiments) {
        studentMarks[studentId] = experiments;
      });

      // Initialize empty maps for students without marks
      for (var student in session.studentMarks) {
        if (!studentMarks.containsKey(student.studentId)) {
          studentMarks[student.studentId] = {};
        }
      }

      print('Loaded marks for student ${session.studentMarks.first.studentId}: ${studentMarks[session.studentMarks.first.studentId]}');
    } catch (e) {
      print('Error loading lab session: $e');
    }
  }

  void updateStudentMark({
    required String studentId,
    required int experimentNumber,
    required double? marks,
  }) {
    if (marks == null) return;
    print('Updating marks for student $studentId, experiment $experimentNumber: $marks');
    studentMarks.update(
      studentId,
      (experiments) {
        experiments[experimentNumber] = marks;
        print('Updated existing experiments map: $experiments');
        return experiments;
      },
      ifAbsent: () {
        print('Creating new experiments map for student $studentId');
        return {experimentNumber: marks};
      },
    );
  }

  Future<void> updateLabSessionMarks({
    required String labId,
    required int experimentNumber,
  }) async {
    isLoading.value = true;
    try {
      final labSession = currentLabSession.value;
      if (labSession == null) return;

      print('Current student marks before saving: $studentMarks');

      // Convert studentMarks to Firestore format
      final firestoreExperimentMarks = <String, Map<String, dynamic>>{};
      studentMarks.forEach((studentId, experiments) {
        firestoreExperimentMarks[studentId] = {};
        experiments.forEach((expNum, marks) {
          firestoreExperimentMarks[studentId]![expNum.toString()] = marks;
        });
      });

      print('Saving to Firestore: $firestoreExperimentMarks');

      // Update lab session in Firestore
      await _firestore.collection('labs').doc(labId).update({
        'experimentMarks': firestoreExperimentMarks,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Refresh the lab session
      await loadLabSessionById(labId);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStudentMarks({
    required String labId,
    required List<StudentMark> updatedMarks,
  }) async {
    isLoading.value = true;

    try {
      final docRef = _firestore.collection('labs').doc(labId);
      
      // Convert StudentMark objects to map for Firestore
      final marksData = updatedMarks.map((mark) => {
        'studentId': mark.studentId,
        'name': mark.name,
        'marks': mark.marks,
      }).toList();

      // Update status based on marks completion
      final allMarksEntered = updatedMarks.every((mark) => mark.marks != null);
      
      await docRef.update({
        'studentMarks': marksData,
        'status': allMarksEntered ? 'Completed' : 'Pending',
      });

      // Refresh lab sessions
      final doc = await docRef.get();
      final data = doc.data()!;
      await fetchLabSessions(
        branch: data['branch'],
        year: data['year'],
        section: data['section'],
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteLabSession(String labId) async {
    isLoading.value = true;

    try {
      final docRef = _firestore.collection('labs').doc(labId);
      final doc = await docRef.get();
      final data = doc.data()!;

      await docRef.delete();

      await fetchLabSessions(
        branch: data['branch'],
        year: data['year'],
        section: data['section'],
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Export single experiment marks
  Future<void> exportExperimentMarks({
    required String labId,
    required int experimentNumber,
  }) async {
    // Load lab session if not already loaded
    if (currentLabSession.value?.id != labId) {
      await loadLabSessionById(labId);
    }

    final labSession = currentLabSession.value;
    if (labSession == null) return;

    // Create a new Excel workbook
    final excel = Excel.createExcel();
    final sheet = excel['Experiment $experimentNumber'];
    
    // Add headers
    sheet.appendRow([
      TextCellValue('Student ID'),
      TextCellValue('Student Name'),
      TextCellValue('Marks'),
      TextCellValue('Status'),
    ]);

    // Add data
    for (var student in labSession.studentMarks) {
      final marks = labSession.experimentMarks[student.studentId]?[experimentNumber];
      final status = marks != null ? 'Completed' : 'Pending';
      
      sheet.appendRow([
        TextCellValue(student.studentId),
        TextCellValue(student.name),
        TextCellValue(marks?.toString() ?? '-'),
        TextCellValue(status),
      ]);
    }

    // Add metadata
    sheet.appendRow([]);
    sheet.appendRow([TextCellValue('Lab Details')]);
    sheet.appendRow([TextCellValue('Subject'), TextCellValue(labSession.subjectName)]);
    sheet.appendRow([TextCellValue('Branch'), TextCellValue(labSession.branch)]);
    sheet.appendRow([TextCellValue('Year'), TextCellValue(labSession.year)]);
    sheet.appendRow([TextCellValue('Section'), TextCellValue(labSession.section)]);
    sheet.appendRow([TextCellValue('Experiment'), TextCellValue(experimentNumber.toString())]);
    sheet.appendRow([TextCellValue('Generated On'), TextCellValue(DateTime.now().toString())]);

    // Save and download
    final bytes = excel.encode();
    if (bytes != null) {
      final blob = html.Blob([bytes], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final fileName = '${labSession.subjectName}_${labSession.branch}_${labSession.year}_${labSession.section}_Experiment${experimentNumber}_Marks.xlsx';
      final anchor = html.AnchorElement()
        ..href = url
        ..download = fileName
        ..style.display = 'none';
      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();
      html.Url.revokeObjectUrl(url);
    }
  }

  // Export all experiments for a lab session
  Future<void> exportAllExperiments(String labId) async {
    // Load lab session if not already loaded
    if (currentLabSession.value?.id != labId) {
      await loadLabSessionById(labId);
    }

    final labSession = currentLabSession.value;
    if (labSession == null) return;

    // Create a new Excel workbook
    final excel = Excel.createExcel();

    // Create summary sheet
    final summarySheet = excel['Summary'];
    summarySheet.appendRow([
      TextCellValue('Lab Session Details'),
    ]);
    summarySheet.appendRow([TextCellValue('Subject'), TextCellValue(labSession.subjectName)]);
    summarySheet.appendRow([TextCellValue('Branch'), TextCellValue(labSession.branch)]);
    summarySheet.appendRow([TextCellValue('Year'), TextCellValue(labSession.year)]);
    summarySheet.appendRow([TextCellValue('Section'), TextCellValue(labSession.section)]);
    summarySheet.appendRow([TextCellValue('Total Experiments'), TextCellValue(labSession.experimentCount.toString())]);
    summarySheet.appendRow([TextCellValue('Generated On'), TextCellValue(DateTime.now().toString())]);
    summarySheet.appendRow([]);

    // Add completion summary
    summarySheet.appendRow([TextCellValue('Experiment Completion Status')]);
    summarySheet.appendRow([TextCellValue('Experiment'), TextCellValue('Completed Students'), TextCellValue('Pending Students')]);
    
    // Create sheets for each experiment
    for (var expNum = 1; expNum <= labSession.experimentCount; expNum++) {
      final sheet = excel['Experiment $expNum'];
      
      // Add headers
      sheet.appendRow([
        TextCellValue('Student ID'),
        TextCellValue('Student Name'),
        TextCellValue('Marks'),
        TextCellValue('Status'),
      ]);

      var completedCount = 0;
      var pendingCount = 0;

      // Add data
      for (var student in labSession.studentMarks) {
        final marks = labSession.experimentMarks[student.studentId]?[expNum];
        final status = marks != null ? 'Completed' : 'Pending';
        
        if (marks != null) {
          completedCount++;
        } else {
          pendingCount++;
        }

        sheet.appendRow([
          TextCellValue(student.studentId),
          TextCellValue(student.name),
          TextCellValue(marks?.toString() ?? '-'),
          TextCellValue(status),
        ]);
      }

      // Add to summary
      summarySheet.appendRow([
        TextCellValue('Experiment $expNum'),
        TextCellValue(completedCount.toString()),
        TextCellValue(pendingCount.toString()),
      ]);
    }

    // Save and download
    final bytes = excel.encode();
    if (bytes != null) {
      final blob = html.Blob([bytes], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final fileName = '${labSession.subjectName}_${labSession.branch}_${labSession.year}_${labSession.section}_All_Experiments.xlsx';
      final anchor = html.AnchorElement()
        ..href = url
        ..download = fileName
        ..style.display = 'none';
      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();
      html.Url.revokeObjectUrl(url);
    }
  }

  Future<void> exportMarksToExcel(LabSession session) async {
    await exportAllExperiments(session.id);
  }
}
