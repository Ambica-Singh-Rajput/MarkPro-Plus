import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/controllers/lab_controller.dart';

class MarksEntryScreen extends StatefulWidget {
  final String labId;
  const MarksEntryScreen({super.key, required this.labId});

  @override
  State<MarksEntryScreen> createState() => _MarksEntryScreenState();
}

class _MarksEntryScreenState extends State<MarksEntryScreen> {
  final LabController _labController = Get.find<LabController>();
  late final int experimentCount;
  int selectedExperiment = 1;
  bool isLoading = false;
  bool isDirty = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    experimentCount = args['experimentCount'];
    // Always start with experiment 1
    selectedExperiment = 1;
    _loadLabSession();
  }

  Future<void> _loadLabSession() async {
    setState(() => isLoading = true);
    try {
      await _labController.loadLabSessionById(widget.labId);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _saveMarks({bool showSnackbar = true}) async {
    if (!isDirty) {
      print('No changes to save');
      return;
    }
    
    print('Saving marks for experiment $selectedExperiment');
    setState(() => isLoading = true);
    try {
      await _labController.updateLabSessionMarks(
        labId: widget.labId,
        experimentNumber: selectedExperiment,
      );
      if (showSnackbar) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Marks saved successfully')),
        );
      }
      setState(() => isDirty = false);
      print('Marks saved successfully');
    } catch (e) {
      print('Error saving marks: $e');
      if (showSnackbar) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save marks: $e')),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _exportCurrentExperiment() async {
    setState(() => isLoading = true);
    try {
      await _labController.exportExperimentMarks(
        labId: widget.labId,
        experimentNumber: selectedExperiment,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marks exported successfully')),
      );
    } catch (e) {
      print('Error exporting marks: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to export marks: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enter Marks'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Experiment selection dropdown
                  DropdownButtonFormField<int>(
                    value: selectedExperiment,
                    decoration: const InputDecoration(
                      labelText: 'Select Experiment',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(
                      experimentCount,
                      (index) => DropdownMenuItem(
                        value: index + 1,
                        child: Text('Experiment ${index + 1}'),
                      ),
                    ),
                    onChanged: (value) async {
                      print('Switching from experiment $selectedExperiment to ${value!}');
                      if (isDirty) {
                        print('Changes detected, saving experiment $selectedExperiment');
                        // Save current experiment marks before switching
                        await _saveMarks(showSnackbar: false);
                      }
                      setState(() {
                        selectedExperiment = value;
                        isDirty = false;
                      });
                      // Reload lab session to get fresh marks
                      print('Reloading lab session after experiment switch');
                      await _loadLabSession();
                    },
                  ),
                  const SizedBox(height: 16),
                  // Student list with marks input
                  Expanded(
                    child: Obx(() {
                      final labSession = _labController.currentLabSession.value;
                      if (labSession == null) {
                        return const Center(
                          child: Text('No lab session found'),
                        );
                      }

                      if (labSession.studentMarks.isEmpty) {
                        return const Center(
                          child: Text('No students found. Please add students from the lab session screen.'),
                        );
                      }

                      return SingleChildScrollView(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Table(
                              columnWidths: const {
                                0: FlexColumnWidth(2), // Student ID
                                1: FlexColumnWidth(3), // Name
                                2: FlexColumnWidth(2), // Marks
                              },
                              border: TableBorder.all(
                                color: Colors.grey.shade300,
                                width: 1,
                              ),
                              children: [
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primaryContainer,
                                  ),
                                  children: [
                                    TableCell(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          'Student ID',
                                          style: Theme.of(context).textTheme.titleSmall,
                                        ),
                                      ),
                                    ),
                                    TableCell(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          'Name',
                                          style: Theme.of(context).textTheme.titleSmall,
                                        ),
                                      ),
                                    ),
                                    TableCell(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          'Marks',
                                          style: Theme.of(context).textTheme.titleSmall,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                ...labSession.studentMarks.map((student) {
                                  return TableRow(
                                    children: [
                                      TableCell(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Text(student.studentId),
                                        ),
                                      ),
                                      TableCell(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Text(student.name),
                                        ),
                                      ),
                                      TableCell(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: TextFormField(
                                            controller: TextEditingController(
                                              text: _labController
                                                  .studentMarks[student.studentId]?[selectedExperiment]
                                                  ?.toString()
                                            ),
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                              border: OutlineInputBorder(),
                                              contentPadding: EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                            ),
                                            onChanged: (value) {
                                              print('Marks changed for student ${student.studentId} in experiment $selectedExperiment: $value');
                                              final marks = value.isEmpty ? null : double.tryParse(value);
                                              _labController.updateStudentMark(
                                                studentId: student.studentId,
                                                experimentNumber: selectedExperiment,
                                                marks: marks,
                                              );
                                              setState(() => isDirty = true);
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  // Save and export buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isLoading || !isDirty ? null : () => _saveMarks(),
                          child: Text(isDirty ? 'Save Marks*' : 'Save Marks'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: isLoading ? null : () => _exportCurrentExperiment(),
                        icon: const Icon(Icons.download),
                        label: const Text('Export'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
