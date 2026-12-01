import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../const/const.dart';
import '../providers/trajectory_provider.dart';

// Columnas de la tabla (sin CEDE)
const List<String> _colLabels = [
  'HTTA', 'OD\n(pulg)', 'ID\n(pulg)', 'LONG\n(m)', 'Wu\n(lb/ft)', 'INCL\n(°)', '',
];
const List<int> _colFlex = [1, 2, 2, 2, 2, 2, 1];
const List<String> _fields = ['od', 'id', 'longitud', 'wu', 'incl'];

class WebSectionSarta extends StatefulWidget {
  /// Callback que se llama tras calcular exitosamente
  final VoidCallback? onCalculated;

  const WebSectionSarta({super.key, this.onCalculated});

  @override
  State<WebSectionSarta> createState() => _WebSectionSartaState();
}

class _WebSectionSartaState extends State<WebSectionSarta> {
  // Mapa rowKey → 5 controllers
  final Map<int, List<TextEditingController>> _ctrlMap = {};
  final TextEditingController _mwCtrl = TextEditingController();

  List<TextEditingController> _getCtrls(int key) =>
      _ctrlMap.putIfAbsent(key, () => List.generate(5, (_) => TextEditingController()));

  void _prune(List<SartaRow> rows) {
    final active = rows.map((r) => r.htta).toSet();
    for (final k in _ctrlMap.keys.where((k) => !active.contains(k)).toList()) {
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
    _mwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TrajectoryProvider>(
      builder: (_, prov, _) {
        _prune(prov.rows);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Imagen de la tubería ───────────────────────────────────
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160, maxWidth: 700),
                child: Image.asset(
                  'assets/images/tuberia.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: gris_tanis,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: gris_borde),
                    ),
                    child: const Center(
                      child: Icon(Icons.precision_manufacturing,
                          size: 48, color: azul_tanis),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            Container(height: 3, color: amarillo_tanis),
            const SizedBox(height: 12),

            // ── Cabecera tabla ─────────────────────────────────────────
            _WebTableHeader(),

            // ── Filas ──────────────────────────────────────────────────
            ...prov.rows.asMap().entries.map((e) => _WebTableRow(
                  row: e.value,
                  index: e.key,
                  controllers: _getCtrls(e.value.htta),
                )),

            const SizedBox(height: 10),

            // ── Controles agregar/quitar ───────────────────────────────
            Row(
              children: [
                // Contador
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: azul_tanis.withValues(alpha:0.07),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: azul_tanis.withValues(alpha:0.2)),
                  ),
                  child: Text(
                    '${prov.rows.length} componente${prov.rows.length != 1 ? 's' : ''}',
                    style: GoogleFonts.montserrat(
                        color: azul_tanis, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
                const Spacer(),
                _WebBtn(
                  icon: Icons.refresh,
                  label: 'Limpiar',
                  color: Colors.grey.shade600,
                  onTap: () => _confirmReset(context, prov),
                ),
                const SizedBox(width: 8),
                _WebBtn(
                  icon: Icons.remove,
                  label: 'Quitar fila',
                  color: Colors.red.shade700,
                  onTap: () => prov.removeLastRow(),
                ),
                const SizedBox(width: 8),
                _WebBtn(
                  icon: Icons.add,
                  label: 'Agregar fila',
                  color: azul_tanis,
                  onTap: () => prov.addRow(),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),

            // ── Densidad del lodo ──────────────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: const BoxDecoration(
                    color: azul_tanis,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(6),
                      bottomLeft: Radius.circular(6),
                    ),
                  ),
                  child: Text(
                    'D. Lodo (g/cc)',
                    style: GoogleFonts.montserrat(
                        color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: TextField(
                    controller: _mwCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                    onChanged: (v) => prov.updateMW(v),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Ej: 1.0',
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(width: 24),

                // Botón CALCULAR
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azul_tanis,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.calculate, color: amarillo_tanis, size: 18),
                  label: Text(
                    'CALCULAR',
                    style: GoogleFonts.montserrat(
                        color: amarillo_tanis, fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  onPressed: () {
                    prov.calcular();
                    if (prov.errorMsg != null) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(prov.errorMsg!),
                        backgroundColor: Colors.red.shade700,
                      ));
                    } else {
                      widget.onCalculated?.call();
                    }
                  },
                ),
              ],
            ),

            // Error message
            if (prov.errorMsg != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(prov.errorMsg!,
                    style: const TextStyle(color: Colors.red, fontSize: 12)),
              ),
          ],
        );
      },
    );
  }

  void _confirmReset(BuildContext context, TrajectoryProvider prov) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('¿Limpiar sarta?',
            style: GoogleFonts.montserrat(color: azul_tanis, fontWeight: FontWeight.w700)),
        content: Text('Se borrarán todos los componentes y resultados.',
            style: GoogleFonts.montserrat(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () { prov.reset(); Navigator.pop(context); },
            child: Text('Limpiar', style: GoogleFonts.montserrat(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─── Encabezado de tabla ──────────────────────────────────────────────────────
class _WebTableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: azul_tanis,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: List.generate(_colLabels.length, (i) => Expanded(
          flex: _colFlex[i],
          child: Text(_colLabels[i],
              textAlign: TextAlign.center,
              style: tableHeaderStyle.copyWith(fontSize: 10)),
        )),
      ),
    );
  }
}

// ─── Fila de tabla ────────────────────────────────────────────────────────────
class _WebTableRow extends StatelessWidget {
  final SartaRow row;
  final int index;
  final List<TextEditingController> controllers;

  const _WebTableRow({required this.row, required this.index, required this.controllers});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: index % 2 == 0 ? Colors.white : gris_tanis,
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
      child: Row(
        children: [
          // HTTA
          Expanded(
            flex: _colFlex[0],
            child: Center(
              child: Text('${row.htta}',
                  style: GoogleFonts.montserrat(
                      color: azul_tanis, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ),
          // Celdas editables
          ...List.generate(5, (fi) => Expanded(
            flex: _colFlex[fi + 1],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: _WebCell(
                controller: controllers[fi],
                onChanged: (v) => context.read<TrajectoryProvider>()
                    .updateCell(rowIndex: index, field: _fields[fi], value: v),
              ),
            ),
          )),
          // Botón eliminar
          Expanded(
            flex: _colFlex[6],
            child: Center(
              child: IconButton(
                icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                onPressed: () => context.read<TrajectoryProvider>().removeRow(index),
                splashRadius: 16,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Celda numérica ───────────────────────────────────────────────────────────
class _WebCell extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _WebCell({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 11, color: Colors.black87),
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]'))],
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: gris_borde)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: azul_tanis, width: 1.5)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: gris_borde)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}

// ─── Botón de acción ──────────────────────────────────────────────────────────
class _WebBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _WebBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha:0.09),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha:0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: GoogleFonts.montserrat(
                    color: color, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}