import 'excel_export_service.dart';
import 'pdf_export_service.dart';

class ReportExportService {
  final PdfExportService pdf =
      PdfExportService();

  final ExcelExportService excel =
      ExcelExportService();

  Future<void> exportPdf() async {
    await pdf.exportFinancialSummary();
  }

  Future<void> exportExcel() async {
    await excel.exportFinancialSummary();
  }
}