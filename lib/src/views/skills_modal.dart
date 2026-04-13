import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SkillsModal extends StatelessWidget {
  final List<dynamic> skills;

  const SkillsModal({super.key, required this.skills});

  // build skills modal dialog with radar chart and progress bars
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Skills',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Spider/Radar Chart
            SizedBox(
              height: 300,
              width: 300,
              child: RadarChart(
                RadarChartData(
                  dataSets: [
                    RadarDataSet(
                      fillColor: Colors.blue.withOpacity(0.25),
                      borderColor: Colors.blue,
                      dataEntries: skills
                          .map(
                            (skill) => RadarEntry(
                              value: (skill['level'] as num?)?.toDouble() ?? 0,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  radarBackgroundColor: Colors.transparent,
                  borderData: FlBorderData(show: false),
                  radarBorderData: BorderSide(
                    color: Colors.grey.shade600,
                    width: 2,
                  ),
                  gridBorderData: BorderSide(
                    color: Colors.grey.shade700,
                    width: 1,
                  ),
                  tickBorderData: BorderSide(
                    color: Colors.grey.shade700,
                    width: 1,
                  ),
                  titleTextStyle: const TextStyle(fontSize: 10),
                  getTitle: (index, angle) {
                    if (index >= skills.length) {
                      return const RadarChartTitle(text: '');
                    }
                    final skillName =
                        (skills[index]['name'] ?? 'Skill $index') as String;
                    final displayName = skillName.length > 10
                        ? skillName.substring(0, 10) + '...'
                        : skillName;
                    return RadarChartTitle(text: displayName, angle: angle);
                  },
                  tickCount: 4,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Skills List with Levels
            Flexible(
              child: Builder(
                builder: (context) {
                  final sumOfSkills = skills.fold<double>(
                    0,
                    (sum, skill) =>
                        sum + ((skill['level'] as num?)?.toDouble() ?? 0),
                  );
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: skills.length,
                    itemBuilder: (context, index) {
                      final skill = skills[index];
                      final skillName = skill['name'] ?? 'Unknown';
                      final skillLevel =
                          (skill['level'] as num?)?.toDouble() ?? 0;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    skillName,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  skillLevel.toStringAsFixed(2),
                                  style: TextStyle(
                                    color: Colors.blue.shade400,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (skillLevel / sumOfSkills).clamp(0, 1),
                                minHeight: 6,
                                backgroundColor: Colors.grey.shade700,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _getSkillColor(skillLevel),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                child: Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // get color for skill level progress bar based on level value
  Color _getSkillColor(double level) {
    if (level >= 75) return Colors.green;
    if (level >= 50) return Colors.blue;
    if (level >= 25) return Colors.orange;
    return Colors.red;
  }
}
