import 'excel_export_service.dart';
import 'pdf_export_service.dart';

class ReportExportService {
  final PdfExportService pdf = PdfExportService();
  final ExcelExportService excel = ExcelExportService();

  Future<void> exportPdf({int? year, int? month}) async {
    final now = DateTime.now();
    await pdf.exportMonthStatement(
      year: year ?? now.year,
      month: month ?? now.month,
    );
  }

  Future<void> exportExcel({int? year, int? month}) async {
    final now = DateTime.now();
    await excel.exportMonthStatement(
      year: year ?? now.year,
      month: month ?? now.month,
    );
  }
}
