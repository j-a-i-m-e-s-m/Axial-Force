import 'package:flutter/material.dart';
import '../logic/force_calculator.dart';
 
export '../logic/force_calculator.dart' show TallyPoint, SartaComponente;
 
// ─────────────────────────────────────────────────────────────────────────────
//  MODELO DE FILA DEL FORMULARIO
// ─────────────────────────────────────────────────────────────────────────────
 
class SartaRow {
  final int htta;
  final String nombre;
  final double? od;
  final double? id;
  final double? longitud;
  final double? wu;
  final double? incl;
  const SartaRow({
    required this.htta,
    this.nombre = '',
    this.od,
    this.id,
    this.longitud,
    this.wu,
    this.incl,
  });
 
  SartaRow copyWith({
    String? nombre,
    double? od,
    double? id,
    double? longitud,
    double? wu,
    double? incl,
  }) {
    return SartaRow(
      htta:     htta,
      nombre:   nombre   ?? this.nombre,
      od:       od       ?? this.od,
      id:       id       ?? this.id,
      longitud: longitud ?? this.longitud,
      wu:       wu       ?? this.wu,
      incl:     incl     ?? this.incl,
    );
  }
 
  SartaComponente toComponente() => SartaComponente(
        nombre:   nombre.isEmpty ? 'Componente $htta' : nombre,
        od:       od       ?? 0.0,
        id:       id       ?? 0.0,
        longitud: longitud ?? 0.0,
        wu:       wu       ?? 0.0,
        incl:     incl     ?? 0.0,
      );
 
  bool get isCompleta =>
      od != null && id != null && longitud != null && wu != null;
}
 
// ─────────────────────────────────────────────────────────────────────────────
//  MODELO PARA LA GRÁFICA
// ─────────────────────────────────────────────────────────────────────────────
 
class ForcePoint {
  final double depth;
  final double fta;
  final double fte;
  final double ftv;
 
  const ForcePoint({
    required this.depth,
    required this.fta,
    required this.fte,
    required this.ftv,
  });
}
 
// ─────────────────────────────────────────────────────────────────────────────
//  PROVIDER PRINCIPAL
// ─────────────────────────────────────────────────────────────────────────────
 
class TrajectoryProvider extends ChangeNotifier {
  // ── Estado del formulario ─────────────────────────────────────────────────
  List<SartaRow> _rows = List.generate(4, (i) => SartaRow(htta: i + 1));
  List<SartaRow> get rows => _rows;
 
  /// Densidad del lodo en g/cc.
  double _mw = 1.0;
  double get mw => _mw;
 
  // ── Estado de resultados ──────────────────────────────────────────────────
  List<TallyPoint> _tally = [];
  List<TallyPoint> get tally => _tally;
 
  bool _isCalculated = false;
  bool get isCalculated => _isCalculated;
 
  String? _errorMsg;
  String? get errorMsg => _errorMsg;
 
  // ── Puntos para la gráfica ────────────────────────────────────────────────
  /// Puntos para la gráfica — filas cima (índice par: 0, 2, 4...)
  /// que corresponden a las filas con longitud real de cada componente.
  List<ForcePoint> get forcePoints => _tally
      .asMap()
      .entries
      .where((e) => e.key % 2 == 0) // índices pares = filas cima
      .map((e) => ForcePoint(
            depth: e.value.profM,
            fta:   e.value.ftaLbf,
            fte:   e.value.fteLbf,
            ftv:   e.value.ftvLbf,
          ))
      .toList();
 
  // ── Actualizar celda ─────────────────────────────────────────────────────
  void updateCell({
    required int rowIndex,
    required String field,
    required String value,
  }) {
    final double? v = double.tryParse(value);
    final row = _rows[rowIndex];
 
    _rows = List.from(_rows);
    _rows[rowIndex] = SartaRow(
      htta:     row.htta,
      nombre:   field == 'nombre'   ? value : row.nombre,
      od:       field == 'od'       ? v     : row.od,
      id:       field == 'id'       ? v     : row.id,
      longitud: field == 'longitud' ? v     : row.longitud,
      wu:       field == 'wu'       ? v     : row.wu,
      incl:     field == 'incl'     ? v     : row.incl,
    );
    notifyListeners();
  }
 
  /// Densidad del lodo en g/cc
  void updateMW(String value) {
    _mw = double.tryParse(value) ?? _mw;
    notifyListeners();
  }
 
  /// Densidad del lodo en PPG → convierte automáticamente a g/cc
  void updateMWppg(String value) {
    final ppg = double.tryParse(value);
    if (ppg != null) _mw = ppg / 8.33095;
    notifyListeners();
  }
 
  // ── Agregar / quitar filas ────────────────────────────────────────────────
  void addRow() {
    _rows = [..._rows, SartaRow(htta: _rows.length + 1)];
    notifyListeners();
  }
 
  /// Elimina la última fila (botón genérico)
  void removeLastRow() {
    if (_rows.length > 1) {
      _rows = _rows.sublist(0, _rows.length - 1);
      notifyListeners();
    }
  }
 
  /// Elimina una fila específica por su índice y renumera los HTTA
  void removeRow(int index) {
    if (_rows.length <= 1) return;
    final updated = List<SartaRow>.from(_rows)..removeAt(index);
    // Renumerar para que HTTA sea siempre consecutivo 1..n
    _rows = List.generate(
      updated.length,
      (i) => SartaRow(
        htta:     i + 1,
        nombre:   updated[i].nombre,
        od:       updated[i].od,
        id:       updated[i].id,
        longitud: updated[i].longitud,
        wu:       updated[i].wu,
        incl:     updated[i].incl,
      ),
    );
    notifyListeners();
  }
 
  // ── Calcular ──────────────────────────────────────────────────────────────
  void calcular() {
    _errorMsg = null;
 
    final componentes = _rows
        .where((r) => r.isCompleta)
        .map((r) => r.toComponente())
        .toList();
 
    if (componentes.isEmpty) {
      _errorMsg = 'Ingresa al menos un componente completo (OD, ID, LONG, Wu).';
      notifyListeners();
      return;
    }
 
    try {
      _tally = ForceCalculator.calcular(
        componentes: componentes,
        mw: _mw,
      );
      _isCalculated = true;
    } catch (e) {
      _errorMsg = 'Error en el cálculo: $e';
      _isCalculated = false;
    }
 
    notifyListeners();
  }
 
  // ── Reset ─────────────────────────────────────────────────────────────────
  void reset() {
    _rows = List.generate(4, (i) => SartaRow(htta: i + 1));
    _mw = 1.0;
    _tally = [];
    _isCalculated = false;
    _errorMsg = null;
    notifyListeners();
  }
}