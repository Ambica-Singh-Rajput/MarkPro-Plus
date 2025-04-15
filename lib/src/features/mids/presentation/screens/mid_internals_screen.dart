import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/controllers/mid_controller.dart';
import '../../data/models/mid_session.dart';

class MidInternalsScreen extends StatelessWidget {
  final String midId;
  final _midController = Get.find<MidController>();

  MidInternalsScreen({super.key, required this.midId});

  bool _hasMarksForInternal(MidSession session, int internalNumber) {
    return session.studentMarks.any((student) =>
        session.internalMarks[student.studentId]?[internalNumber] != null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final session = _midController.midSessions
              .firstWhere((session) => session.id == midId);
          return Text(session.subjectName);
        }),
      ),
      body: Obx(() {
        final session = _midController.midSessions
            .firstWhere((session) => session.id == midId);

        final hasInternal1 = _hasMarksForInternal(session, 1);
        final hasInternal2 = _hasMarksForInternal(session, 2);
        final isCompleted = hasInternal1 && hasInternal2;

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: InkWell(
                  onTap: () => Get.toNamed(
                    '/mid-marks-entry',
                    arguments: {'midId': midId, 'internalNumber': 1},
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.assignment, size: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Internal 1',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hasInternal1
                                    ? 'Marks entered'
                                    : 'No marks entered yet',
                                style: TextStyle(
                                  color: hasInternal1 ? Colors.green : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: hasInternal1
                                ? Colors.green.withOpacity(0.2)
                                : Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            hasInternal1 ? 'Completed' : 'Pending',
                            style: TextStyle(
                              color: hasInternal1 ? Colors.green : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: InkWell(
                  onTap: () => Get.toNamed(
                    '/mid-marks-entry',
                    arguments: {'midId': midId, 'internalNumber': 2},
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.assignment, size: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Internal 2',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hasInternal2
                                    ? 'Marks entered'
                                    : 'No marks entered yet',
                                style: TextStyle(
                                  color: hasInternal2 ? Colors.green : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: hasInternal2
                                ? Colors.green.withOpacity(0.2)
                                : Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            hasInternal2 ? 'Completed' : 'Pending',
                            style: TextStyle(
                              color: hasInternal2 ? Colors.green : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                color: isCompleted
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Colors.grey.withOpacity(0.1),
                child: InkWell(
                  onTap: isCompleted
                      ? () => _showFinalResults(context, session)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.assessment,
                          size: 24,
                          color: isCompleted
                              ? Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer
                              : Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'View Final Results',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isCompleted
                                ? Theme.of(context)
                                    .colorScheme
                                    .onPrimaryContainer
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  void _showFinalResults(BuildContext context, MidSession session) {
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
                    0: FlexColumnWidth(2), // Student ID
                    1: FlexColumnWidth(3), // Name
                    2: FlexColumnWidth(2), // Internal 1
                    3: FlexColumnWidth(2), // Internal 2
                    4: FlexColumnWidth(2), // Average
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
                        _tableHeader('Internal 1'),
                        _tableHeader('Internal 2'),
                        _tableHeader('Average'),
                      ],
                    ),
                    ...session.studentMarks.map((student) {
                      final marks = session.internalMarks[student.studentId] ?? {};
                      final internal1 = marks[1]?.toStringAsFixed(2) ?? '-';
                      final internal2 = marks[2]?.toStringAsFixed(2) ?? '-';
                      final average = session.getAverageMarks(student.studentId)
                          ?.toStringAsFixed(2) ?? '-';
                      return TableRow(
                        children: [
                          _tableCell(student.studentId),
                          _tableCell(student.name),
                          _tableCell(internal1),
                          _tableCell(internal2),
                          _tableCell(average),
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
}
