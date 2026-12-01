import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
 
import '../const/const.dart';
 
class PdfScreen extends StatefulWidget {
  const PdfScreen({super.key});
 
  @override
  State<PdfScreen> createState() => _PdfScreenState();
}
 
class _PdfScreenState extends State<PdfScreen> {
  final PdfViewerController _pdfController = PdfViewerController();
  int _currentPage = 1;
  int _totalPages  = 0;
 
  @override
  void dispose() {
    _pdfController.dispose();
    super.dispose();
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
          'MANUAL / MODELOS',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          // Ir a página anterior
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            tooltip: 'Página anterior',
            onPressed: _currentPage > 1
                ? () => _pdfController.previousPage()
                : null,
          ),
          // Indicador de página
          Center(
            child: Text(
              '$_currentPage / $_totalPages',
              style: GoogleFonts.montserrat(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ),
          // Ir a página siguiente
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            tooltip: 'Página siguiente',
            onPressed: _currentPage < _totalPages
                ? () => _pdfController.nextPage()
                : null,
          ),
        ],
      ),
      body: SfPdfViewer.asset(
        'assets/icons/Manual_Tecnico_Axial_Force.pdf',
        controller: _pdfController,
        onDocumentLoaded: (details) {
          setState(() => _totalPages = details.document.pages.count);
        },
        onPageChanged: (details) {
          setState(() => _currentPage = details.newPageNumber);
        },
      ),
    );
  }
}