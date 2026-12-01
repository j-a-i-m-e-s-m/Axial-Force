import 'package:flutter/material.dart';

import 'package:axial_movil/Pantallas/pant_princ.dart';
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({Key? key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     var d = const Duration(seconds: 10);
//     Future.delayed(d, () {
//       Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) =>  MainScreen()),
//           (route) => false);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           Container(
//             decoration: const BoxDecoration(
//               image: DecorationImage(
//                 image: AssetImage("assets/icons/Splash.png"),
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//           // const Align(
//           //   alignment: Alignment.bottomCenter,
//           //   child: Padding(
//           //     padding: EdgeInsets.all(70),///70
//           //     child: Column(
//           //       mainAxisSize: MainAxisSize.min,
//           //       children: [
//           //         ListTile(
//           //           titleTextStyle: TextStyle(color: LineColor),
//           //           title: Text(
//           //             "AXIAL FORCE",
//           //             style: TextStyle(fontSize: 28,
//           //             fontWeight: FontWeight.bold,
//           //             ),
//           //             textAlign: TextAlign.center,
//           //           ),
//           //           subtitle: Text(
//           //             "Cargando",
//           //             style: TextStyle(fontSize: 20, 
//           //             color: Color.fromARGB(255, 252, 252, 252),
//           //             fontWeight: FontWeight.bold,
//           //             ),
//           //             textAlign: TextAlign.center,
//           //           ),
//           //         ),
//           //         SizedBox(height: 20),
//           //         CircularProgressIndicator(
//           //           color: backgroundColor,
//           //         ),
//           //       ],
//           //     ),
//           //   ),
//           // ),
//         ],
//       ),
//     );
//   }
// }


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const MainScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ───────────────────────────────
          // FONDO CON DECORATIONIMAGE
          // ───────────────────────────────
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/Splash_2.png"),
                fit: BoxFit.cover, // llena toda la pantalla
              ),
            ),
          ),

          // ───────────────────────────────
          // CONTENIDO ENCIMA
          // ───────────────────────────────
      
        ],
      ),
    );
  }
}