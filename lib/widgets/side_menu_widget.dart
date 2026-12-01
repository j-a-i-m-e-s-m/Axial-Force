
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import '../const/const.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:flutter_svg/flutter_svg.dart';


// class SideMenuWidget extends StatefulWidget {
//   const SideMenuWidget({super.key});

//   @override
//   State<SideMenuWidget> createState() => _SideMenuWidgetState();
// }

// class _SideMenuWidgetState extends State<SideMenuWidget> {
//   int selectedIndex = 0;

//   final List<_MenuItem> menuItems = [
//     _MenuItem(
//       title: "SARTA DE PERFORACIÓN",
//       svgSrc: "assets/icons/lb.svg",
//       route: '/sarta',
//     ),
//     _MenuItem(
//       title: "GRÁFICO DE FUERZAS",
//       svgSrc: "assets/icons/lb.svg",
//       route: '/graficos',
//     ),
    
//     _MenuItem(
//       title: "MANUAL/ MODELOS",
//       svgSrc: "assets/icons/docs.svg",
//       route: '/config',
//     ),
    
//   ];

//   Future<void> _launchUrl(String url) async {
//     final Uri uri = Uri.parse(url);
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri, mode: LaunchMode.externalApplication);
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('No se pudo abrir $url')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: Container(
//         color: backgroundColor,
//         padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
//         child: Column(
//           children: [
//             SizedBox(
//               height: 200, 
//               child: DrawerHeader(
//                 decoration: const BoxDecoration(
//                   color: Color.fromARGB(255, 255, 255, 255),
//                 ),
//                 padding: const EdgeInsets.all(0), // Sin padding
//                 child: SvgPicture.asset(
//                 "assets/icons/img.svg",
//                 fit: BoxFit.contain,
//                   ),
//                 ),
//               ),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: menuItems.length,
//                 itemBuilder: (context, index) {
//                   final isSelected = selectedIndex == index;
//                   return _buildMenuEntry(menuItems[index], index, isSelected, context);
//                 },
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.all(7),
//               margin: const EdgeInsets.symmetric(
//                   horizontal: 7,
//                   vertical: 10,
//                 ),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(
//                   color: azul_tanis, // tu azul corporativo
//                   width: 1,
//                 ),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "Contactanos:",
//                     style: TextStyle(
//                       color: Colors.black,
//                       fontWeight: FontWeight.w700,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: [
//                       const Icon(Icons.facebook, color: Colors.black, size: 20),
//                       const SizedBox(width: 8),
//                       GestureDetector(
//                         onTap: () => _launchUrl("https://www.facebook.com/grupottanis"),
//                         child: Text(
//                           "TTANIS",
//                           style: TextStyle(color: Colors.black, fontSize: 14),
//                         ),
//                       ),
//                     ],
//                   ),
//                   Row(
//                     children: [
//                       const Icon(Icons.email, color: Colors.black, size: 20),
//                       const SizedBox(width: 8),
//                       GestureDetector(
//                         onTap: () => _launchUrl("mailto:tanis.dvc@ttanis.com"),
//                         child: Text(
//                           "tanis.dvc@ttanis.com",
//                           style: TextStyle(color: Colors.black, fontSize: 14),
//                         ),
//                       ),
//                     ],
//                   ),
//                   Row(
//                     children: [
//                       const Icon(Icons.web, color: Colors.black, size: 20),
//                       const SizedBox(width: 8),
//                       GestureDetector(
//                         onTap: () => _launchUrl("https://www.ttanis.com"),
//                         child: Text(
//                           "www.ttanis.com",
//                           style: TextStyle(color: Colors.black, fontSize: 14),
//                         ),
//                       ),
//                     ],
//                   ),
//                   Row(
//                     children: [
//                       const Icon(Icons.link, color: Colors.black, size: 20),
//                       const SizedBox(width: 8),
//                       GestureDetector(
//                         onTap: () => _launchUrl("https://www.linkedin.com/company/grupo-ttanis"),
//                         child: Text(
//                           "Grupo TTANIS",
//                           style: TextStyle(color: Colors.black, fontSize: 14),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 70),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMenuEntry(_MenuItem item, int index, bool isSelected, BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final showIconOnly = screenWidth < 300; // Mostrar solo íconos si el ancho es menor a 300

//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 5),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(6),
//         color: isSelected ? Colors.white10 : Colors.transparent,
//       ),
//       child: ListTile(
//         onTap: () {
//           setState(() {
//             selectedIndex = index;
//           });
//           Navigator.pushNamed(context, item.route).then((_) {
//             setState(() {
//               selectedIndex = 0;
//             });
//           });
//         },
//         horizontalTitleGap: 0.0,
//         leading: showIconOnly
//             ? SvgPicture.asset(
//                 item.svgSrc,
//                 colorFilter: ColorFilter.mode(
//                     isSelected ? Colors.white : Colors.white54, BlendMode.srcIn),
//                 height: 20,
//               )
//             : null,
//         title: showIconOnly
//             ? null
//             : Text(
//                 item.title,
//                 style: TextStyle(
//                   color: isSelected ? azul_tanis : Colors.black,
//                   fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//                 ),
//               ),
//       ),
//     );
//   }
// }

// class _MenuItem {
//   final String title;
//   final String svgSrc;
//   final String route;

//   const _MenuItem({
//     required this.title,
//     required this.svgSrc,
//     required this.route,
//   });
// }//////////////////////////////////////////////////////////////////////////////////

// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../const/const.dart';

// class SideMenuWidget extends StatefulWidget {
//   const SideMenuWidget({super.key});

//   @override
//   State<SideMenuWidget> createState() => _SideMenuWidgetState();
// }

// class _SideMenuWidgetState extends State<SideMenuWidget> {
//   int selectedIndex = 0;

//   final List<_MenuItem> menuItems = const [
//     _MenuItem(
//       title: 'SARTA DE PERFORACIÓN',
//       icon: Icons.settings_input_component,
//       route: '/sarta',
//     ),
//     _MenuItem(
//       title: 'GRÁFICO DE FUERZAS',
//       icon: Icons.show_chart,
//       route: '/graficos',
//     ),
//     _MenuItem(
//       title: 'MANUAL / MODELOS',
//       icon: Icons.menu_book,
//       route: '/config',
//     ),
//   ];

//   Future<void> _launchUrl(String url) async {
//     final Uri uri = Uri.parse(url);
//     if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('No se pudo abrir $url')),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       backgroundColor: Colors.white,
//       child: SafeArea(
//         child: Column(
//           children: [
//             // ── Logo ─────────────────────────────────────────────────────
//             Container(
//               width: double.infinity,
//               color: Colors.white,
//               padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
//               child: Column(
//                 children: [
//                   Container(
//                     width: 90,
//                     height: 90,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       border: Border.all(color: gris_borde),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     padding: const EdgeInsets.all(8),
//                     child: Image.asset(
//                       'assets/icons/img.png',
//                       fit: BoxFit.contain,
//                       errorBuilder: (_, __, ___) => const Icon(
//                         Icons.precision_manufacturing,
//                         size: 50,
//                         color: azul_tanis,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     'TANIS Academia',
//                     style: GoogleFonts.montserrat(
//                       color: azul_tanis,
//                       fontWeight: FontWeight.w700,
//                       fontSize: 14,
//                       letterSpacing: 0.5,
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const Divider(height: 1, color: gris_borde),

//             // ── Menú ─────────────────────────────────────────────────────
//             Expanded(
//               child: ListView.builder(
//                 padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
//                 itemCount: menuItems.length,
//                 itemBuilder: (context, index) {
//                   final item = menuItems[index];
//                   final isSelected = selectedIndex == index;
//                   return _buildMenuTile(item, index, isSelected, context);
//                 },
//               ),
//             ),

//             // ── Contacto ─────────────────────────────────────────────────
//             Padding(
//               padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
//               child: Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: gris_tanis,
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: gris_borde),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Contáctanos:',
//                       style: GoogleFonts.montserrat(
//                         color: azul_tanis,
//                         fontWeight: FontWeight.w700,
//                         fontSize: 13,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     _contactRow(Icons.facebook, 'TTANIS',
//                         'https://www.facebook.com/grupottanis'),
//                     _contactRow(Icons.email, 'tanis.dvc@ttanis.com',
//                         'mailto:tanis.dvc@ttanis.com'),
//                     _contactRow(
//                         Icons.language, 'www.ttanis.com', 'https://www.ttanis.com'),
//                     _contactRow(Icons.link, 'Grupo TTANIS',
//                         'https://www.linkedin.com/company/grupo-ttanis'),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMenuTile(
//       _MenuItem item, int index, bool isSelected, BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 3),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(8),
//         color: isSelected ? azul_tanis.withOpacity(0.08) : Colors.transparent,
//       ),
//       child: ListTile(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         onTap: () {
//           setState(() => selectedIndex = index);
//           Navigator.pushNamed(context, item.route).then((_) {
//             setState(() => selectedIndex = 0);
//           });
//         },
//         leading: Icon(
//           item.icon,
//           color: isSelected ? azul_tanis : Colors.black54,
//           size: 20,
//         ),
//         title: Text(
//           item.title,
//           style: GoogleFonts.montserrat(
//             color: isSelected ? azul_tanis : Colors.black87,
//             fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
//             fontSize: 12,
//           ),
//         ),
//         trailing: isSelected
//             ? Container(
//                 width: 4,
//                 height: 28,
//                 decoration: BoxDecoration(
//                   color: amarillo_tanis,
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               )
//             : null,
//       ),
//     );
//   }

//   Widget _contactRow(IconData icon, String label, String url) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 3),
//       child: GestureDetector(
//         onTap: () => _launchUrl(url),
//         child: Row(
//           children: [
//             Icon(icon, color: azul_tanis, size: 16),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(
//                 label,
//                 style: GoogleFonts.montserrat(
//                   color: azul_tanis,
//                   fontSize: 11,
//                   decoration: TextDecoration.underline,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _MenuItem {
//   final String title;
//   final IconData icon;
//   final String route;

//   const _MenuItem({
//     required this.title,
//     required this.icon,
//     required this.route,
//   });
// }

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../const/const.dart';

class SideMenuWidget extends StatefulWidget {
  const SideMenuWidget({super.key});

  @override
  State<SideMenuWidget> createState() => _SideMenuWidgetState();
}

class _SideMenuWidgetState extends State<SideMenuWidget> {
  int selectedIndex = 0;

  final List<_MenuItem> menuItems = const [
    _MenuItem(
      title: 'SARTA DE PERFORACIÓN',
      icon: Icons.settings_input_component,
      route: '/sarta',
    ),
    _MenuItem(
      title: 'GRÁFICO DE FUERZAS',
      icon: Icons.show_chart,
      route: '/graficos',
    ),
    _MenuItem(
      title: 'DATOS TABULADOS',
      icon: Icons.table_chart_outlined,
      route: '/tabla',
    ),
    _MenuItem(
      title: 'MANUAL / MODELOS',
      icon: Icons.menu_book,
      route: '/manual',
    ),
  ];

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    )) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo abrir $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // ────────────────────────────────────────────────────────────
            // HEADER / LOGO
            // ────────────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 16,
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 140,
                    child: DrawerHeader(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      padding: EdgeInsets.zero,
                      margin: EdgeInsets.zero,
                      child: SvgPicture.asset(
                        'assets/icons/img.svg',
                        fit: BoxFit.contain,

                        // Placeholder si falla el SVG
                        placeholderBuilder: (_) => Container(
                          decoration: BoxDecoration(
                            color: gris_tanis,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: gris_borde),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.precision_manufacturing,
                              size: 50,
                              color: azul_tanis,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Text(
                  //   'TANIS Academia',
                  //   style: GoogleFonts.montserrat(
                  //     color: azul_tanis,
                  //     fontWeight: FontWeight.w700,
                  //     fontSize: 14,
                  //     letterSpacing: 0.5,
                  //   ),
                  // ),
                ],
              ),
            ),

            const Divider(
              height: 1,
              color: gris_borde,
            ),

            // ────────────────────────────────────────────────────────────
            // MENÚ
            // ────────────────────────────────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 10,
                ),
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  final isSelected = selectedIndex == index;

                  return _buildMenuTile(
                    item,
                    index,
                    isSelected,
                    context,
                  );
                },
              ),
            ),

            // ────────────────────────────────────────────────────────────
            // CONTACTO
            // ────────────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: gris_tanis,
                  borderRadius: BorderRadius.circular(10),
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
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _contactRow(
                      Icons.facebook,
                      'TTANIS',
                      'https://www.facebook.com/grupottanis',
                    ),

                    _contactRow(
                      Icons.email,
                      'tanis.dvc@ttanis.com',
                      'mailto:tanis.dvc@ttanis.com',
                    ),

                    _contactRow(
                      Icons.language,
                      'www.ttanis.com',
                      'https://www.ttanis.com',
                    ),

                    _contactRow(
                      Icons.link,
                      'Grupo TTANIS',
                      'https://www.linkedin.com/company/grupo-ttanis',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(
    _MenuItem item,
    int index,
    bool isSelected,
    BuildContext context,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: isSelected
            ? azul_tanis.withValues(alpha:0.08)
            : Colors.transparent,
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        onTap: () {
          setState(() => selectedIndex = index);

          Navigator.pushNamed(context, item.route).then((_) {
            setState(() => selectedIndex = 0);
          });
        },
        leading: Icon(
          item.icon,
          color: isSelected ? azul_tanis : Colors.black54,
          size: 20,
        ),
        title: Text(
          item.title,
          style: GoogleFonts.montserrat(
            color: isSelected ? azul_tanis : Colors.black87,
            fontWeight:
                isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 12,
          ),
        ),
        trailing: isSelected
            ? Container(
                width: 4,
                height: 28,
                decoration: BoxDecoration(
                  color: amarillo_tanis,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            : null,
      ),
    );
  }

  Widget _contactRow(
    IconData icon,
    String label,
    String url,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: GestureDetector(
        onTap: () => _launchUrl(url),
        child: Row(
          children: [
            Icon(
              icon,
              color: azul_tanis,
              size: 16,
            ),

            const SizedBox(width: 8),

            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.montserrat(
                  color: azul_tanis,
                  fontSize: 11,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final String route;

  const _MenuItem({
    required this.title,
    required this.icon,
    required this.route,
  });
}