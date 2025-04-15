import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../../data/controllers/lab_controller.dart';
import '../../data/models/student_mark.dart';

@immutable
class CreateLabSessionScreen extends StatefulWidget {
  const CreateLabSessionScreen({super.key});

  @override
  State<CreateLabSessionScreen> createState() => _CreateLabSessionScreenState();
}

class _CreateLabSessionScreenState extends State<CreateLabSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labController = Get.find<LabController>();
  final subjectNameController = TextEditingController();
  final experimentCountController = TextEditingController();

  String? selectedBranch;
  String? selectedYear;
  String? selectedSection;
  bool isLoading = false;
  bool isCheckingStudents = false;
  List<StudentMark>? existingStudents;
  PlatformFile? selectedFile;

  final branches = ['CSE', 'ECE', 'EEE', 'MECH', 'CIVIL'];
  final years = ['1st', '2nd', '3rd', '4th'];
  final sections = ['A', 'B', 'C'];

  @override
  void dispose() {
    subjectNameController.dispose();
    experimentCountController.dispose();
    super.dispose();
  }

  Future<void> _checkExistingStudents() async {
    if (selectedBranch == null || selectedYear == null || selectedSection == null) {
      return;
    }

    setState(() {
      isCheckingStudents = true;
      existingStudents = null;
    });

    try {
      final students = await _labController.fetchStudents(
        branch: selectedBranch!,
        year: selectedYear!,
        section: selectedSection!,
      );

      setState(() {
        existingStudents = students;
      });
    } catch (e) {
      print('Error checking existing students: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to check existing students: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isCheckingStudents = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Lab Session'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: subjectNameController,
                decoration: const InputDecoration(
                  labelText: 'Subject Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter subject name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: experimentCountController,
                decoration: const InputDecoration(
                  labelText: 'Number of Experiments',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter number of experiments';
                  }
                  if (int.tryParse(value) == null || int.parse(value) < 1) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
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
                      validator: (value) {
                        if (value == null) {
                          return 'Please select branch';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          selectedBranch = value;
                          existingStudents = null;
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
                      validator: (value) {
                        if (value == null) {
                          return 'Please select year';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          selectedYear = value;
                          existingStudents = null;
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
                      validator: (value) {
                        if (value == null) {
                          return 'Please select section';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          selectedSection = value;
                          existingStudents = null;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: (selectedBranch != null && 
                          selectedYear != null && 
                          selectedSection != null && 
                          !isCheckingStudents) 
                    ? _checkExistingStudents 
                    : null,
                icon: const Icon(Icons.people),
                label: const Text('Load Student List'),
              ),
              const SizedBox(height: 16),
              if (isCheckingStudents)
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 8),
                      Text('Loading student list...'),
                    ],
                  ),
                )
              else if (existingStudents != null)
                if (existingStudents!.isEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No existing students found. Please upload student list.',
                        style: TextStyle(color: Colors.orange),
                      ),
                      const SizedBox(height: 16),
                      _buildStudentListUpload(),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${existingStudents!.length} students found in the system',
                        style: const TextStyle(color: Colors.green),
                      ),
                      const SizedBox(height: 8),
                      const Text('You can use existing students or upload new list:'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _createLabSession(useExisting: true),
                              icon: const Icon(Icons.people),
                              label: const Text('Use Existing Students'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStudentListUpload(),
                          ),
                        ],
                      ),
                    ],
                  )
              else
                _buildStudentListUpload(),
              const SizedBox(height: 24),
              if (!isCheckingStudents && (existingStudents == null || existingStudents!.isEmpty))
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: selectedFile == null || isLoading
                        ? null
                        : () => _createLabSession(useExisting: false),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Create Lab Session'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentListUpload() {
    return Row(
      children: [
        Expanded(
          child: Text(
            selectedFile?.name ?? 'No file selected',
            style: TextStyle(
              color: selectedFile == null ? Colors.red : null,
            ),
          ),
        ),
        const SizedBox(width: 16),
        OutlinedButton.icon(
          onPressed: isLoading ? null : _uploadStudentList,
          icon: const Icon(Icons.upload_file),
          label: const Text('Upload Excel File'),
        ),
      ],
    );
  }

  Future<void> _createLabSession({required bool useExisting}) async {
    if (!_formKey.currentState!.validate()) return;
    if (!useExisting && selectedFile == null) return;

    setState(() => isLoading = true);

    try {
      if (useExisting) {
        // Create lab session with existing students
        await _labController.createLabSessionWithStudentList(
          subjectName: subjectNameController.text,
          experimentCount: int.parse(experimentCountController.text),
          branch: selectedBranch!,
          year: selectedYear!,
          section: selectedSection!,
          students: existingStudents!,
        );
      } else {
        // Create lab session with uploaded Excel file
        await _labController.createLabSessionWithStudentListFromExcel(
          subjectName: subjectNameController.text,
          experimentCount: int.parse(experimentCountController.text),
          branch: selectedBranch!,
          year: selectedYear!,
          section: selectedSection!,
          excelFile: selectedFile!,
        );
      }

      Get.offNamed('/marks_entry', arguments: {
        'labId': _labController.labSessions.first.id,
        'experimentCount': int.parse(experimentCountController.text),
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create lab session: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _uploadStudentList() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );

    if (result == null || result.files.isEmpty) return;

    setState(() {
      selectedFile = result.files.first;
      existingStudents = null; // Clear existing students when new file is selected
    });
  }
}
