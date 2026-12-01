import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

import '../const/const.dart';
import '../providers/trajectory_provider.dart';

class WebSectionGraficos extends StatelessWidget {
  const WebSectionGraficos({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TrajectoryProvider>(
      builder: (_, prov, _) {
        if (!prov.isCalculated || prov.forcePoints.isEmpty) {
          return _Empty();
        }
        return _ChartContent(points: prov.forcePoints);
      },
    );
  }
}

class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.show_chart, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Ingresa los datos de la sarta y presiona CALCULAR.',
              style: GoogleFonts.montserrat(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }
}

class _ChartContent extends StatelessWidget {
  final List<ForcePoint> points;
  const _ChartContent({required this.points});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Leyenda ──────────────────────────────────────────────────
        Wrap(
          spacing: 20,
          runSpacing: 6,
          children: const [
            _LegendItem(color: colorFTA, label: 'FTA — Fuerza en el Aire'),
            _LegendItem(color: colorFTE, label: 'FTE — Fuerza Efectiva'),
            _LegendItem(color: colorFTV, label: 'FTV — Fuerza Verdadera'),
          ],
        ),
        const SizedBox(height: 16),

        // ── Gráfica ───────────────────────────────────────────────────
        SizedBox(height: 500, child: _ForceChart(points: points)),

        const SizedBox(height: 8),
        Center(
          child: Text('Fuerza (lbf)   |   Profundidad (m)',
              style: GoogleFonts.montserrat(color: Colors.grey.shade400, fontSize: 10)),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28, height: 3,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: GoogleFonts.montserrat(
                fontSize: 11, color: Colors.black87, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _ForceChart extends StatelessWidget {
  final List<ForcePoint> points;
  const _ForceChart({required this.points});

  List<FlSpot> _spots(double Function(ForcePoint) fn) =>
      points.map((p) => FlSpot(fn(p), p.depth)).toList();

  String _fmt(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return v.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final ftaSpots = _spots((p) => p.fta);
    final fteSpots = _spots((p) => p.fte);
    final ftvSpots = _spots((p) => p.ftv);

    final allX = points.expand((p) => [p.fta, p.fte, p.ftv]).toList()..sort();
    final minX = allX.first;
    final maxX = allX.last;
    final maxDepth = points.last.depth;
    final xRange = (maxX - minX).abs();
    final xPad = xRange * 0.08;

    return LineChart(
      LineChartData(
        minX: minX - xPad,
        maxX: maxX + xPad,
        minY: 0,
        maxY: maxDepth,
        clipData: const FlClipData.all(),

        gridData: FlGridData(
          show: true,
          verticalInterval: xRange / 6,
          horizontalInterval: maxDepth / 10,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: Colors.grey.shade200, strokeWidth: 1),
          getDrawingVerticalLine: (_) =>
              FlLine(color: Colors.grey.shade200, strokeWidth: 1),
        ),

        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            axisNameWidget: Text('Fuerza (lbf)',
                style: GoogleFonts.montserrat(fontSize: 10, color: Colors.black45)),
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: xRange / 5,
              getTitlesWidget: (val, _) => Text(_fmt(val),
                  style: const TextStyle(fontSize: 9, color: Colors.black54)),
            ),
          ),
          leftTitles: AxisTitles(
            axisNameWidget: Text('Profundidad (m)',
                style: GoogleFonts.montserrat(fontSize: 10, color: Colors.black45)),
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 52,
              interval: maxDepth / 10,
              getTitlesWidget: (val, _) => Text(val.toInt().toString(),
                  style: const TextStyle(fontSize: 9, color: Colors.black54)),
            ),
          ),
        ),

        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey.shade300),
        ),

        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(x: 0, color: Colors.black26, strokeWidth: 1, dashArray: [4, 4]),
          ],
        ),

        lineBarsData: [
          _line(ftaSpots, colorFTA),
          _line(fteSpots, colorFTE),
          _line(ftvSpots, colorFTV),
        ],

        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          getTouchedSpotIndicator: (barData, spotIndexes) => spotIndexes.map((i) =>
            TouchedSpotIndicatorData(
              FlLine(color: barData.color!.withValues(alpha:0.5), strokeWidth: 1, dashArray: [4, 4]),
              FlDotData(
                show: true,
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 5, color: barData.color!, strokeWidth: 2, strokeColor: Colors.white,
                ),
              ),
            )).toList(),
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => azul_tanis.withValues(alpha:0.92),
            tooltipBorderRadius: BorderRadius.circular(8),
            tooltipPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (spots) {
              const labels = ['FTA', 'FTE', 'FTV'];
              const colors = [colorFTA, colorFTE, colorFTV];
              return spots.asMap().entries.map((e) {
                final i = e.key;
                final s = e.value;
                final header = i == 0 ? 'Prof: ${s.y.toStringAsFixed(1)} m\n' : '';
                return LineTooltipItem(
                  '$header${labels[s.barIndex]}: ${_fmt(s.x)} lbf',
                  TextStyle(
                    color: i == 0 ? Colors.white : colors[s.barIndex],
                    fontSize: 11,
                    fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w500,
                    height: 1.6,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  LineChartBarData _line(List<FlSpot> spots, Color color) => LineChartBarData(
    spots: spots,
    isCurved: false,
    color: color,
    barWidth: 2,
    isStrokeCapRound: true,
    dotData: const FlDotData(show: false),
    belowBarData: BarAreaData(show: false),
  );
}