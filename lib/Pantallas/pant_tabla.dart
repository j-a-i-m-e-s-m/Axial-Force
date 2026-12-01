import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
 
import '../const/const.dart';
import '../providers/trajectory_provider.dart';
 
class TablaScreen extends StatelessWidget {
  const TablaScreen({super.key});
 
  // ── Exportar Excel ─────────────────────────────────────────────────────────
  Future<void> _downloadExcel(
      BuildContext context, List<TallyPoint> tally) async {
    if (tally.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay datos para exportar')),
      );
      return;
    }
 
    String fileName = 'sarta_fuerzas.xlsx';
    final ctrl = TextEditingController(text: fileName);
 
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Nombre del archivo',
            style: GoogleFonts.montserrat(
                color: azul_tanis, fontWeight: FontWeight.w700)),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: azul_tanis),
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                fileName = ctrl.text.trim();
                if (!fileName.endsWith('.xlsx')) fileName += '.xlsx';
              }
              Navigator.pop(context);
            },
            child: Text('Aceptar',
                style: GoogleFonts.montserrat(color: Colors.white)),
          ),
        ],
      ),
    );
 
    final excel = Excel.createExcel();
    final Sheet sheet = excel['Sarta'];
 
    const headers = [
      'HTTA', 'TIPO', 'PROF (m)',
      'PESO SEC (lb)', 'FTA (lbf)', 'FTE (lbf)',
      'PH (psi)', 'BF (lbf)', 'FTV (lbf)',
    ];
    for (int i = 0; i < headers.length; i++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = TextCellValue(headers[i]);
    }
    for (int r = 0; r < tally.length; r++) {
      final p = tally[r];
      final vals = [
        p.comp, p.longM > 0 ? 'Cima' : 'Base',
        p.profM.toStringAsFixed(2),
        p.pesoSec.toStringAsFixed(2),
        p.ftaLbf.toStringAsFixed(0),
        p.fteLbf.toStringAsFixed(0),
        p.phPsi.toStringAsFixed(0),
        p.bf.toStringAsFixed(0),
        p.ftvLbf.toStringAsFixed(0),
      ];
      for (int c = 0; c < vals.length; c++) {
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1))
            .value = TextCellValue(vals[c]);
      }
    }
 
    try {
      String? dir = await FilePicker.platform
          .getDirectoryPath(dialogTitle: 'Selecciona carpeta');
      String path;
      if (dir == null) {
        final d = Platform.isAndroid || Platform.isIOS
            ? await getTemporaryDirectory()
            : await getApplicationDocumentsDirectory();
        path = '${d.path}/$fileName';
      } else {
        path = '$dir/$fileName';
      }
      await File(path).writeAsBytes(excel.encode()!);
      if (Platform.isAndroid || Platform.isIOS) {
        await Share.shareXFiles([XFile(path)], text: 'Sarta de perforación');
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Guardado en: $path')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')));
      }
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: azul_tanis,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'DATOS TABULADOS',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          Consumer<TrajectoryProvider>(
            builder: (_, prov,_) => IconButton(
              icon: const Icon(Icons.download, color: amarillo_tanis),
              tooltip: 'Exportar Excel',
              onPressed: prov.tally.isEmpty
                  ? null
                  : () => _downloadExcel(context, prov.tally),
            ),
          ),
        ],
      ),
      body: Consumer<TrajectoryProvider>(
        builder: (_, prov, _) {
          if (!prov.isCalculated || prov.tally.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.table_chart_outlined,
                      size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('Sin datos calculados',
                      style: GoogleFonts.montserrat(
                          color: Colors.grey.shade500,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('Ingresa los datos de la sarta\ny presiona DETERMINAR.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                          color: Colors.grey.shade400, fontSize: 12)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: azul_tanis,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                    ),
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 16),
                    label: Text('Volver a la sarta',
                        style: GoogleFonts.montserrat(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            );
          }
 
          // ── Encabezado + filas en el MISMO scroll horizontal ──────────
          return Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: DataTable(
                  headingRowHeight: 48,
                  dataRowMinHeight: 36,
                  dataRowMaxHeight: 36,
                  columnSpacing: 16,
                  dividerThickness: 0.5,
                  // Encabezado azul TANIS
                  headingRowColor: WidgetStateProperty.all(azul_tanis),
                  // Filas alternas
                  dataRowColor: WidgetStateProperty.resolveWith((states) =>
                      null),
                  columns: [
                    _col('HTTA'),
                    _col('POS'),
                    _col('PROF\n(m)'),
                    _col('PESO SEC\n(lb)'),
                    _col('FTA\n(lbf)'),
                    _col('FTE\n(lbf)'),
                    _col('PH\n(psi)'),
                    _col('BF\n(lbf)'),
                    _col('FTV\n(lbf)'),
                  ],
                  rows: prov.tally.asMap().entries.map((e) {
                    final i = e.key;
                    final p = e.value;
                    final isCima = p.longM > 0;
                    final bg = i % 2 == 0 ? Colors.white : gris_tanis;
                    return DataRow(
                      color: WidgetStateProperty.all(bg),
                      cells: [
                        _cell(p.comp,
                            color: isCima ? azul_tanis : Colors.black45,
                            bold: isCima),
                        _cell(isCima ? 'Cima' : 'Base',
                            color: isCima ? azul_tanis : Colors.black45,
                            bold: isCima),
                        _cell(p.profM.toStringAsFixed(2)),
                        _cell(_fmt(p.pesoSec)),
                        _cell(_fmt(p.ftaLbf), color: colorFTA, bold: isCima),
                        _cell(_fmt(p.fteLbf), color: colorFTE, bold: isCima),
                        _cell(_fmt(p.phPsi)),
                        _cell(_fmt(p.bf)),
                        _cell(_fmt(p.ftvLbf), color: colorFTV, bold: isCima),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
 
  DataColumn _col(String label) => DataColumn(
        label: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
      );
 
  DataCell _cell(String value, {Color? color, bool bold = false}) => DataCell(
        Text(
          value,
          style: GoogleFonts.montserrat(
            fontSize: 10,
            color: color ?? Colors.black87,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      );
 
  String _fmt(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}
 