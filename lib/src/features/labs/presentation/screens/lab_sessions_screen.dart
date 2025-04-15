import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/controllers/lab_controller.dart';
import '../../data/models/lab_session.dart';

@immutable
class LabSessionsScreen extends StatefulWidget {
  const LabSessionsScreen({super.key});

  @override
  State<LabSessionsScreen> createState() => _LabSessionsScreenState();
}

class _LabSessionsScreenState extends State<LabSessionsScreen> {
  final LabController _labController = Get.find<LabController>();
  final List<String> branches = ['CSE', 'ECE', 'EEE', 'MECH', 'CIVIL'];
  final List<String> years = ['1st', '2nd', '3rd', '4th'];
  final List<String> sections = ['A', 'B', 'C'];

  String? selectedBranch;
  String? selectedYear;
  String? selectedSection;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab Sessions'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed('/create-lab-session');
        },
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Class Selection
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
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Spacer(),
                ElevatedButton(
                  onPressed: selectedBranch != null &&
                          selectedYear != null &&
                          selectedSection != null
                      ? _loadLabSessions
                      : null,
                  child: const Text('Load Lab Sessions'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Lab Sessions List
            Expanded(
              child: Obx(() {
                if (_labController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (selectedBranch == null ||
                    selectedYear == null ||
                    selectedSection == null) {
                  return const Center(
                    child: Text('Select Branch, Year, and Section to view lab sessions'),
                  );
                }

                if (_labController.labSessions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('No lab sessions found'),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            Get.toNamed('/create-lab-session');
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Create Lab Session'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: _labController.labSessions.length,
                  itemBuilder: (context, index) {
                    final session = _labController.labSessions[index];
                    return Card(
                      child: ExpansionTile(
                        title: Text(
                          session.subjectName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Row(
                          children: [
                            Text(
                              '${session.branch} ${session.year} ${session.section}',
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(session.status),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                session.status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${session.experimentCount} Experiments',
                              style: const TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.download),
                              onPressed: () => _exportAllExperiments(session),
                              tooltip: 'Export All Experiments',
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.arrow_forward),
                              onPressed: () => Get.toNamed(
                                '/marks_entry',
                                arguments: {
                                  'labId': session.id,
                                  'experimentCount': session.experimentCount,
                                  'branch': session.branch,
                                  'year': session.year,
                                  'section': session.section,
                                },
                              ),
                              tooltip: 'Enter Marks',
                            ),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Experiments',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    childAspectRatio: 2.5,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 8,
                                  ),
                                  itemCount: session.experimentCount,
                                  itemBuilder: (context, expIndex) {
                                    final expNumber = expIndex + 1;
                                    final status = _getExperimentStatus(session, expNumber);
                                    return Card(
                                      color: _getStatusColor(status).withOpacity(0.1),
                                      child: InkWell(
                                        onTap: () => Get.toNamed(
                                          '/marks_entry',
                                          arguments: {
                                            'labId': session.id,
                                            'experimentCount': session.experimentCount,
                                            'branch': session.branch,
                                            'year': session.year,
                                            'section': session.section,
                                            'selectedExperiment': expNumber,
                                          },
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Experiment $expNumber',
                                                style: const TextStyle(fontWeight: FontWeight.bold),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                status,
                                                style: TextStyle(
                                                  color: _getStatusColor(status),
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadLabSessions() async {
    if (selectedBranch == null || selectedYear == null || selectedSection == null) {
      return;
    }

    await _labController.fetchLabSessions(
      branch: selectedBranch!,
      year: selectedYear!,
      section: selectedSection!,
    );
  }

  Future<void> _exportAllExperiments(LabSession session) async {
    try {
      await _labController.exportAllExperiments(session.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All experiments exported successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to export experiments: $e')),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'in progress':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getExperimentStatus(LabSession session, int experimentNumber) {
    bool hasAnyMarks = false;
    bool allMarksEntered = true;

    session.experimentMarks.forEach((studentId, experiments) {
      if (experiments.containsKey(experimentNumber)) {
        hasAnyMarks = true;
        if (experiments[experimentNumber] == null) {
          allMarksEntered = false;
        }
      } else {
        allMarksEntered = false;
      }
    });

    if (!hasAnyMarks) return 'Pending';
    if (allMarksEntered) return 'Completed';
    return 'In Progress';
  }
}
