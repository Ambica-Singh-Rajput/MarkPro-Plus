import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentsController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  
  // Observable variables
  final isLoading = false.obs;
  final error = Rxn<String>();

  // Get students by branch, year, and section
  Future<List<Map<String, dynamic>>> getStudents(
    String branch,
    String year,
    String section,
  ) async {
    try {
      isLoading.value = true;
      error.value = null;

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

      final students = List<Map<String, dynamic>>.from(data['students'] ?? []);
      return students;
    } catch (e) {
      error.value = 'Failed to load students: $e';
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  // Delete students by branch, year, and section
  Future<void> deleteStudents(
    String branch,
    String year,
    String section,
  ) async {
    try {
      isLoading.value = true;
      error.value = null;

      await _firestore
          .collection('students')
          .doc('${branch}_${year}_$section')
          .delete();
    } catch (e) {
      error.value = 'Failed to delete students: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
