import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoadStudentsScreen extends StatefulWidget {
  const LoadStudentsScreen({super.key});

  @override
  State<LoadStudentsScreen> createState() => _LoadStudentsScreenState();
}

class _LoadStudentsScreenState extends State<LoadStudentsScreen> {
  final branches = ['CSE', 'ECE', 'EEE', 'MECH', 'CIVIL'];
  final years = ['1st', '2nd', '3rd', '4th'];
  final sections = ['A', 'B', 'C'];

  String? selectedBranch;
  String? selectedYear;
  String? selectedSection;
  PlatformFile? pickedFile;
  bool isLoading = false;

  Future<void> pickExcelFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null) {
        setState(() {
          pickedFile = result.files.first;
        });
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick file: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> uploadStudents() async {
    if (selectedBranch == null || selectedYear == null || selectedSection == null) {
      Get.snackbar(
        'Error',
        'Please select Branch, Year and Section',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (pickedFile == null) {
      Get.snackbar(
        'Error',
        'Please select an Excel file',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final bytes = pickedFile!.bytes!;
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables[excel.tables.keys.first];

      if (sheet == null) {
        throw 'No sheet found in Excel file';
      }

      // Verify headers
      final headers = sheet.rows[0].map((cell) => cell?.value.toString().trim() ?? '').toList();
      final requiredHeaders = ['studentid', 'Name', 'Branch', 'Year', 'Semester', 'Section', 'Academic_year'];
      
      for (var header in requiredHeaders) {
        if (!headers.contains(header)) {
          throw 'Missing required column: $header';
        }
      }

      // Create document reference
      final docRef = FirebaseFirestore.instance
          .collection('students')
          .doc('${selectedBranch}_${selectedYear}_$selectedSection');

      // Upload data
      await docRef.set({
        'branch': selectedBranch,
        'year': selectedYear,
        'section': selectedSection,
        'students': sheet.rows.skip(1).map((row) {
          final cells = row.map((cell) => cell?.value.toString().trim() ?? '').toList();
          return {
            'studentId': cells[headers.indexOf('studentid')],
            'name': cells[headers.indexOf('Name')],
            'branch': cells[headers.indexOf('Branch')],
            'year': cells[headers.indexOf('Year')],
            'semester': cells[headers.indexOf('Semester')],
            'section': cells[headers.indexOf('Section')],
            'academicYear': cells[headers.indexOf('Academic_year')],
          };
        }).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar(
        'Success',
        'Students uploaded successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      setState(() {
        pickedFile = null;
      });
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to upload students: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Load Students'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dropdowns
            DropdownButtonFormField<String>(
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
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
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
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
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
                });
              },
            ),
            const SizedBox(height: 32),

            // Excel Format Instructions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Excel Format Instructions',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text('Please ensure your Excel file has the following columns in order:'),
                    const SizedBox(height: 8),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• studentid (e.g., 22891A0501)'),
                        Text('• Name'),
                        Text('• Branch'),
                        Text('• Year'),
                        Text('• Semester'),
                        Text('• Section'),
                        Text('• Academic_year (e.g., 2024-25)'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // File Upload
            Center(
              child: Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : pickExcelFile,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Select Excel File'),
                  ),
                  if (pickedFile != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Selected file: ${pickedFile!.name}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: isLoading ? null : uploadStudents,
                      icon: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.cloud_upload),
                      label: Text(isLoading ? 'Uploading...' : 'Upload Students'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
