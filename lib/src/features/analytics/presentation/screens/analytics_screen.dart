import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/controllers/analytics_controller.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final analyticsController = Get.put(AnalyticsController());
  String? selectedBranch;
  String? selectedYear;
  String? selectedSection;

  final branches = ['CSE', 'ECE', 'EEE', 'MECH', 'CIVIL'];
  final years = ['1st', '2nd', '3rd', '4th'];
  final sections = ['A', 'B', 'C'];

  void _fetchAnalytics() {
    if (selectedBranch != null && selectedYear != null && selectedSection != null) {
      analyticsController.fetchAnalytics(
        branch: selectedBranch!,
        year: selectedYear!,
        section: selectedSection!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Analytics'),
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
                        _fetchAnalytics();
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
                        _fetchAnalytics();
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
                        _fetchAnalytics();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (analyticsController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (analyticsController.analyticsResults.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.analytics_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No analytics data available',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Select branch, year, and section to view analytics',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildPerformanceChart(),
                    const SizedBox(height: 24),
                    _buildPerformanceTable(),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceChart() {
    return SizedBox(
      height: 300,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 100,
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const titles = ['Labs', 'Mids', 'Assignments'];
                  if (value >= 0 && value < titles.length) {
                    return Text(titles[value.toInt()]);
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
              ),
            ),
          ),
          borderData: FlBorderData(show: true),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: analyticsController.getAveragePerformance('labs'),
                  color: Colors.blue,
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: analyticsController.getAveragePerformance('mids'),
                  color: Colors.green,
                ),
              ],
            ),
            BarChartGroupData(
              x: 2,
              barRods: [
                BarChartRodData(
                  toY: analyticsController.getAveragePerformance('assignments'),
                  color: Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceTable() {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Lab Average')),
            DataColumn(label: Text('Mid Average')),
            DataColumn(label: Text('Assignment Average')),
            DataColumn(label: Text('Overall Average')),
            DataColumn(label: Text('Performance')),
          ],
          rows: analyticsController.analyticsResults
              .map((result) => DataRow(
                    cells: [
                      DataCell(Text(result.name)),
                      DataCell(Text(result.labAverage.toStringAsFixed(2))),
                      DataCell(Text(result.midAverage.toStringAsFixed(2))),
                      DataCell(Text(result.assignmentAverage.toStringAsFixed(2))),
                      DataCell(Text(result.overallAverage.toStringAsFixed(2))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Color(
                              int.parse(
                                result.getPerformanceColor().replaceAll('#', '0xFF'),
                              ),
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            result.getPerformanceLevel(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ))
              .toList(),
        ),
      ),
    );
  }
}
