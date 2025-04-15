import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/controllers/mid_controller.dart';
import '../../data/models/mid_session.dart';
import 'create_mid_session_screen.dart';

class MidSessionsScreen extends StatefulWidget {
  const MidSessionsScreen({super.key});

  @override
  State<MidSessionsScreen> createState() => _MidSessionsScreenState();
}

class _MidSessionsScreenState extends State<MidSessionsScreen> {
  Widget _buildInternalCard({
    required MidSession session,
    required int internalNumber,
  }) {
    bool hasMarks = false;
    for (var student in session.studentMarks) {
      if (session.internalMarks[student.studentId]?[internalNumber] != null) {
        hasMarks = true;
        break;
      }
    }

    return Card(
      color: hasMarks
          ? Colors.green.withOpacity(0.1)
          : Colors.grey.withOpacity(0.1),
      child: InkWell(
        onTap: () => Get.toNamed(
          '/mid-marks-entry',
          arguments: {
            'midId': session.id,
            'internalNumber': internalNumber,
          },
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Internal $internalNumber',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hasMarks ? 'Completed' : 'Pending',
                style: TextStyle(
                  color: hasMarks ? Colors.green : Colors.grey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'In Progress':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _showFinalResults(MidSession session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Final Results - ${session.subjectName}'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Table(
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(3),
                    2: FlexColumnWidth(2),
                  },
                  border: TableBorder.all(),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                      ),
                      children: [
                        _tableHeader('Student ID'),
                        _tableHeader('Name'),
                        _tableHeader('Average'),
                      ],
                    ),
                    ...session.studentMarks.map((student) {
                      final average = session.getAverageMarks(student.studentId);
                      return TableRow(
                        children: [
                          _tableCell(student.studentId),
                          _tableCell(student.name),
                          _tableCell(average?.toStringAsFixed(2) ?? '-'),
                        ],
                      );
                    }).toList(),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _tableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _tableCell(String text) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(text),
    );
  }
  final _midController = Get.put(MidController());
  String? selectedBranch;
  String? selectedYear;
  String? selectedSection;

  final branches = ['CSE', 'ECE', 'EEE', 'MECH', 'CIVIL'];
  final years = ['1st', '2nd', '3rd', '4th'];
  final sections = ['A', 'B', 'C'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mid Sessions'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/create-mid-session'),
        icon: const Icon(Icons.add),
        label: const Text('Add Subject'),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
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
                        _fetchMidSessions();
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
                        _fetchMidSessions();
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
                        _fetchMidSessions();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (_midController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final sessions = _midController.midSessions;
              if (sessions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.note_alt_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No mid sessions found',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                      if (selectedBranch != null &&
                          selectedYear != null &&
                          selectedSection != null) ...[
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CreateMidSessionScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Create New Session'),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  return Card(
                    child: ExpansionTile(
                      title: Text(
                        session.subjectName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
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
                              color: _getStatusColor(session.computedStatus),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              session.computedStatus,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (session.computedStatus == 'Completed')
                            IconButton(
                              icon: const Icon(Icons.assessment),
                              onPressed: () => _showFinalResults(session),
                              tooltip: 'View Final Results',
                            ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Session'),
                                  content: const Text(
                                    'Are you sure you want to delete this session?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                        _midController.deleteMidSession(session.id);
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
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Internals',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 16),
                              GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 2,
                                childAspectRatio: 2.5,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                children: [
                                  _buildInternalCard(
                                    session: session,
                                    internalNumber: 1,
                                  ),
                                  _buildInternalCard(
                                    session: session,
                                    internalNumber: 2,
                                  ),
                                ],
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
    );
  }

  void _fetchMidSessions() {
    if (selectedBranch != null && selectedYear != null && selectedSection != null) {
      _midController.fetchMidSessions(
        branch: selectedBranch!,
        year: selectedYear!,
        section: selectedSection!,
      );
    }
  }
}
