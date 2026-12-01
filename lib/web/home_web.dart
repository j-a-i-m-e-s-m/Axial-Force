import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../const/const.dart';
import 'web_sidebar.dart';
import 'web_section_sarta.dart';
import 'web_section_graficos.dart';
import 'web_section_tally.dart';
 
// ─── Índices de sección ───────────────────────────────────────────────────────
const int _kSarta       = 0;
const int _kTrayectoria = 1;
const int _kGraficos    = 2;
const int _kTally       = 3;
const int _kManual      = 4;
 
class HomeWeb extends StatefulWidget {
  const HomeWeb({super.key});
 
  @override
  State<HomeWeb> createState() => _HomeWebState();
}
 
class _HomeWebState extends State<HomeWeb> {
  final ScrollController _scroll = ScrollController();
  int _activeIndex = 0;
 
  // Una GlobalKey por sección para medir posición y hacer scroll
  final List<GlobalKey> _keys = List.generate(5, (_) => GlobalKey());
 
  static const List<String> _titles = [
    'Sarta de Perforación',
    'Trayectoria del Pozo',
    'Gráfico de Fuerzas',
    'Tally de Resultados',
    'Manual / Modelos',
  ];
 
  static const List<IconData> _icons = [
    Icons.settings_input_component_outlined,
    Icons.route_outlined,
    Icons.show_chart,
    Icons.table_chart_outlined,
    Icons.menu_book_outlined,
  ];
 
  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }
 
  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }
 
  // Detecta qué sección está visible y actualiza el sidebar
  void _onScroll() {
    for (int i = _keys.length - 1; i >= 0; i--) {
      final ctx = _keys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null) continue;
      final dy = box.localToGlobal(Offset.zero).dy;
      if (dy <= 120) {
        if (_activeIndex != i) setState(() => _activeIndex = i);
        break;
      }
    }
  }
 
  // Scroll suave a la sección indicada
  void _scrollTo(int index) {
    final ctx = _keys[index].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Sidebar fijo ───────────────────────────────────────────────
          WebSidebar(
            activeIndex: _activeIndex,
            onTap: _scrollTo,
          ),
 
          // ── Separador sutil ────────────────────────────────────────────
          Container(width: 1, color: gris_borde),
 
          // ── Contenido principal scrollable ─────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Encabezado general
                  _PageHeader(),
 
                  const SizedBox(height: 32),
 
                  // ── Sección 0: Sarta de Perforación ─────────────────
                  _WebSection(
                    sectionKey: _keys[_kSarta],
                    index: _kSarta,
                    title: _titles[_kSarta],
                    icon: _icons[_kSarta],
                    child: WebSectionSarta(
                      // Al calcular exitosamente, baja a la gráfica
                      onCalculated: () => Future.delayed(
                        const Duration(milliseconds: 200),
                        () => _scrollTo(_kGraficos),
                      ),
                    ),
                  ),
 
                  // ── Sección 1: Trayectoria del Pozo ──────────────────
                  _WebSection(
                    sectionKey: _keys[_kTrayectoria],
                    index: _kTrayectoria,
                    title: _titles[_kTrayectoria],
                    icon: _icons[_kTrayectoria],
                    child: const _TrayectoriaPlaceholder(),
                  ),
 
                  // ── Sección 2: Gráfico de Fuerzas ────────────────────
                  _WebSection(
                    sectionKey: _keys[_kGraficos],
                    index: _kGraficos,
                    title: _titles[_kGraficos],
                    icon: _icons[_kGraficos],
                    child: const WebSectionGraficos(),
                  ),
 
                  // ── Sección 2: Tally de Resultados ───────────────────
                  _WebSection(
                    sectionKey: _keys[_kTally],
                    index: _kTally,
                    title: _titles[_kTally],
                    icon: _icons[_kTally],
                    child: const WebSectionTally(),
                  ),
 
                  // ── Sección 3: Manual / Modelos ───────────────────────
                  _WebSection(
                    sectionKey: _keys[_kManual],
                    index: _kManual,
                    title: _titles[_kManual],
                    icon: _icons[_kManual],
                    child: const _ManualPlaceholder(),
                  ),
 
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
 
// ═════════════════════════════════════════════════════════════════════════════
//  ENCABEZADO DE PÁGINA
// ═════════════════════════════════════════════════════════════════════════════
class _PageHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: azul_tanis,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.precision_manufacturing,
              color: amarillo_tanis, size: 22),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AXIAL FORCE',
              style: GoogleFonts.montserrat(
                color: azul_tanis,
                fontWeight: FontWeight.w800,
                fontSize: 20,
                letterSpacing: 2,
              ),
            ),
            Text(
              'Cálculo de fuerzas en sarta de perforación',
              style: GoogleFonts.montserrat(
                color: Colors.grey.shade500,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
 
// ═════════════════════════════════════════════════════════════════════════════
//  ENVOLVEDOR DE SECCIÓN (card con encabezado)
// ═════════════════════════════════════════════════════════════════════════════
class _WebSection extends StatelessWidget {
  final GlobalKey sectionKey;
  final int index;
  final String title;
  final IconData icon;
  final Widget child;
 
  const _WebSection({
    required this.sectionKey,
    required this.index,
    required this.title,
    required this.icon,
    required this.child,
  });
 
  @override
  Widget build(BuildContext context) {
    return Container(
      key: sectionKey,
      margin: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Encabezado de sección ──────────────────────────────────
          Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: amarillo_tanis,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Icon(icon, size: 18, color: azul_tanis),
              const SizedBox(width: 8),
              Text(
                title.toUpperCase(),
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: azul_tanis,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
 
          const SizedBox(height: 6),
          Divider(color: Colors.grey.shade300, height: 1),
          const SizedBox(height: 16),
 
          // ── Contenido en card blanca ───────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: gris_borde),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha:0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}
 
// ═════════════════════════════════════════════════════════════════════════════
//  PLACEHOLDER PARA MANUAL (reemplazar con tu contenido)
// ═════════════════════════════════════════════════════════════════════════════
class _ManualPlaceholder extends StatelessWidget {
  const _ManualPlaceholder();
 
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: azul_tanis, size: 20),
              const SizedBox(width: 8),
              Text(
                'Aquí irá el manual de usuario y los modelos de referencia.',
                style: GoogleFonts.montserrat(
                    color: Colors.grey.shade500, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _InfoChip(label: 'FTA — Fuerza en el Aire', color: colorFTA),
              _InfoChip(label: 'FTE — Fuerza Efectiva', color: colorFTE),
              _InfoChip(label: 'FTV — Fuerza Verdadera', color: colorFTV),
              _InfoChip(label: 'ff = 1 − MW/7.856', color: azul_tanis),
            ],
          ),
        ],
      ),
    );
  }
}
 
class _InfoChip extends StatelessWidget {
  final String label;
  final Color color;
  const _InfoChip({required this.label, required this.color});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha:0.3)),
      ),
      child: Text(label,
          style: GoogleFonts.montserrat(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
 
// ═════════════════════════════════════════════════════════════════════════════
//  PLACEHOLDER TRAYECTORIA (se reemplazará con la lógica de carga de Excel)
// ═════════════════════════════════════════════════════════════════════════════
class _TrayectoriaPlaceholder extends StatelessWidget {
  const _TrayectoriaPlaceholder();
 
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Zona de carga ──────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: gris_tanis,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: gris_borde, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.upload_file_outlined,
                    size: 48, color: azul_tanis.withValues(alpha:0.4)),
                const SizedBox(height: 12),
                Text(
                  'Cargar Excel de trayectoria',
                  style: GoogleFonts.montserrat(
                    color: azul_tanis,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Formato esperado: MD · Inclinación · Azimut',
                  style: GoogleFonts.montserrat(
                    color: Colors.grey.shade400,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azul_tanis,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.attach_file,
                      color: amarillo_tanis, size: 18),
                  label: Text(
                    'SELECCIONAR ARCHIVO',
                    style: GoogleFonts.montserrat(
                      color: amarillo_tanis,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ///// TOD0: conectar file_picker cuando se implemente la lógica
                  onPressed: () {},
                ),
              ],
            ),
          ),
 
          const SizedBox(height: 20),
 
          // ── Nota informativa ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: azul_tanis.withValues(alpha:0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: azul_tanis.withValues(alpha:0.15)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline,
                    size: 16, color: azul_tanis.withValues(alpha:0.6)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'El archivo debe contener columnas de Profundidad Medida (MD), '
                    'Inclinación y Azimut. La funcionalidad de cálculo de trayectoria '
                    'se habilitará en una próxima versión.',
                    style: GoogleFonts.montserrat(
                      color: azul_tanis.withValues(alpha:0.7),
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}