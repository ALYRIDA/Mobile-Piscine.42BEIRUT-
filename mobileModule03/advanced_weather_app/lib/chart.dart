import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

// One curve: a list of temperatures becomes a list of points
LineChartBarData curve(List temperatures, Color color) {
  return LineChartBarData(
    spots: [
      for (var i = 0; i < temperatures.length; i++)
        FlSpot(i.toDouble(), temperatures[i].toDouble()),
    ],
    color: color,
    barWidth: 3,
  );
}

class TemperatureChart extends StatelessWidget {
  const TemperatureChart({
    super.key,
    required this.title,
    required this.labels,
    required this.labelStep,
    required this.curves,
    this.legend,
  });

  final String title;
  final List<String> labels; // the text under each point
  final double labelStep; // 3 = show one label out of 3
  final List<LineChartBarData> curves;
  final Widget? legend; // says which curve is which

  @override
  Widget build(BuildContext context) {
    // A little space above and below the curves
    final minY = (curves.map((c) => c.mostBottomSpot.y).reduce(min) - 1)
        .floorToDouble();
    final maxY =
        (curves.map((c) => c.mostTopSpot.y).reduce(max) + 1).ceilToDouble();

    final temperatureStep = ((maxY - minY) / 5).ceilToDouble();

    return Container(
      height: 280,
      padding: const EdgeInsets.fromLTRB(8, 16, 24, 8),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                lineBarsData: curves,
                // Same steps as the labels, so the lines match them
                gridData: FlGridData(
                  horizontalInterval: temperatureStep,
                  verticalInterval: labelStep,
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      interval: temperatureStep,
                      minIncluded: false,
                      maxIncluded: false,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text('${value.toInt()}°C',
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: labelStep,
                      maxIncluded: labelStep == 1,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(labels[value.toInt()],
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (legend != null) legend!,
        ],
      ),
    );
  }
}
