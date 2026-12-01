// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:fl_chart/fl_chart.dart';
 
// import '../const/const.dart';
// import '../providers/trajectory_provider.dart';
// import '../widgets/side_menu_widget.dart';
 
// class GraficosScreen extends StatelessWidget {
//   GraficosScreen({super.key});
 
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: azul_tanis,
//         title: Text(
//           'GRÁFICO DE FUERZAS',
//           style: GoogleFonts.montserrat(
//             color: Colors.white,
//             fontWeight: FontWeight.w700,
//             fontSize: 14,
//             letterSpacing: 1.2,
//           ),
//         ),
//         // ← Flecha de regreso — conserva los datos del formulario
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           IconButton(
//             tooltip: 'Recalcular',
//             icon: const Icon(Icons.refresh, color: amarillo_tanis),
//             onPressed: () => context.read<TrajectoryProvider>().calcular(),
//           ),
//         ],
//       ),
//       body: Consumer<TrajectoryProvider>(
//         builder: (_, prov, __) {
//           if (!prov.isCalculated || prov.forcePoints.isEmpty) {
//             return _EmptyState();
//           }
//           return _ChartBody(points: prov.forcePoints);
//         },
//       ),
//     );
//   }
// }
 
// // ─── Estado vacío ─────────────────────────────────────────────────────────────
// class _EmptyState extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.show_chart, size: 64, color: Colors.grey.shade300),
//           const SizedBox(height: 16),
//           Text(
//             'Sin datos calculados',
//             style: GoogleFonts.montserrat(
//               color: Colors.grey.shade500,
//               fontSize: 15,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Ingresa los datos de la sarta y\npresiona DETERMINAR.',
//             textAlign: TextAlign.center,
//             style: GoogleFonts.montserrat(
//               color: Colors.grey.shade400,
//               fontSize: 12,
//             ),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton.icon(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: azul_tanis,
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8)),
//             ),
//             icon: const Icon(Icons.arrow_back, size: 16),
//             label: Text(
//               'Volver a la sarta',
//               style: GoogleFonts.montserrat(
//                   fontWeight: FontWeight.w600, fontSize: 13),
//             ),
//             onPressed: () => Navigator.pop(context),
//           ),
//         ],
//       ),
//     );
//   }
// }
 
// // ─── Cuerpo de la gráfica ────────────────────────────────────────────────────
// class _ChartBody extends StatelessWidget {
//   final List<ForcePoint> points;
//   const _ChartBody({required this.points});
 
//   @override
//   Widget build(BuildContext context) {
//     // Valores máximos (primera celda del arreglo = superficie)
//     final ForcePoint top = points.first;
 
//     return SafeArea(
//       child: Padding(
//         padding: const EdgeInsets.all(defaultPadding),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ── Leyenda ────────────────────────────────────────────────
//             _Legend(),
 
//             const SizedBox(height: 12),
 
//             // ── Gráfica ────────────────────────────────────────────────
//             Expanded(child: _ForceChart(points: points)),
 
//             const SizedBox(height: 8),
 
//             // ── Pie (unidades) ─────────────────────────────────────────
//             Center(
//               child: Text(
//                 'Fuerza (lbf)   |   Profundidad (m)',
//                 style: GoogleFonts.montserrat(
//                   color: Colors.grey.shade400,
//                   fontSize: 10,
//                 ),
//               ),
//             ),
 
//             const SizedBox(height: 12),
 
//             // ── Tabla de valores máximos (superficie) ──────────────────
//             _MaxValuesTable(top: top),
//           ],
//         ),
//       ),
//     );
//   }
// }
 
// // ─── Tabla de valores máximos ─────────────────────────────────────────────────
// class _MaxValuesTable extends StatelessWidget {
//   final ForcePoint top;
//   const _MaxValuesTable({required this.top});
 
//   String _fmt(double v) {
//     if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(2)} Mlbf';
//     if (v.abs() >= 1000)    return '${(v / 1000).toStringAsFixed(2)} Klbf';
//     return '${v.toStringAsFixed(0)} lbf';
//   }
 
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: gris_borde),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Encabezado
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.symmetric(vertical: 6),
//             decoration: BoxDecoration(
//               color: azul_tanis,
//               borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
//             ),
//             child: Text(
//               'VALORES EN SUPERFICIE (lbf)',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.montserrat(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w700,
//                 fontSize: 11,
//                 letterSpacing: 0.8,
//               ),
//             ),
//           ),
//           // Fila de valores
//           IntrinsicHeight(
//             child: Row(
//               children: [
//                 _ValCell(label: 'FTA', value: _fmt(top.fta), color: colorFTA),
//                 _Divider(),
//                 _ValCell(label: 'FTE', value: _fmt(top.fte), color: colorFTE),
//                 _Divider(),
//                 _ValCell(label: 'FTV', value: _fmt(top.ftv), color: colorFTV),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
 
// class _ValCell extends StatelessWidget {
//   final String label;
//   final String value;
//   final Color color;
//   const _ValCell({required this.label, required this.value, required this.color});
 
//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 10),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 28, height: 3,
//               decoration: BoxDecoration(
//                 color: color,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//             const SizedBox(height: 5),
//             Text(
//               label,
//               style: GoogleFonts.montserrat(
//                 color: Colors.black54,
//                 fontSize: 10,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(height: 3),
//             Text(
//               value,
//               style: GoogleFonts.montserrat(
//                 color: color,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
 
// class _Divider extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container(width: 1, color: gris_borde);
//   }
// }
 
// // ─── Leyenda ─────────────────────────────────────────────────────────────────
// class _Legend extends StatelessWidget {
//   static const _items = [
//     _LegendItem(color: colorFTA, label: 'FTA — Fuerza en el Aire'),
//     _LegendItem(color: colorFTE, label: 'FTE — Fuerza Efectiva'),
//     _LegendItem(color: colorFTV, label: 'FTV — Fuerza Verdadera'),
//   ];
 
//   @override
//   Widget build(BuildContext context) {
//     return Wrap(
//       spacing: 16,
//       runSpacing: 4,
//       children: _items.map((item) => Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 28, height: 3,
//             decoration: BoxDecoration(
//               color: item.color,
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
//           const SizedBox(width: 6),
//           Text(
//             item.label,
//             style: GoogleFonts.montserrat(
//               fontSize: 11,
//               color: Colors.black87,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       )).toList(),
//     );
//   }
// }
 
// class _LegendItem {
//   final Color color;
//   final String label;
//   const _LegendItem({required this.color, required this.label});
// }
 
// // ─── Gráfica fl_chart ─────────────────────────────────────────────────────────
// class _ForceChart extends StatelessWidget {
//   final List<ForcePoint> points;
//   const _ForceChart({required this.points});
 
//   List<FlSpot> _toSpots(double Function(ForcePoint) fn, double maxDepth) =>
//       points.map((p) => FlSpot(fn(p), maxDepth - p.depth)).toList();
 
//   @override
//   Widget build(BuildContext context) {
//     final allX = points.expand((p) => [p.fta, p.fte, p.ftv]).toList()..sort();
//     final minX = allX.first;
//     final maxX = allX.last;
//     final maxDepth = points.last.depth;
 
//     final ftaSpots = _toSpots((p) => p.fta, maxDepth);
//     final fteSpots = _toSpots((p) => p.fte, maxDepth);
//     final ftvSpots = _toSpots((p) => p.ftv, maxDepth);
 
//     final xRange = (maxX - minX).abs();
 
//     return LineChart(
//       LineChartData(
//         minX: minX - xRange * 0.05,
//         maxX: maxX + xRange * 0.05,
//         minY: 0,
//         maxY: maxDepth,
//         clipData: const FlClipData.all(),
 
//         gridData: FlGridData(
//           show: true,
//           drawVerticalLine: true,
//           drawHorizontalLine: true,
//           verticalInterval: xRange / 5,
//           horizontalInterval: maxDepth / 9,
//           getDrawingHorizontalLine: (_) =>
//               FlLine(color: Colors.grey.shade200, strokeWidth: 1),
//           getDrawingVerticalLine: (_) =>
//               FlLine(color: Colors.grey.shade200, strokeWidth: 1),
//         ),
 
//         titlesData: FlTitlesData(
//           topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//           rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//           bottomTitles: AxisTitles(
//             sideTitles: SideTitles(
//               showTitles: true,
//               reservedSize: 30,
//               interval: xRange / 4,
//               getTitlesWidget: (val, _) => Text(
//                 _formatNum(val),
//                 style: const TextStyle(fontSize: 9, color: Colors.black54),
//               ),
//             ),
//           ),
//           leftTitles: AxisTitles(
//             sideTitles: SideTitles(
//               showTitles: true,
//               reservedSize: 46,
//               interval: maxDepth / 9,
//               getTitlesWidget: (val, _) => Text(
//                 // Invertir etiqueta: 0 = superficie, maxDepth = fondo
//                 (maxDepth - val).toInt().toString(),
//                 style: const TextStyle(fontSize: 9, color: Colors.black54),
//               ),
//             ),
//           ),
//         ),
 
//         borderData: FlBorderData(
//           show: true,
//           border: Border.all(color: Colors.grey.shade300),
//         ),
 
//         extraLinesData: ExtraLinesData(
//           verticalLines: [
//             VerticalLine(
//               x: 0,
//               color: Colors.black26,
//               strokeWidth: 1,
//               dashArray: [4, 4],
//             ),
//           ],
//         ),
 
//         lineBarsData: [
//           _buildLine(ftaSpots, colorFTA),
//           _buildLine(fteSpots, colorFTE),
//           _buildLine(ftvSpots, colorFTV),
//         ],
 
//         lineTouchData: LineTouchData(
//           handleBuiltInTouches: true,
//           getTouchedSpotIndicator: (barData, spotIndexes) =>
//               spotIndexes.map((i) => TouchedSpotIndicatorData(
//                 FlLine(
//                   color: barData.color!.withOpacity(0.5),
//                   strokeWidth: 1,
//                   dashArray: [4, 4],
//                 ),
//                 FlDotData(
//                   show: true,
//                   getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
//                     radius: 5,
//                     color: barData.color!,
//                     strokeWidth: 2,
//                     strokeColor: Colors.white,
//                   ),
//                 ),
//               )).toList(),
//           touchTooltipData: LineTouchTooltipData(
//             getTooltipColor: (_) => azul_tanis.withOpacity(0.92),
//             tooltipBorderRadius: BorderRadius.circular(8),
//             tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             fitInsideHorizontally: true,
//             fitInsideVertically: true,
//             getTooltipItems: (spots) {
//               const labels = ['FTA', 'FTE', 'FTV'];
//               const colors = [colorFTA, colorFTE, colorFTV];
//               return spots.asMap().entries.map((e) {
//                 final i = e.key;
//                 final s = e.value;
//                 // Revertir la Y para mostrar profundidad real
//                 final depthReal = points.last.depth - s.y;
//                 final header = i == 0
//                     ? 'Prof: ${depthReal.toStringAsFixed(1)} m\n'
//                     : '';
//                 return LineTooltipItem(
//                   '$header${labels[s.barIndex]}: ${_formatNum(s.x)} lbf',
//                   TextStyle(
//                     color: i == 0 ? Colors.white : colors[s.barIndex],
//                     fontSize: 10,
//                     fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w500,
//                     height: 1.6,
//                   ),
//                 );
//               }).toList();
//             },
//           ),
//         ),
//       ),
//     );
//   }
 
//   LineChartBarData _buildLine(List<FlSpot> spots, Color color) =>
//       LineChartBarData(
//         spots: spots,
//         isCurved: false,
//         color: color,
//         barWidth: 2,
//         isStrokeCapRound: true,
//         dotData: const FlDotData(show: false),
//         belowBarData: BarAreaData(show: false),
//       );
 
//   String _formatNum(double v) {
//     if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
//     if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
//     return v.toStringAsFixed(0);
//   }
// }

//////////////////////////////////////////
///
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
 
import '../const/const.dart';
import '../providers/trajectory_provider.dart';
 
class GraficosScreen extends StatelessWidget {
  const GraficosScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: azul_tanis,
        title: Text(
          'GRÁFICO DE FUERZAS',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 1.2,
          ),
        ),
        // ← Flecha de regreso — conserva los datos del formulario
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [],
      ),
      body: Consumer<TrajectoryProvider>(
        builder: (_, prov, _) {
          if (!prov.isCalculated || prov.forcePoints.isEmpty) {
            return _EmptyState();
          }
          return _ChartBody(points: prov.forcePoints);
        },
      ),
    );
  }
}
 
// ─── Estado vacío ─────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.show_chart, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Sin datos calculados',
            style: GoogleFonts.montserrat(
              color: Colors.grey.shade500,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ingresa los datos de la sarta y\npresiona DETERMINAR.',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              color: Colors.grey.shade400,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: azul_tanis,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.arrow_back, size: 16),
            label: Text(
              'Volver a la sarta',
              style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600, fontSize: 13),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
 
// ─── Cuerpo de la gráfica ────────────────────────────────────────────────────
class _ChartBody extends StatelessWidget {
  final List<ForcePoint> points;
  const _ChartBody({required this.points});
 
  @override
  Widget build(BuildContext context) {
    // Valores máximos (primera celda del arreglo = superficie)
    final ForcePoint top = points.first;
 
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Leyenda ────────────────────────────────────────────────
            _Legend(),
 
            const SizedBox(height: 12),
 
            // ── Gráfica ────────────────────────────────────────────────
            Expanded(child: _ForceChart(points: points)),
 
            const SizedBox(height: 8),
 
            // ── Pie (unidades) ─────────────────────────────────────────
            Center(
              child: Text(
                'Fuerza (lbf)   |   Profundidad (m)',
                style: GoogleFonts.montserrat(
                  color: Colors.grey.shade400,
                  fontSize: 10,
                ),
              ),
            ),
 
            const SizedBox(height: 12),
 
            // ── Tabla de valores máximos (superficie) ──────────────────
            _MaxValuesTable(top: top),
          ],
        ),
      ),
    );
  }
}
 
// ─── Tabla de valores máximos ─────────────────────────────────────────────────
class _MaxValuesTable extends StatelessWidget {
  final ForcePoint top;
  const _MaxValuesTable({required this.top});
 
  String _fmt(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(2)} Mlbf';
    if (v.abs() >= 1000)    return '${(v / 1000).toStringAsFixed(2)} Klbf';
    return '${v.toStringAsFixed(0)} lbf';
  }
 
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: gris_borde),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Encabezado
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: azul_tanis,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
            ),
            child: Text(
              'VALORES EN SUPERFICIE (lbf)',
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 11,
                letterSpacing: 0.8,
              ),
            ),
          ),
          // Fila de valores
          IntrinsicHeight(
            child: Row(
              children: [
                _ValCell(label: 'FTA', value: _fmt(top.fta), color: colorFTA),
                _Divider(),
                _ValCell(label: 'FTE', value: _fmt(top.fte), color: colorFTE),
                _Divider(),
                _ValCell(label: 'FTV', value: _fmt(top.ftv), color: colorFTV),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
 
class _ValCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ValCell({required this.label, required this.value, required this.color});
 
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28, height: 3,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: GoogleFonts.montserrat(
                color: Colors.black54,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: GoogleFonts.montserrat(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 
class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, color: gris_borde);
  }
}
 
// ─── Leyenda ─────────────────────────────────────────────────────────────────
class _Legend extends StatelessWidget {
  static const _items = [
    _LegendItem(color: colorFTA, label: 'FTA — Fuerza en el Aire'),
    _LegendItem(color: colorFTE, label: 'FTE — Fuerza Efectiva'),
    _LegendItem(color: colorFTV, label: 'FTV — Fuerza Verdadera'),
  ];
 
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: _items.map((item) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28, height: 3,
            decoration: BoxDecoration(
              color: item.color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            item.label,
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      )).toList(),
    );
  }
}
 
class _LegendItem {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});
}
 
// ─── Gráfica fl_chart ─────────────────────────────────────────────────────────
class _ForceChart extends StatelessWidget {
  final List<ForcePoint> points;
  const _ForceChart({required this.points});
 
  List<FlSpot> _toSpots(double Function(ForcePoint) fn, double maxDepth) =>
      points.map((p) => FlSpot(fn(p), maxDepth - p.depth)).toList();
 
  @override
  Widget build(BuildContext context) {
    final allX = points.expand((p) => [p.fta, p.fte, p.ftv]).toList()..sort();
    final minX = allX.first;
    final maxX = allX.last;
    final maxDepth = points.last.depth;
 
    final ftaSpots = _toSpots((p) => p.fta, maxDepth);
    final fteSpots = _toSpots((p) => p.fte, maxDepth);
    final ftvSpots = _toSpots((p) => p.ftv, maxDepth);
 
    final xRange = (maxX - minX).abs();
 
    return LineChart(
      LineChartData(
        minX: minX - xRange * 0.05,
        maxX: maxX + xRange * 0.05,
        minY: 0,
        maxY: maxDepth,
        clipData: const FlClipData.all(),
 
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          drawHorizontalLine: true,
          verticalInterval: xRange / 5,
          horizontalInterval: maxDepth / 9,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: Colors.grey.shade200, strokeWidth: 1),
          getDrawingVerticalLine: (_) =>
              FlLine(color: Colors.grey.shade200, strokeWidth: 1),
        ),
 
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: xRange / 4,
              getTitlesWidget: (val, _) => Text(
                _formatNum(val),
                style: const TextStyle(fontSize: 9, color: Colors.black54),
              ),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 46,
              interval: maxDepth / 9,
              getTitlesWidget: (val, _) => Text(
                // Invertir etiqueta: 0 = superficie, maxDepth = fondo
                (maxDepth - val).toInt().toString(),
                style: const TextStyle(fontSize: 9, color: Colors.black54),
              ),
            ),
          ),
        ),
 
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey.shade300),
        ),
 
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: 0,
              color: Colors.black26,
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ],
        ),
 
        lineBarsData: [
          _buildLine(ftaSpots, colorFTA),
          _buildLine(fteSpots, colorFTE),
          _buildLine(ftvSpots, colorFTV),
        ],
 
        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          getTouchedSpotIndicator: (barData, spotIndexes) =>
              spotIndexes.map((i) => TouchedSpotIndicatorData(
                FlLine(
                  color: barData.color!.withValues(alpha: 0.5),
                  strokeWidth: 1,
                  dashArray: [4, 4],
                ),
                FlDotData(
                  show: true,
                  getDotPainter: (_, _, _,_) => FlDotCirclePainter(
                    radius: 5,
                    color: barData.color!,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  ),
                ),
              )).toList(),
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => azul_tanis.withValues(alpha: 0.92),
            tooltipBorderRadius: BorderRadius.circular(8),
            tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (spots) {
              const labels = ['FTA', 'FTE', 'FTV'];
              const colors = [colorFTA, colorFTE, colorFTV];
              return spots.asMap().entries.map((e) {
                final i = e.key;
                final s = e.value;
                // Revertir la Y para mostrar profundidad real
                final depthReal = points.last.depth - s.y;
                final header = i == 0
                    ? 'Prof: ${depthReal.toStringAsFixed(1)} m\n'
                    : '';
                return LineTooltipItem(
                  '$header${labels[s.barIndex]}: ${_formatNum(s.x)} lbf',
                  TextStyle(
                    color: i == 0 ? Colors.white : colors[s.barIndex],
                    fontSize: 10,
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
 
  LineChartBarData _buildLine(List<FlSpot> spots, Color color) =>
      LineChartBarData(
        spots: spots,
        isCurved: false,
        color: color,
        barWidth: 2,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
        belowBarData: BarAreaData(show: false),
      );
 
  String _formatNum(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return v.toStringAsFixed(0);
  }
}