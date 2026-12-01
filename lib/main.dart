
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:google_fonts/google_fonts.dart';
 
// import 'Pantallas/pant_carga.dart';
// import 'Pantallas/pant_princ.dart';
// import 'Pantallas/pant_graf.dart';
// import 'providers/trajectory_provider.dart';
 
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(const MyApp());
// }
 
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
 
//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (context) => TrajectoryProvider(),
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         title: 'Axial Force',
//         theme: ThemeData(
//           scaffoldBackgroundColor: Colors.white,
//           textTheme: GoogleFonts.montserratTextTheme(),
//           brightness: Brightness.light,
//           colorScheme: ColorScheme.light(
//             primary: const Color(0xFF001A66),
//             secondary: const Color(0xFFFFCF00),
//           ),
//           appBarTheme: const AppBarTheme(
//             backgroundColor: Color(0xFF001A66),
//             foregroundColor: Colors.white,
//             elevation: 0,
//           ),
//           inputDecorationTheme: InputDecorationTheme(
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(6),
//               borderSide: const BorderSide(color: Color(0xFF001A66)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(6),
//               borderSide: const BorderSide(color: Color(0xFF001A66), width: 2),
//             ),
//             labelStyle: const TextStyle(color: Color(0xFF001A66)),
//             contentPadding:
//                 const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//           ),
//         ),
//         initialRoute: 'splash',
//         routes: {
//           'splash': (context) => const SplashScreen(),
//           '/sarta':    (context) => const MainScreen(),
//           '/graficos': (context) => GraficosScreen(),
//         },
//       ),
//     );
//   }
// }
// //////////////////////////////////////

import 'package:flutter/material.dart';
//import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
 
import 'Pantallas/pant_carga.dart';
import 'Pantallas/pant_princ.dart';
import 'Pantallas/pant_graf.dart';
import 'Pantallas/pant_tabla.dart';
import 'Pantallas/pant_pdf.dart';
import 'providers/trajectory_provider.dart';
//import 'web/home_web.dart';
 
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}
 
class MyApp extends StatelessWidget {
  const MyApp({super.key});
 
  static const Color _azul    = Color(0xFF001A66);
  static const Color _amarillo = Color(0xFFFFCF00);
 
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TrajectoryProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Axial Force',
        theme: ThemeData(
          useMaterial3: false,          // ← desactiva M3 que introduce el verde
          scaffoldBackgroundColor: Colors.white,
          canvasColor: Colors.white,
          cardColor: Colors.white,
          textTheme: GoogleFonts.montserratTextTheme(),
          brightness: Brightness.light,
          primaryColor: _azul,
          colorScheme: const ColorScheme(
            brightness:       Brightness.light,
            primary:          _azul,
            onPrimary:        Colors.white,
            secondary:        _amarillo,
            onSecondary:      _azul,
            error:            Colors.red,
            onError:          Colors.white,
            surface:          Colors.white,
            onSurface:        Colors.black87,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: _azul,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _azul),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _azul, width: 2),
            ),
            labelStyle: const TextStyle(color: _azul),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ), dialogTheme: DialogThemeData(backgroundColor: Colors.white),
        ),
        //home: kIsWeb ? const HomeWeb() : const SplashScreen(),
        initialRoute: 'splash',
        routes: {
          'splash': (context) => const SplashScreen(),
          '/sarta':    (context) => const MainScreen(),
          '/graficos': (context) => GraficosScreen(),
          '/tabla':    (context) => TablaScreen(),
          '/manual':   (context) => PdfScreen(),
        },
      ),
    );
  }
}