import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/controllers/mid_controller.dart';
import '../../data/models/mid_session.dart';

class MidMarksEntryScreen extends StatefulWidget {
  final String midId;

  const MidMarksEntryScreen({
    super.key,
    required this.midId,
  });

  @override
  State<MidMarksEntryScreen> createState() => _MidMarksEntryScreenState();
}

class _MidMarksEntryScreenState extends State<MidMarksEntryScreen> with SingleTickerProviderStateMixin {
  final _midController = Get.find<MidController>();
  late TabController _tabController;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadMidSession();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMidSession() async {
    await _midController.loadMidSessionById(widget.midId);
  }

  Future<void> _saveMarks() async {
    setState(() {
      isLoading = true;
    });

    try {
      await _midController.updateMidSessionMarks(
        midId: widget.midId,
        internalNumber: _tabController.index + 1,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Marks saved successfully')),
        );
      }
    } catch (e) {
      print('Error saving marks: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save marks: $e')),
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

  Future<void> _exportMarks() async {
    try {
      await _midController.exportInternalMarks(
        midId: widget.midId,
        internalNumber: _tabController.index + 1,
      );
    } catch (e) {
      print('Error exporting marks: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export marks: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final session = _midController.currentMidSession.value;
          return Text(session?.subjectName ?? 'Mid Marks Entry');
        }),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Internal 1'),
            Tab(text: 'Internal 2'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: isLoading ? null : _saveMarks,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: isLoading ? null : _exportMarks,
          ),
        ],
      ),
      body: Obx(() {
        final session = _midController.currentMidSession.value;
        if (session == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return TabBarView(
          controller: _tabController,
          children: [
            _buildMarksTable(session, 1),
            _buildMarksTable(session, 2),
          ],
        );
      }),
    );
  }

  Widget _buildMarksTable(MidSession session, int internalNumber) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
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
                  ...session.studentMarks.map((student) {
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
                              initialValue: _midController
                                  .studentMarks[student.studentId]?[internalNumber]
                                  ?.toString(),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                              ),
                              onChanged: (value) {
                                final marks = double.tryParse(value);
                                _midController.updateStudentMark(
                                  studentId: student.studentId,
                                  internalNumber: internalNumber,
                                  marks: marks,
                                );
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
        ],
      ),
    );
  }
}
