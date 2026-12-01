import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import '../const/const.dart';

class WebSidebar extends StatelessWidget {
  final int activeIndex;
  final void Function(int) onTap;

  const WebSidebar({
    super.key,
    required this.activeIndex,
    required this.onTap,
  });

  static const List<_NavItem> _items = [
    _NavItem(title: 'Sarta de Perforación',  icon: Icons.settings_input_component_outlined),
    _NavItem(title: 'Trayectoria del Pozo',  icon: Icons.route_outlined),
    _NavItem(title: 'Gráfico de Fuerzas',    icon: Icons.show_chart),
    _NavItem(title: 'Tally de Resultados',   icon: Icons.table_chart_outlined),
    _NavItem(title: 'Manual / Modelos',      icon: Icons.menu_book_outlined),
  ];

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: double.infinity,
      color: Colors.white,
      child: Column(
        children: [
          // ── Logo ──────────────────────────────────────────────────────
          Container(
            height: 110,
            width: double.infinity,
            color: azul_tanis,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icons/img.png',
                  height: 48,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.precision_manufacturing,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'AXIAL FORCE',
                  style: GoogleFonts.montserrat(
                    color: amarillo_tanis,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: gris_borde),

          // ── Ítems de navegación ────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: _items.length,
              itemBuilder: (_, i) => _SidebarItem(
                item: _items[i],
                isActive: activeIndex == i,
                onTap: () => onTap(i),
              ),
            ),
          ),

          // ── Bloque de contacto ─────────────────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: gris_tanis,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: gris_borde),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Contáctanos:',
                  style: GoogleFonts.montserrat(
                    color: azul_tanis,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                _ContactRow(Icons.facebook, 'TTANIS',
                    'https://www.facebook.com/grupottanis', _launchUrl),
                _ContactRow(Icons.email, 'tanis.dvc@ttanis.com',
                    'mailto:tanis.dvc@ttanis.com', _launchUrl),
                _ContactRow(Icons.language, 'www.ttanis.com',
                    'https://www.ttanis.com', _launchUrl),
                _ContactRow(Icons.link, 'Grupo TTANIS',
                    'https://www.linkedin.com/company/grupo-ttanis', _launchUrl),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

// ─── Ítem del sidebar ─────────────────────────────────────────────────────────
class _SidebarItem extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? azul_tanis.withValues(alpha:0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border(
            left: BorderSide(
              color: isActive ? azul_tanis : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              item.icon,
              size: 18,
              color: isActive ? azul_tanis : Colors.black45,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                item.title,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight:
                      isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? azul_tanis : Colors.black87,
                ),
              ),
            ),
            if (isActive)
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: amarillo_tanis,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Fila de contacto ─────────────────────────────────────────────────────────
class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String url;
  final Future<void> Function(String) onLaunch;

  const _ContactRow(this.icon, this.label, this.url, this.onLaunch);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: GestureDetector(
        onTap: () => onLaunch(url),
        child: Row(
          children: [
            Icon(icon, color: azul_tanis, size: 14),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.montserrat(
                  color: azul_tanis,
                  fontSize: 10,
                  decoration: TextDecoration.underline,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Modelo interno ───────────────────────────────────────────────────────────
class _NavItem {
  final String title;
  final IconData icon;
  const _NavItem({required this.title, required this.icon});
}