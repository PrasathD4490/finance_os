import 'package:flutter/material.dart';

import '../../../../services/export/report_export_service.dart';

class ExportReportPage extends StatelessWidget {
  ExportReportPage({super.key});

  final ReportExportService export =
      ReportExportService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Export Reports"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text("Export PDF"),
                onPressed: () async {
                  await export.exportPdf();
                },
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.table_chart),
                label: const Text("Export Excel"),
                onPressed: () async {
                  await export.exportExcel();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}