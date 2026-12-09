import 'package:flutter/material.dart';

import '../models/question.dart';
import '../theme/app_theme.dart';
import 'cartoon_ui.dart';

/// Draws the picture that goes with a question: bar graph, table, sudoku grid
/// or a row of emoji.
class QuestionVisualView extends StatelessWidget {
  const QuestionVisualView({super.key, required this.visual});

  final QuestionVisual visual;

  @override
  Widget build(BuildContext context) {
    switch (visual.kind) {
      case 'bar':
        return _BarChart(visual: visual);
      case 'table':
        return _DataTable(visual: visual);
      case 'grid':
        return _SudokuGrid(visual: visual);
      case 'emoji':
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(visual.text, style: const TextStyle(fontSize: 40, letterSpacing: 4)),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.visual});
  final QuestionVisual visual;

  static const _colors = [AppColors.blue, AppColors.orange, AppColors.green, AppColors.pink, AppColors.purple];

  @override
  Widget build(BuildContext context) {
    final maxValue = visual.values.fold<num>(1, (m, v) => v > m ? v : m);
    const chartHeight = 130.0;
    return Column(
      children: [
        if (visual.title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(visual.title, style: AppText.small().copyWith(fontWeight: FontWeight.w700)),
          ),
        SizedBox(
          height: chartHeight + 56,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(visual.values.length, (i) {
              final value = visual.values[i];
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('$value', style: AppText.body().copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Container(
                      width: 38,
                      height: chartHeight * (value / maxValue),
                      decoration: BoxDecoration(
                        color: _colors[i % _colors.length],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                        border: Border.all(color: AppColors.ink, width: 2.5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(visual.labels[i], style: AppText.small(), textAlign: TextAlign.center),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _DataTable extends StatelessWidget {
  const _DataTable({required this.visual});
  final QuestionVisual visual;

  @override
  Widget build(BuildContext context) {
    Widget cell(String text, {bool header = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          alignment: Alignment.center,
          color: header ? AppColors.blue : Colors.transparent,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AppText.body(header ? Colors.white : AppColors.ink)
                .copyWith(fontWeight: header ? FontWeight.w700 : FontWeight.w500),
          ),
        );

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.ink, width: 2.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Table(
          border: TableBorder.symmetric(inside: const BorderSide(color: AppColors.ink, width: 1.2)),
          children: [
            TableRow(children: visual.headers.map((h) => cell(h, header: true)).toList()),
            for (var r = 0; r < visual.rows.length; r++)
              TableRow(
                decoration: BoxDecoration(color: r.isEven ? const Color(0xFFFFF8E8) : Colors.white),
                children: visual.rows[r].map(cell).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _SudokuGrid extends StatelessWidget {
  const _SudokuGrid({required this.visual});
  final QuestionVisual visual;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 180,
        child: Column(
          children: [
            for (final row in visual.rows)
              Row(
                children: [
                  for (final value in row)
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: value == '?' ? AppColors.yellow : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.ink, width: kOutline - 0.5),
                          ),
                          child: Text(
                            value == '?' ? '❓' : value,
                            style: AppText.heading(),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
