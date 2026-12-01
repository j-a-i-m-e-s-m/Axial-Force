
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:google_fonts/google_fonts.dart';
 
// import '../const/const.dart';
// import '../providers/trajectory_provider.dart';
// import '../widgets/side_menu_widget.dart';
 
// // ═════════════════════════════════════════════════════════════════════════════
// //  PANTALLA PRINCIPAL
// // ═════════════════════════════════════════════════════════════════════════════
// class MainScreen extends StatelessWidget {
//   const MainScreen({super.key});
 
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: azul_tanis,
//         title: Text(
//           'SARTA DE PERFORACIÓN',
//           style: GoogleFonts.montserrat(
//             color: Colors.white,
//             fontWeight: FontWeight.w700,
//             fontSize: 14,
//             letterSpacing: 1.2,
//           ),
//         ),
//         leading: Builder(
//           builder: (ctx) => IconButton(
//             icon: const Icon(Icons.menu, color: Colors.white),
//             onPressed: () => Scaffold.of(ctx).openDrawer(),
//           ),
//         ),
//         actions: [
//           Consumer<TrajectoryProvider>(
//             builder: (_, prov, __) => TextButton.icon(
//               onPressed: () {
//                 prov.calcular();
//                 if (prov.errorMsg == null) {
//                   Navigator.pushNamed(context, '/graficos');
//                 } else {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       content: Text(prov.errorMsg!),
//                       backgroundColor: Colors.red.shade700,
//                     ),
//                   );
//                 }
//               },
//               icon: const Icon(Icons.calculate, color: amarillo_tanis, size: 18),
//               label: Text(
//                 'DETERMINAR',
//                 style: GoogleFonts.montserrat(
//                   color: amarillo_tanis,
//                   fontWeight: FontWeight.w700,
//                   fontSize: 12,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       drawer: const SideMenuWidget(),
//       body: const _MainBody(),
//     );
//   }
// }
 
// // ═════════════════════════════════════════════════════════════════════════════
// //  CUERPO PRINCIPAL
// // ═════════════════════════════════════════════════════════════════════════════
// class _MainBody extends StatelessWidget {
//   const _MainBody();
 
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Column(
//         children: [
//           // ── Imagen de la tubería ───────────────────────────────────────
//           Container(
//             color: Colors.white,
//             width: double.infinity,
//             constraints: const BoxConstraints(maxHeight: 150),
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             child: Image.asset(
//               'assets/images/tuberia.png',
//               fit: BoxFit.contain,
//               errorBuilder: (_, __, ___) => const _TuberiaPlaceholder(),
//             ),
//           ),
 
//           Container(height: 3, color: amarillo_tanis),
 
//           // ── Tabla dinámica ─────────────────────────────────────────────
//           const Expanded(child: _SartaTable()),
 
//           // ── Densidad del lodo ──────────────────────────────────────────
//           const _DFluido(),
//         ],
//       ),
//     );
//   }
// }
 
// // ═════════════════════════════════════════════════════════════════════════════
// //  TABLA DINÁMICA
// //  Usa un ScrollController para que la cabecera quede fija y las filas
// //  sean scrollables. Los TextEditingControllers viven en _SartaTableState
// //  indexados por el ID único de cada SartaRow, así nunca se mezclan aunque
// //  el usuario agregue, quite o reordene filas.
// // ═════════════════════════════════════════════════════════════════════════════
 
// // Columnas de la tabla
// const List<String> _colLabels = [
//   'HTTA', 'OD\n(pulg)', 'ID\n(pulg)', 'LONG\n(m)', 'Wu\n(lb/ft)', 'INCL\n(°)', '',
// ];
// const List<int> _colFlex = [1, 2, 2, 2, 2, 2, 1];
 
// // Campos del provider para cada columna editable (índice 1..5)
// const List<String> _fields = ['od', 'id', 'longitud', 'wu', 'incl'];
 
// class _SartaTable extends StatefulWidget {
//   const _SartaTable();
 
//   @override
//   State<_SartaTable> createState() => _SartaTableState();
// }
 
// class _SartaTableState extends State<_SartaTable> {
//   // Mapa: rowKey → lista de 5 controllers (od, id, long, wu, incl)
//   final Map<int, List<TextEditingController>> _ctrlMap = {};
 
//   List<TextEditingController> _getControllers(int rowKey) {
//     return _ctrlMap.putIfAbsent(
//       rowKey,
//       () => List.generate(5, (_) => TextEditingController()),
//     );
//   }
 
//   void _pruneControllers(List<SartaRow> rows) {
//     final activeKeys = rows.map((r) => r.htta).toSet();
//     final toRemove = _ctrlMap.keys.where((k) => !activeKeys.contains(k)).toList();
//     for (final k in toRemove) {
//       for (final c in _ctrlMap[k]!) {
//         c.dispose();
//       }
//       _ctrlMap.remove(k);
//     }
//   }
 
//   @override
//   void dispose() {
//     for (final ctrls in _ctrlMap.values) {
//       for (final c in ctrls) {
//         c.dispose();
//       }
//     }
//     super.dispose();
//   }
 
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<TrajectoryProvider>(
//       builder: (_, prov, __) {
//         _pruneControllers(prov.rows);
 
//         return Column(
//           children: [
//             // ── Cabecera fija ────────────────────────────────────────────
//             _TableHeader(),
 
//             // ── Filas scrollables ────────────────────────────────────────
//             Expanded(
//               child: ListView.builder(
//                 itemCount: prov.rows.length,
//                 itemBuilder: (ctx, i) {
//                   final row = prov.rows[i];
//                   final ctrls = _getControllers(row.htta);
//                   return _TableRow(
//                     row: row,
//                     index: i,
//                     controllers: ctrls,
//                   );
//                 },
//               ),
//             ),
 
//             // ── Barra inferior: contador + botones ───────────────────────
//             _BottomBar(rowCount: prov.rows.length),
//           ],
//         );
//       },
//     );
//   }
// }
 
// // ─── Encabezado fijo ─────────────────────────────────────────────────────────
// class _TableHeader extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: azul_tanis,
//       padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
//       child: Row(
//         children: List.generate(_colLabels.length, (i) {
//           return Expanded(
//             flex: _colFlex[i],
//             child: Text(
//               _colLabels[i],
//               textAlign: TextAlign.center,
//               style: tableHeaderStyle.copyWith(fontSize: 9),
//             ),
//           );
//         }),
//       ),
//     );
//   }
// }
 
// // ─── Fila dinámica ───────────────────────────────────────────────────────────
// class _TableRow extends StatelessWidget {
//   final SartaRow row;
//   final int index;
//   final List<TextEditingController> controllers; // 5 controllers estables
 
//   const _TableRow({
//     required this.row,
//     required this.index,
//     required this.controllers,
//   });
 
//   @override
//   Widget build(BuildContext context) {
//     final isEven = index % 2 == 0;
 
//     return Container(
//       color: isEven ? Colors.white : gris_tanis,
//       padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
//       child: Row(
//         children: [
//           // ── HTTA (número de componente) ──────────────────────────────
//           Expanded(
//             flex: _colFlex[0],
//             child: Center(
//               child: Text(
//                 '${row.htta}',
//                 style: GoogleFonts.montserrat(
//                   color: azul_tanis,
//                   fontWeight: FontWeight.w700,
//                   fontSize: 11,
//                 ),
//               ),
//             ),
//           ),
 
//           // ── Celdas editables: OD, ID, LONG, Wu, INCL ───────────────
//           ...List.generate(5, (fi) {
//             return Expanded(
//               flex: _colFlex[fi + 1],
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
//                 child: _NumericCell(
//                   controller: controllers[fi],
//                   onChanged: (val) {
//                     context.read<TrajectoryProvider>().updateCell(
//                           rowIndex: index,
//                           field: _fields[fi],
//                           value: val,
//                         );
//                   },
//                 ),
//               ),
//             );
//           }),
 
//           // ── Botón eliminar fila individual ───────────────────────────
//           Expanded(
//             flex: _colFlex[6],
//             child: Center(
//               child: GestureDetector(
//                 onTap: () =>
//                     context.read<TrajectoryProvider>().removeRow(index),
//                 child: const Icon(
//                   Icons.delete_outline,
//                   size: 16,
//                   color: Colors.red,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
 
// // ─── Celda numérica ──────────────────────────────────────────────────────────
// class _NumericCell extends StatelessWidget {
//   final TextEditingController controller;
//   final ValueChanged<String> onChanged;
 
//   const _NumericCell({
//     required this.controller,
//     required this.onChanged,
//   });
 
//   @override
//   Widget build(BuildContext context) {
//     return TextField(
//       controller: controller,
//       onChanged: onChanged,
//       textAlign: TextAlign.center,
//       style: const TextStyle(fontSize: 10, color: Colors.black87),
//       keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
//       inputFormatters: [
//         FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
//       ],
//       decoration: InputDecoration(
//         isDense: true,
//         contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(4),
//           borderSide: BorderSide(color: gris_borde),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(4),
//           borderSide: const BorderSide(color: azul_tanis, width: 1.5),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(4),
//           borderSide: BorderSide(color: gris_borde),
//         ),
//         fillColor: Colors.white,
//         filled: true,
//       ),
//     );
//   }
// }
 
// // ─── Barra inferior: contador de filas + agregar ─────────────────────────────
// class _BottomBar extends StatelessWidget {
//   final int rowCount;
//   const _BottomBar({required this.rowCount});
 
//   @override
//   Widget build(BuildContext context) {
//     final prov = context.read<TrajectoryProvider>();
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       child: Row(
//         children: [
//           // Contador
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//             decoration: BoxDecoration(
//               color: azul_tanis.withOpacity(0.08),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(color: azul_tanis.withOpacity(0.2)),
//             ),
//             child: Text(
//               '$rowCount componente${rowCount != 1 ? 's' : ''}',
//               style: GoogleFonts.montserrat(
//                 color: azul_tanis,
//                 fontSize: 11,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
 
//           const Spacer(),
 
//           // Botón limpiar todo
//           _BarBtn(
//             icon: Icons.refresh,
//             label: 'Limpiar',
//             color: Colors.grey.shade600,
//             onTap: () => _confirmReset(context, prov),
//           ),
 
//           const SizedBox(width: 8),
 
//           // Botón agregar fila
//           _BarBtn(
//             icon: Icons.add,
//             label: 'Agregar',
//             color: azul_tanis,
//             onTap: () => prov.addRow(),
//           ),
//         ],
//       ),
//     );
//   }
 
//   void _confirmReset(BuildContext context, TrajectoryProvider prov) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text(
//           '¿Limpiar sarta?',
//           style: GoogleFonts.montserrat(
//               color: azul_tanis, fontWeight: FontWeight.w700),
//         ),
//         content: Text(
//           'Se borrarán todos los componentes y resultados.',
//           style: GoogleFonts.montserrat(fontSize: 13),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancelar'),
//           ),
//           ElevatedButton(
//             style:
//                 ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
//             onPressed: () {
//               prov.reset();
//               Navigator.pop(context);
//             },
//             child: Text(
//               'Limpiar',
//               style: GoogleFonts.montserrat(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
 
// class _BarBtn extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final Color color;
//   final VoidCallback onTap;
 
//   const _BarBtn({
//     required this.icon,
//     required this.label,
//     required this.color,
//     required this.onTap,
//   });
 
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(6),
//           border: Border.all(color: color.withOpacity(0.4)),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, size: 14, color: color),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               style: GoogleFonts.montserrat(
//                   color: color, fontSize: 11, fontWeight: FontWeight.w600),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
 
// // ═════════════════════════════════════════════════════════════════════════════
// //  CAMPO DENSIDAD DEL LODO (g/cc)
// // ═════════════════════════════════════════════════════════════════════════════
// class _DFluido extends StatefulWidget {
//   const _DFluido();
 
//   @override
//   State<_DFluido> createState() => _DFluidoState();
// }
 
// class _DFluidoState extends State<_DFluido> {
//   final _ctrl = TextEditingController();
 
//   @override
//   void dispose() {
//     _ctrl.dispose();
//     super.dispose();
//   }
 
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
//       child: Row(
//         children: [
//           // Etiqueta
//           Container(
//             width: 100,
//             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
//             decoration: const BoxDecoration(
//               color: azul_tanis,
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(6),
//                 bottomLeft: Radius.circular(6),
//               ),
//             ),
//             child: Text(
//               'D. Lodo\n(g/cc)',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.montserrat(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 11,
//               ),
//             ),
//           ),
 
//           // Input
//           Expanded(
//             child: TextField(
//               controller: _ctrl,
//               keyboardType: const TextInputType.numberWithOptions(decimal: true),
//               inputFormatters: [
//                 FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
//               ],
//               onChanged: (v) =>
//                   context.read<TrajectoryProvider>().updateMW(v),
//               style: const TextStyle(fontSize: 13, color: Colors.black87),
//               decoration: InputDecoration(
//                 hintText: 'Ej: 1.0',
//                 hintStyle:
//                     TextStyle(color: Colors.grey.shade400, fontSize: 11),
//                 border: const OutlineInputBorder(
//                   borderRadius: BorderRadius.only(
//                     topRight: Radius.circular(6),
//                     bottomRight: Radius.circular(6),
//                   ),
//                   borderSide: BorderSide(color: azul_tanis),
//                 ),
//                 focusedBorder: const OutlineInputBorder(
//                   borderRadius: BorderRadius.only(
//                     topRight: Radius.circular(6),
//                     bottomRight: Radius.circular(6),
//                   ),
//                   borderSide: BorderSide(color: azul_tanis, width: 2),
//                 ),
//                 isDense: true,
//                 contentPadding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 filled: true,
//                 fillColor: Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
 
// // ═════════════════════════════════════════════════════════════════════════════
// //  PLACEHOLDER IMAGEN
// // ═════════════════════════════════════════════════════════════════════════════
// class _TuberiaPlaceholder extends StatelessWidget {
//   const _TuberiaPlaceholder();
 
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: gris_tanis,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: gris_borde),
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.precision_manufacturing,
//               color: azul_tanis, size: 36),
//           const SizedBox(height: 4),
//           Text(
//             'Diagrama de tubería',
//             style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
//           ),
//         ],
//       ),
//     );
//   }
// }
////////////////////////////////////////////////////////
library;


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
 
import '../const/const.dart';
import '../providers/trajectory_provider.dart';
import '../widgets/side_menu_widget.dart';
 
// ═════════════════════════════════════════════════════════════════════════════
//  PANTALLA PRINCIPAL
// ═════════════════════════════════════════════════════════════════════════════
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: azul_tanis,
        title: Text(
          'SARTA DE PERFORACIÓN',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 1.2,
          ),
        ),
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        actions: const [],
      ),
      drawer: const SideMenuWidget(),
      body: const _MainBody(),
    );
  }
}
 
// ═════════════════════════════════════════════════════════════════════════════
//  CUERPO PRINCIPAL
// ═════════════════════════════════════════════════════════════════════════════
class _MainBody extends StatelessWidget {
  const _MainBody();
 
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // ── Imagen de la tubería ───────────────────────────────────────
          Container(
            color: Colors.white,
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Image.asset(
              'assets/images/tuberia.png',
              fit: BoxFit.contain,
              errorBuilder: (_, _,_) => const _TuberiaPlaceholder(),
            ),
          ),
 
          Container(height: 3, color: amarillo_tanis),
 
          // ── Tabla dinámica ─────────────────────────────────────────────
          const Expanded(child: _SartaTable()),
 
          // ── Densidad del lodo ──────────────────────────────────────────
          const _DFluido(),
        ],
      ),
    );
  }
}
 
// ═════════════════════════════════════════════════════════════════════════════
//  TABLA DINÁMICA
//  Usa un ScrollController para que la cabecera quede fija y las filas
//  sean scrollables. Los TextEditingControllers viven en _SartaTableState
//  indexados por el ID único de cada SartaRow, así nunca se mezclan aunque
//  el usuario agregue, quite o reordene filas.
// ═════════════════════════════════════════════════════════════════════════════
 
// Columnas de la tabla
const List<String> _colLabels = [
  'HTTA', 'OD\n(pulg)', 'ID\n(pulg)', 'LONG\n(m)', 'Wu\n(lb/ft)', 'INCL\n(°)', '',
];
const List<int> _colFlex = [1, 2, 2, 2, 2, 2, 1];
 
// Campos del provider para cada columna editable (índice 1..5)
const List<String> _fields = ['od', 'id', 'longitud', 'wu', 'incl'];
 
class _SartaTable extends StatefulWidget {
  const _SartaTable();
 
  @override
  State<_SartaTable> createState() => _SartaTableState();
}
 
class _SartaTableState extends State<_SartaTable> {
  // Mapa: rowKey → lista de 5 controllers (od, id, long, wu, incl)
  final Map<int, List<TextEditingController>> _ctrlMap = {};
 
  List<TextEditingController> _getControllers(int rowKey) {
    return _ctrlMap.putIfAbsent(
      rowKey,
      () => List.generate(5, (_) => TextEditingController()),
    );
  }
 
  void _pruneControllers(List<SartaRow> rows) {
    final activeKeys = rows.map((r) => r.htta).toSet();
    final toRemove = _ctrlMap.keys.where((k) => !activeKeys.contains(k)).toList();
    for (final k in toRemove) {
      for (final c in _ctrlMap[k]!) {
        c.dispose();
      }
      _ctrlMap.remove(k);
    }
  }
 
  @override
  void dispose() {
    for (final ctrls in _ctrlMap.values) {
      for (final c in ctrls) {
        c.dispose();
      }
    }
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return Consumer<TrajectoryProvider>(
      builder: (_, prov, _) {
        _pruneControllers(prov.rows);
 
        return Column(
          children: [
            // ── Cabecera fija ────────────────────────────────────────────
            _TableHeader(),
 
            // ── Filas scrollables ────────────────────────────────────────
            Expanded(
              child: ListView.builder(
                itemCount: prov.rows.length,
                itemBuilder: (ctx, i) {
                  final row = prov.rows[i];
                  final ctrls = _getControllers(row.htta);
                  return _TableRow(
                    row: row,
                    index: i,
                    controllers: ctrls,
                  );
                },
              ),
            ),
 
            // ── Barra inferior: contador + botones ───────────────────────
            _BottomBar(rowCount: prov.rows.length),
          ],
        );
      },
    );
  }
}
 
// ─── Encabezado fijo ─────────────────────────────────────────────────────────
class _TableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: azul_tanis,
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
      child: Row(
        children: List.generate(_colLabels.length, (i) {
          return Expanded(
            flex: _colFlex[i],
            child: Text(
              _colLabels[i],
              textAlign: TextAlign.center,
              style: tableHeaderStyle.copyWith(fontSize: 9),
            ),
          );
        }),
      ),
    );
  }
}
 
// ─── Fila dinámica ───────────────────────────────────────────────────────────
class _TableRow extends StatelessWidget {
  final SartaRow row;
  final int index;
  final List<TextEditingController> controllers; // 5 controllers estables
 
  const _TableRow({
    required this.row,
    required this.index,
    required this.controllers,
  });
 
  @override
  Widget build(BuildContext context) {
    final isEven = index % 2 == 0;
 
    return Container(
      color: isEven ? Colors.white : gris_tanis,
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      child: Row(
        children: [
          // ── HTTA (número de componente) ──────────────────────────────
          Expanded(
            flex: _colFlex[0],
            child: Center(
              child: Text(
                '${row.htta}',
                style: GoogleFonts.montserrat(
                  color: azul_tanis,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ),
 
          // ── Celdas editables: OD, ID, LONG, Wu, INCL ───────────────
          ...List.generate(5, (fi) {
            return Expanded(
              flex: _colFlex[fi + 1],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                child: _NumericCell(
                  controller: controllers[fi],
                  hint: fi == 4 ? '0' : null, // INCL opcional, default 0°
                  onChanged: (val) {
                    // Soporta fracciones: '8 1/2' → 8.5
                    final parsed = parseFraction(val);
                    context.read<TrajectoryProvider>().updateCell(
                          rowIndex: index,
                          field: _fields[fi],
                          value: parsed != null ? parsed.toString() : val,
                        );
                  },
                ),
              ),
            );
          }),
 
          // ── Botón eliminar fila individual ───────────────────────────
          Expanded(
            flex: _colFlex[6],
            child: Center(
              child: GestureDetector(
                onTap: () =>
                    context.read<TrajectoryProvider>().removeRow(index),
                child: const Icon(
                  Icons.delete_outline,
                  size: 16,
                  color: Colors.red,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
 
// ─── Parser de fracciones ─────────────────────────────────────────────────────
// Acepta: "8.5", "8 1/2", "5 5/8", "1/2"
double? parseFraction(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;
 
  // Intento directo como decimal
  final direct = double.tryParse(s);
  if (direct != null) return direct;
 
  // Formato "entero fracción" → "8 1/2"
  final spaceSlash = RegExp(r'^(\d+)\s+(\d+)/(\d+)$');
  final m1 = spaceSlash.firstMatch(s);
  if (m1 != null) {
    final whole = double.parse(m1.group(1)!);
    final num   = double.parse(m1.group(2)!);
    final den   = double.parse(m1.group(3)!);
    if (den == 0) return null;
    return whole + num / den;
  }
 
  // Formato solo fracción → "1/2"
  final slashOnly = RegExp(r'^(\d+)/(\d+)$');
  final m2 = slashOnly.firstMatch(s);
  if (m2 != null) {
    final num = double.parse(m2.group(1)!);
    final den = double.parse(m2.group(2)!);
    if (den == 0) return null;
    return num / den;
  }
 
  return null;
}
 
// ─── Celda numérica ──────────────────────────────────────────────────────────
class _NumericCell extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? hint;
 
  const _NumericCell({
    required this.controller,
    required this.onChanged,
    this.hint,
  });
 
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 10, color: Colors.black87),
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      inputFormatters: [
        // Acepta dígitos, punto, guión, espacio y slash para fracciones: 8 1/2
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-\s/]')),
      ],
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: TextStyle(fontSize: 9, color: Colors.grey.shade400),
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: gris_borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: azul_tanis, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: gris_borde),
        ),
        fillColor: Colors.white,
        filled: true,
      ),
    );
  }
}
 
// ─── Barra inferior: contador de filas + agregar ─────────────────────────────
class _BottomBar extends StatelessWidget {
  final int rowCount;
  const _BottomBar({required this.rowCount});
 
  @override
  Widget build(BuildContext context) {
    final prov = context.read<TrajectoryProvider>();
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Nivel 1: contador ────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: azul_tanis.withValues(alpha:0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: azul_tanis.withValues(alpha:0.2)),
                ),
                child: Text(
                  '$rowCount componente${rowCount != 1 ? 's' : ''}',
                  style: GoogleFonts.montserrat(
                    color: azul_tanis,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
 
          const SizedBox(height: 6),
 
          // ── Nivel 2: Limpiar · Agregar · Determinar ───────────────────
          Row(
            children: [
              // Limpiar
              Expanded(
                child: _BarBtn(
                  icon: Icons.refresh,
                  label: 'Limpiar',
                  color: Colors.grey.shade600,
                  onTap: () => _confirmReset(context, prov),
                ),
              ),
 
              const SizedBox(width: 6),
 
              // Agregar
              Expanded(
                child: _BarBtn(
                  icon: Icons.add,
                  label: 'Agregar',
                  color: azul_tanis,
                  onTap: () => prov.addRow(),
                ),
              ),
 
              const SizedBox(width: 6),
 
              // Determinar
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    prov.calcular();
                    if (prov.errorMsg != null) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(prov.errorMsg!),
                        backgroundColor: Colors.red.shade700,
                      ));
                    } else {
                      Navigator.pushNamed(context, '/graficos');
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: amarillo_tanis,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: amarillo_tanis.withValues(alpha:0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.calculate, size: 14, color: azul_tanis),
                        const SizedBox(width: 4),
                        Text(
                          'Determinar',
                          style: GoogleFonts.montserrat(
                            color: azul_tanis,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
 
  void _confirmReset(BuildContext context, TrajectoryProvider prov) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          '¿Limpiar sarta?',
          style: GoogleFonts.montserrat(
              color: azul_tanis, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Se borrarán todos los componentes y resultados.',
          style: GoogleFonts.montserrat(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              prov.reset();
              Navigator.pop(context);
            },
            child: Text(
              'Limpiar',
              style: GoogleFonts.montserrat(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
 
class _BarBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
 
  const _BarBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha:0.4)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.montserrat(
                  color: color, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
 
// ═════════════════════════════════════════════════════════════════════════════
//  CAMPO DENSIDAD DEL LODO (g/cc)
// ═════════════════════════════════════════════════════════════════════════════
class _DFluido extends StatefulWidget {
  const _DFluido();
 
  @override
  State<_DFluido> createState() => _DFluidoState();
}
 
class _DFluidoState extends State<_DFluido> {
  final _ctrl = TextEditingController();
 
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Row(
        children: [
          // Etiqueta
          Container(
            width: 100,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: const BoxDecoration(
              color: azul_tanis,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(6),
                bottomLeft: Radius.circular(6),
              ),
            ),
            child: Text(
              'D. Lodo\n(g/cc)',
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
 
          // Input
          Expanded(
            child: TextField(
              controller: _ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              onChanged: (v) =>
                  context.read<TrajectoryProvider>().updateMW(v),
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Ej: 1.0',
                hintStyle:
                    TextStyle(color: Colors.grey.shade400, fontSize: 11),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(6),
                    bottomRight: Radius.circular(6),
                  ),
                  borderSide: BorderSide(color: azul_tanis),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(6),
                    bottomRight: Radius.circular(6),
                  ),
                  borderSide: BorderSide(color: azul_tanis, width: 2),
                ),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
 
// ═════════════════════════════════════════════════════════════════════════════
//  PLACEHOLDER IMAGEN
// ═════════════════════════════════════════════════════════════════════════════
class _TuberiaPlaceholder extends StatelessWidget {
  const _TuberiaPlaceholder();
 
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: gris_tanis,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: gris_borde),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.precision_manufacturing,
              color: azul_tanis, size: 36),
          const SizedBox(height: 4),
          Text(
            'Diagrama de tubería',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
 