import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/analytics_result.dart';

class AnalyticsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final RxList<AnalyticsResult> analyticsResults = <AnalyticsResult>[].obs;
  final RxBool isLoading = false.obs;

  Future<void> fetchAnalytics({
    required String branch,
    required String year,
    required String section,
  }) async {
    try {
      isLoading.value = true;
      analyticsResults.clear();

      // First, get the students list
      final studentsDoc = await _firestore
          .collection('students')
          .doc('${branch}_${year}_$section')
          .get();

      if (!studentsDoc.exists) {
        return;
      }

      final data = studentsDoc.data();
      if (data == null || !data.containsKey('students')) {
        return;
      }

      final studentsList = List<Map<String, dynamic>>.from(data['students']);
      Map<String, Map<String, List<double>>> studentData = {};
      
      // Initialize data structure for each student
      for (var student in studentsList) {
        final studentId = student['studentId'];
        studentData[studentId] = {
          'labs': [],
          'mids': [],
          'assignments': []
        };
      }

      // Fetch lab sessions
      final labSnapshot = await _firestore
          .collection('labs')
          .where('branch', isEqualTo: branch)
          .where('year', isEqualTo: year)
          .where('section', isEqualTo: section)
          .get();

      // Process lab marks
      for (var doc in labSnapshot.docs) {
        final data = doc.data();
        final studentMarksList = List<Map<String, dynamic>>.from(data['studentMarks'] ?? []);
        
        for (var studentMark in studentMarksList) {
          final studentId = studentMark['studentId'];
          if (data.containsKey('experimentMarks') && 
              data['experimentMarks'] is Map && 
              data['experimentMarks'][studentId] is Map) {
            final experimentMarks = Map<String, dynamic>.from(data['experimentMarks'][studentId]);
            experimentMarks.forEach((_, mark) {
              if (mark != null && mark is num) {
                studentData[studentId]?['labs']?.add(mark.toDouble());
              }
            });
          }
        }
      }

      // Fetch mid sessions
      final midSnapshot = await _firestore
          .collection('mids')
          .where('branch', isEqualTo: branch)
          .where('year', isEqualTo: year)
          .where('section', isEqualTo: section)
          .get();

      // Process mid marks
      for (var doc in midSnapshot.docs) {
        final data = doc.data();
        final studentMarksList = List<Map<String, dynamic>>.from(data['studentMarks'] ?? []);
        
        for (var studentMark in studentMarksList) {
          final studentId = studentMark['studentId'];
          if (data.containsKey('internalMarks') && 
              data['internalMarks'] is Map && 
              data['internalMarks'][studentId] is Map) {
            final internalMarks = Map<String, dynamic>.from(data['internalMarks'][studentId]);
            internalMarks.forEach((_, mark) {
              if (mark != null && mark is num) {
                studentData[studentId]?['mids']?.add(mark.toDouble());
              }
            });
          }
        }
      }

      // Fetch assignment sessions
      final assignmentSnapshot = await _firestore
          .collection('assignments')
          .where('branch', isEqualTo: branch)
          .where('year', isEqualTo: year)
          .where('section', isEqualTo: section)
          .get();

      // Process assignment marks
      for (var doc in assignmentSnapshot.docs) {
        final data = doc.data();
        final studentMarksList = List<Map<String, dynamic>>.from(data['studentMarks'] ?? []);
        
        for (var studentMark in studentMarksList) {
          final studentId = studentMark['studentId'];
          if (data.containsKey('assignmentMarks') && 
              data['assignmentMarks'] is Map && 
              data['assignmentMarks'][studentId] is Map) {
            final assignmentMarks = Map<String, dynamic>.from(data['assignmentMarks'][studentId]);
            assignmentMarks.forEach((_, mark) {
              if (mark != null && mark is num) {
                studentData[studentId]?['assignments']?.add(mark.toDouble());
              }
            });
          }
        }
      }

      // Create AnalyticsResult objects
      for (var student in studentsList) {
        final studentId = student['studentId'];
        final name = student['name'];
        final assessmentData = studentData[studentId];
        
        if (assessmentData != null) {
          analyticsResults.add(AnalyticsResult(
            studentId: studentId,
            name: name,
            labMarks: assessmentData['labs']!,
            midMarks: assessmentData['mids']!,
            assignmentMarks: assessmentData['assignments']!,
          ));
        }
      }

      // Sort results by student name
      analyticsResults.sort((a, b) => a.name.compareTo(b.name));
    } catch (e) {
      print('Error fetching analytics: $e');
      analyticsResults.clear();
    } finally {
      isLoading.value = false;
    }
  }

  // Get average performance for a specific assessment type
  double getAveragePerformance(String assessmentType) {
    if (analyticsResults.isEmpty) return 0.0;
    
    double sum = 0.0;
    int count = 0;
    
    for (var result in analyticsResults) {
      switch (assessmentType) {
        case 'labs':
          if (result.labMarks.isNotEmpty) {
            sum += result.labMarks.reduce((a, b) => a + b) / result.labMarks.length;
            count++;
          }
          break;
        case 'mids':
          if (result.midMarks.isNotEmpty) {
            sum += result.midMarks.reduce((a, b) => a + b) / result.midMarks.length;
            count++;
          }
          break;
        case 'assignments':
          if (result.assignmentMarks.isNotEmpty) {
            sum += result.assignmentMarks.reduce((a, b) => a + b) / result.assignmentMarks.length;
            count++;
          }
          break;
      }
    }
    
    return count > 0 ? sum / count : 0.0;
  }
}
