import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:signals/signals_flutter.dart';

class UiWidgetPieChart extends SignalStatefulWidget {
  final List<MapEntry<String, int>> pieList;
  const UiWidgetPieChart(this.pieList, {super.key});

  @override
  State<UiWidgetPieChart> createState() => _UiWidgetPieChartState();
}

class _UiWidgetPieChartState extends State<UiWidgetPieChart> {
  var pieTouchIndex = signal<int>(-1);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2,
      child: AspectRatio(
        aspectRatio: 1,
        child: PieChart(
          PieChartData(
            pieTouchData: PieTouchData(
              touchCallback: (event, pieTouchResponse) {
                if (!event.isInterestedForInteractions ||
                    pieTouchResponse == null ||
                    pieTouchResponse.touchedSection == null) {
                  pieTouchIndex.value = -1;
                  return;
                }

                pieTouchIndex.value =
                    pieTouchResponse.touchedSection!.touchedSectionIndex;
              },
            ),
            sections: List.generate(widget.pieList.length, (index) {
              final element = widget.pieList[index];
              final isTouched = index == pieTouchIndex.value;
              return PieChartSectionData(
                color: Color.from(
                  alpha: 1.0,
                  red: Random().nextDouble(),
                  green: Random().nextDouble(),
                  blue: Random().nextDouble(),
                ),
                radius: isTouched ? 95.0 : 75.0,
                value: element.value.toDouble(),
                title: element.value.toString(),
                titleStyle: TextStyle(fontSize: isTouched ? 26.0 : 22.0),
                titlePositionPercentageOffset: 0.3,
                badgePositionPercentageOffset: 1,
                badgeWidget: FBadge(
                  style: .delta(
                    labelTextStyle: .delta(fontSize: isTouched ? 16.0 : 12.0),
                  ),
                  child: Text(element.key),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
