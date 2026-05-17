import 'package:flutter/material.dart';
import '../../data/habit.dart';

class HeatmapWidget extends StatelessWidget {
  final List<Habit> habits;

  const HeatmapWidget({super.key, required this.habits});

  static const int _weeks = 16;
  static const int _days = 7;
  static const double _cellSize = 10;
  static const double _cellGap = 3;

  Color _cellColor(double ratio, BuildContext context) {
    if (ratio <= 0) {
      return Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF2A2A3E)
          : Colors.grey.shade200;
    }
    // Interpolate purple100 → purple700
    const low = Color(0xFFEDE9FE);  // purple100
    const high = Color(0xFF6D28D9); // purple700
    return Color.lerp(low, high, ratio.clamp(0.0, 1.0))!;
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final totalDays = _weeks * _days;

    // Build a map of dateKey -> completion ratio
    final Map<String, double> ratioMap = {};
    final total = habits.length;

    for (int i = 0; i < totalDays; i++) {
      final date = today.subtract(Duration(days: totalDays - 1 - i));
      final key = Habit.dateKey(date);
      if (total == 0) {
        ratioMap[key] = 0.0;
      } else {
        final completed = habits.where((h) => h.completedDates.contains(key)).length;
        ratioMap[key] = completed / total;
      }
    }

    // Day labels: M T W T F S S  (Monday=0 in weekday-1)
    final dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    // Month labels: compute which week column belongs to which month
    final List<String?> monthLabels = List.filled(_weeks, null);
    String? lastMonth;
    for (int w = 0; w < _weeks; w++) {
      // The first day of this week column
      final daysAgo = (_weeks - 1 - w) * 7 + 6;
      final weekStart = today.subtract(Duration(days: daysAgo));
      final monthName = _monthAbbr(weekStart.month);
      if (monthName != lastMonth) {
        monthLabels[w] = monthName;
        lastMonth = monthName;
      }
    }

    final cellStep = _cellSize + _cellGap;
    final leftPad = 18.0; // space for day labels
    final totalWidth = leftPad + _weeks * cellStep;
    final totalHeight = 14.0 + _days * cellStep; // 14 for month labels

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: totalWidth,
          height: totalHeight,
          child: Stack(
            children: [
              // Month labels row
              for (int w = 0; w < _weeks; w++)
                if (monthLabels[w] != null)
                  Positioned(
                    left: leftPad + w * cellStep,
                    top: 0,
                    child: Text(
                      monthLabels[w]!,
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

              // Day labels column
              for (int d = 0; d < _days; d++)
                Positioned(
                  left: 0,
                  top: 14 + d * cellStep,
                  child: SizedBox(
                    width: 14,
                    child: Text(
                      dayLabels[d],
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                ),

              // Cells
              for (int w = 0; w < _weeks; w++)
                for (int d = 0; d < _days; d++)
                  Builder(builder: (context) {
                    final cellIndex = w * _days + d;
                    final daysAgo = totalDays - 1 - cellIndex;
                    final date = today.subtract(Duration(days: daysAgo));
                    final key = Habit.dateKey(date);
                    final ratio = ratioMap[key] ?? 0.0;
                    final isFuture = date.isAfter(today);

                    return Positioned(
                      left: leftPad + w * cellStep,
                      top: 14 + d * cellStep,
                      child: Container(
                        width: _cellSize,
                        height: _cellSize,
                        decoration: BoxDecoration(
                          color: isFuture
                              ? Colors.transparent
                              : _cellColor(ratio, context),
                          borderRadius: BorderRadius.circular(2),
                          border: isFuture
                              ? Border.all(
                                  color: Colors.grey.shade200, width: 0.5)
                              : null,
                        ),
                      ),
                    );
                  }),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Legend
        Row(
          children: [
            Text(
              'Less',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
            ),
            const SizedBox(width: 4),
            ...List.generate(5, (i) {
              final ratio = i / 4.0;
              return Container(
                width: _cellSize,
                height: _cellSize,
                margin: const EdgeInsets.only(right: 3),
                decoration: BoxDecoration(
                  color: _cellColor(ratio, context),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
            const SizedBox(width: 4),
            Text(
              'More',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
            ),
          ],
        ),
      ],
    );
  }

  String _monthAbbr(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
