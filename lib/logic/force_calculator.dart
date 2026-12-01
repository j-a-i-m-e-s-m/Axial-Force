import 'dart:math';
 
// ─────────────────────────────────────────────────────────────────────────────
//  MODELOS DE ENTRADA Y SALIDA
// ─────────────────────────────────────────────────────────────────────────────
 
/// Componente de la sarta tal como lo ingresa el usuario en el formulario.
/// Orden: superficie (índice 0) → fondo (último índice).
class SartaComponente {
  final String nombre;
  final double od;       // Diámetro externo  (pulg)
  final double id;       // Diámetro interno  (pulg)
  final double longitud; // Longitud          (metros)
  final double wu;       // Peso nominal      (lb/ft)
  final double incl;     // Inclinación       (grados)
 
  const SartaComponente({
    required this.nombre,
    required this.od,
    required this.id,
    required this.longitud,
    required this.wu,
    this.incl = 0.0,
  });
}
 
/// Fila del tally expandido (dos filas por componente).
/// - Fila "cima" (C): longitud real del componente.
/// - Fila "base" (B): longitud = 0, simula la base del componente.
class TallyPoint {
  final String comp;       // Nombre del componente
  final double od;         // pulg
  final double id;         // pulg
  final double longM;      // m   (0 en fila base)
  final double longFt;     // ft  (0 en fila base)
  final double wu;         // lb/ft
  final double incl;       // grados
  final double pesoSec;    // lb   — peso de la sección
  final double ftaLbf;     // lbf  — Fuerza en el Aire
  final double fteLbf;     // lbf  — Fuerza Efectiva
  final double profM;      // m    — profundidad acumulada
  final double phPsi;      // psi  — presión hidrostática
  final double aIn2;       // in²  — área transversal
  final double deltaA;     // in²  — delta de área con siguiente fila
  final double bf;         // lbf  — fuerza de empuje
  final double ftvLbf;     // lbf  — Fuerza Verdadera
 
  const TallyPoint({
    required this.comp,
    required this.od,
    required this.id,
    required this.longM,
    required this.longFt,
    required this.wu,
    required this.incl,
    required this.pesoSec,
    required this.ftaLbf,
    required this.fteLbf,
    required this.profM,
    required this.phPsi,
    required this.aIn2,
    required this.deltaA,
    required this.bf,
    required this.ftvLbf,
  });
}
 
// ─────────────────────────────────────────────────────────────────────────────
//  CALCULADORA — traducción fiel del script Python
// ─────────────────────────────────────────────────────────────────────────────
 
class ForceCalculator {
  static const double _mToFt    = 3.28084;
  static const double _phFactor = 1.422;
 
  /// Calcula el tally completo a partir de los componentes y la densidad del lodo.
  ///
  /// [componentes] — lista de superficie (índice 0) a fondo (último).
  /// [mw]          — densidad del lodo en g/cc.
  ///
  /// Retorna la lista de [TallyPoint] en el mismo orden que el script Python:
  /// superficie → fondo, con pares (cima, base) por cada componente.
  static List<TallyPoint> calcular({
    required List<SartaComponente> componentes,
    required double mw,
  }) {
    final int n = componentes.length;
    if (n == 0) return [];
 
    final double ff = 1.0 - (mw / 7.856);
 
    // ── Paso 1: expandir — igual que el loop Python ───────────────────────
    // Por cada componente: primero la fila con longitud real (cima),
    // luego la fila con longitud 0 (base).
    final int total = n * 2;
 
    final List<String> comps   = List.filled(total, '');
    final List<double> ods     = List.filled(total, 0);
    final List<double> ids     = List.filled(total, 0);
    final List<double> longsM  = List.filled(total, 0);
    final List<double> wus     = List.filled(total, 0);
    final List<double> incls   = List.filled(total, 0);
 
    for (int i = 0; i < n; i++) {
      final c = componentes[i];
      final int ci = i * 2;      // índice cima
      final int bi = i * 2 + 1; // índice base
 
      // Fila cima (longitud real)
      comps[ci]  = c.nombre; ods[ci] = c.od; ids[ci] = c.id;
      longsM[ci] = c.longitud; wus[ci] = c.wu; incls[ci] = c.incl;
 
      // Fila base (longitud 0)
      comps[bi]  = c.nombre; ods[bi] = c.od; ids[bi] = c.id;
      longsM[bi] = 0.0; wus[bi] = c.wu; incls[bi] = c.incl;
    }
 
    // ── Paso 2: Long_ft y Peso_sec ────────────────────────────────────────
    final List<double> longsFt  = List.filled(total, 0);
    final List<double> pesoSecs = List.filled(total, 0);
 
    for (int i = 0; i < total; i++) {
      longsFt[i]  = longsM[i] * _mToFt;
      pesoSecs[i] = _round2(wus[i] * longsFt[i] * cos(incls[i] * pi / 180.0));
    }
 
    // ── Paso 3: FTA — cumsum invertido ────────────────────────────────────
    // Python: df["Peso_sec"][::-1].cumsum()[::-1]
    // = suma acumulada desde el fondo hacia la superficie
    final List<double> ftas = List.filled(total, 0);
    double acc = 0;
    for (int i = total - 1; i >= 0; i--) {
      acc += pesoSecs[i];
      ftas[i] = _round0(acc);
    }
 
    // ── Paso 4: FTE ───────────────────────────────────────────────────────
    final List<double> ftes = ftas.map((v) => _round0(v * ff)).toList();
 
    // ── Paso 5: Profundidad — shift(fill_value=0).cumsum() ───────────────
    // Python: df["Long"].shift(fill_value=0).cumsum()
    // = la profundidad de la fila i es la suma de longsM[0..i-1]
    final List<double> profs = List.filled(total, 0);
    double profAcc = 0;
    for (int i = 0; i < total; i++) {
      profs[i] = profAcc;           // profundidad ANTES de sumar la longitud actual
      profAcc += longsM[i];         // equivale al shift: se usa el valor anterior
    }
 
    // ── Paso 6: PH y Área ─────────────────────────────────────────────────
    final List<double> phs    = profs.map((p) => _round0(p * mw * _phFactor)).toList();
    final List<double> areas  = List.filled(total, 0);
    for (int i = 0; i < total; i++) {
      areas[i] = _round2((pi / 4.0) * (ods[i] * ods[i] - ids[i] * ids[i]));
    }
 
    // ── Paso 7: delta_A ───────────────────────────────────────────────────
    // Python: df["A_in2"].shift(-1) - df["A_in2"]
    // Última fila: delta_A = -A_in2[-1]
    final List<double> deltaAs = List.filled(total, 0);
    for (int i = 0; i < total - 1; i++) {
      deltaAs[i] = areas[i + 1] - areas[i];
    }
    deltaAs[total - 1] = -areas[total - 1];
 
    // ── Paso 8: BF ────────────────────────────────────────────────────────
    final List<double> bfs = List.filled(total, 0);
    for (int i = 0; i < total; i++) {
      bfs[i] = deltaAs[i] * phs[i];
    }
 
    // ── Paso 9: FTV — loop de atrás hacia adelante ────────────────────────
    // Python:
    //   for i in range(len-1, -1, -1):
    //     if i == len-1: FTV[i] = Peso_sec[i] + BF[i]
    //     else:          FTV[i] = Peso_sec[i] + BF[i] + FTV[i+1]
    final List<double> ftvs = List.filled(total, 0);
    for (int i = total - 1; i >= 0; i--) {
      if (i == total - 1) {
        ftvs[i] = _round0(pesoSecs[i] + bfs[i]);
      } else {
        ftvs[i] = _round0(pesoSecs[i] + bfs[i] + ftvs[i + 1]);
      }
    }
 
    // ── Paso 10: empaquetar resultados ────────────────────────────────────
    return List.generate(total, (i) => TallyPoint(
      comp:     comps[i],
      od:       ods[i],
      id:       ids[i],
      longM:    longsM[i],
      longFt:   longsFt[i],
      wu:       wus[i],
      incl:     incls[i],
      pesoSec:  pesoSecs[i],
      ftaLbf:   ftas[i],
      fteLbf:   ftes[i],
      profM:    profs[i],
      phPsi:    phs[i],
      aIn2:     areas[i],
      deltaA:   deltaAs[i],
      bf:       bfs[i],
      ftvLbf:   ftvs[i],
    ));
  }
 
  // ── Helpers ───────────────────────────────────────────────────────────────
  static double _round0(double v) => (v * 1).roundToDouble();
  static double _round2(double v) => (v * 100).round() / 100.0;
}