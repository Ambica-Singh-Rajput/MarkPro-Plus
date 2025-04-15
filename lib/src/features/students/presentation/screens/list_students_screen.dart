import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class ListStudentsScreen extends StatefulWidget {
  const ListStudentsScreen({super.key});

  @override
  State<ListStudentsScreen> createState() => _ListStudentsScreenState();
}

class _ListStudentsScreenState extends State<ListStudentsScreen> {
  final branches = ['CSE', 'ECE', 'EEE', 'MECH', 'CIVIL'];
  final years = ['1st', '2nd', '3rd', '4th'];
  final sections = ['A', 'B', 'C'];

  String? selectedBranch;
  String? selectedYear;
  String? selectedSection;
  bool isLoading = false;
  List<Map<String, dynamic>> students = [];

  Future<void> loadStudents() async {
    if (selectedBranch == null || selectedYear == null || selectedSection == null) {
      Get.snackbar(
        'Error',
        'Please select Branch, Year and Section',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final docRef = FirebaseFirestore.instance
          .collection('students')
          .doc('${selectedBranch}_${selectedYear}_$selectedSection');

      final doc = await docRef.get();
      
      if (!doc.exists) {
        setState(() {
          students = [];
        });
        return;
      }

      final data = doc.data();
      if (data == null) {
        setState(() {
          students = [];
        });
        return;
      }

      setState(() {
        students = List<Map<String, dynamic>>.from(data['students'] ?? []);
      });
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load students: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteStudent(int index) async {
    try {
      final docRef = FirebaseFirestore.instance
          .collection('students')
          .doc('${selectedBranch}_${selectedYear}_$selectedSection');

      // Remove the student at the specified index
      students.removeAt(index);

      // Update Firestore
      await docRef.update({
        'students': students,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar(
        'Success',
        'Student deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete student: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> deleteAllStudents() async {
    try {
      final docRef = FirebaseFirestore.instance
          .collection('students')
          .doc('${selectedBranch}_${selectedYear}_$selectedSection');

      await docRef.delete();

      setState(() {
        students = [];
      });

      Get.snackbar(
        'Success',
        'All students deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete students: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('List Students'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dropdowns
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedBranch,
                    decoration: const InputDecoration(
                      labelText: 'Branch',
                      border: OutlineInputBorder(),
                    ),
                    items: branches.map((branch) {
                      return DropdownMenuItem(
                        value: branch,
                        child: Text(branch),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedBranch = value;
                        students = [];
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedYear,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(),
                    ),
                    items: years.map((year) {
                      return DropdownMenuItem(
                        value: year,
                        child: Text(year),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedYear = value;
                        students = [];
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedSection,
                    decoration: const InputDecoration(
                      labelText: 'Section',
                      border: OutlineInputBorder(),
                    ),
                    items: sections.map((section) {
                      return DropdownMenuItem(
                        value: section,
                        child: Text(section),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSection = value;
                        students = [];
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Load and Delete All buttons
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: isLoading ? null : loadStudents,
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.refresh),
                  label: Text(isLoading ? 'Loading...' : 'Load Students'),
                ),
                const SizedBox(width: 16),
                if (students.isNotEmpty)
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete All Students'),
                          content: const Text(
                            'Are you sure you want to delete all students in this group? This action cannot be undone.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                deleteAllStudents();
                              },
                              child: const Text(
                                'Delete All',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_forever),
                    label: const Text('Delete All'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),

            // Students List
            Expanded(
              child: students.isEmpty
                  ? Center(
                      child: Text(
                        isLoading
                            ? 'Loading students...'
                            : selectedBranch == null
                                ? 'Select Branch, Year, and Section to view students'
                                : 'No students found',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final student = students[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                student['name']?.substring(0, 1).toUpperCase() ?? '?',
                              ),
                            ),
                            title: Text(student['name'] ?? ''),
                            subtitle: Text(
                              'ID: ${student['studentId']} • Semester: ${student['semester']}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () {
                                    // TODO: Implement edit functionality
                                    Get.snackbar(
                                      'Coming Soon',
                                      'Edit functionality will be available soon!',
                                      snackPosition: SnackPosition.BOTTOM,
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Delete Student'),
                                        content: const Text(
                                          'Are you sure you want to delete this student? This action cannot be undone.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                              deleteStudent(index);
                                            },
                                            child: const Text(
                                              'Delete',
                                              style: TextStyle(color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
