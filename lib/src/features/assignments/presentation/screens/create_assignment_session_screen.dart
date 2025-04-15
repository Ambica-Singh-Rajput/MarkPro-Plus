import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../../data/controllers/assignment_controller.dart';
import '../../data/models/student_mark.dart';

@immutable
class CreateAssignmentSessionScreen extends StatefulWidget {
  const CreateAssignmentSessionScreen({super.key});

  @override
  State<CreateAssignmentSessionScreen> createState() => _CreateAssignmentSessionScreenState();
}

class _CreateAssignmentSessionScreenState extends State<CreateAssignmentSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _assignmentController = Get.find<AssignmentController>();
  final subjectNameController = TextEditingController();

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
      final students = await _assignmentController.fetchStudents(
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

  Future<void> _pickExcelFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null) {
        setState(() {
          selectedFile = result.files.first;
        });
      }
    } catch (e) {
      print('Error picking file: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick file: $e')),
        );
      }
    }
  }

  Future<void> _createAssignmentSession() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedBranch == null || selectedYear == null || selectedSection == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select branch, year, and section')),
      );
      return;
    }

    if (existingStudents == null || existingStudents!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students found for selected class')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      String assignmentId;
      if (selectedFile != null) {
        final docRef = await _assignmentController.createAssignmentSessionWithStudentListFromExcel(
          subjectName: subjectNameController.text.trim(),
          branch: selectedBranch!,
          year: selectedYear!,
          section: selectedSection!,
          excelFile: selectedFile!,
        );
        assignmentId = docRef.id;
      } else {
        final docRef = await _assignmentController.createAssignmentSessionWithStudentList(
          subjectName: subjectNameController.text.trim(),
          branch: selectedBranch!,
          year: selectedYear!,
          section: selectedSection!,
          students: existingStudents!,
        );
        assignmentId = docRef.id;
      }

      if (mounted) {
        Get.offNamed('/assignment-marks-entry', arguments: {'assignmentId': assignmentId});
      }
    } catch (e) {
      print('Error creating assignment session: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create assignment session: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Assignment Session'),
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
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : _checkExistingStudents,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Check Students'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : _pickExcelFile,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload Excel'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isCheckingStudents)
                const Center(child: CircularProgressIndicator())
              else if (existingStudents != null) ...[
                Text(
                  'Found ${existingStudents!.length} students',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    itemCount: existingStudents!.length,
                    itemBuilder: (context, index) {
                      final student = existingStudents![index];
                      return ListTile(
                        title: Text(student.name),
                        subtitle: Text(student.studentId),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : _createAssignmentSession,
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(isLoading ? 'Creating...' : 'Create Assignment Session'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
