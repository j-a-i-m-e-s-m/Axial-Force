import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
 
import '../const/const.dart';
import '../providers/trajectory_provider.dart';
 
class WebSectionTally extends StatelessWidget {
  const WebSectionTally({super.key});
 
  @override
  Widget build(BuildContext context) {
    return Consumer<TrajectoryProvider>(
      builder: (_, prov, _) {
        if (!prov.isCalculated || prov.tally.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Icon(Icons.table_chart_outlined, size: 48, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text('Calcula la sarta para ver el tally de resultados.',
                    style: GoogleFonts.montserrat(color: Colors.grey.shade400, fontSize: 13)),
              ],
            ),
          );
        }
 
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(azul_tanis),
            dataRowColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected) ? azul_tanis.withValues(alpha:0.05) : null,
            ),
            columnSpacing: 20,
            headingTextStyle: tableHeaderStyle.copyWith(fontSize: 11),
            dataTextStyle: GoogleFonts.montserrat(fontSize: 11, color: Colors.black87),
            columns: const [
              DataColumn(label: Text('Punto')),
              DataColumn(label: Text('Componente')),
              DataColumn(label: Text('Prof. (m)'), numeric: true),
              DataColumn(label: Text('FTA (lbf)'), numeric: true),
              DataColumn(label: Text('FTE (lbf)'), numeric: true),
              DataColumn(label: Text('FTV (lbf)'), numeric: true),
            ],
            rows: prov.tally.map((p) {
              final isC = p.longM > 0; // cima = fila con longitud real
              return DataRow(
                color: WidgetStateProperty.all(
                  isC ? azul_tanis.withValues(alpha:0.04) : Colors.white,
                ),
                cells: [
                  DataCell(Text(
                      '${p.comp} ${p.longM == 0 ? "(B)" : "(C)"}',
                      style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w700,
                          color: isC ? azul_tanis : Colors.black54,
                          fontSize: 11))),
                  DataCell(Text(p.comp, overflow: TextOverflow.ellipsis)),
                  DataCell(Text(p.profM.toStringAsFixed(2))),
                  DataCell(Text(_fmt(p.ftaLbf), style: TextStyle(color: colorFTA))),
                  DataCell(Text(_fmt(p.fteLbf), style: TextStyle(color: colorFTE))),
                  DataCell(Text(_fmt(p.ftvLbf), style: TextStyle(color: colorFTV))),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }
 
  String _fmt(double v) {
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(1);
  }
}
 