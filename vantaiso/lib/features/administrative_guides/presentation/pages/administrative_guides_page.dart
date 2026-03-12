import 'package:flutter/material.dart';
import 'pdf_viewer_page.dart';

/// Model cho thủ tục hành chính
class AdministrativeProcedure {
  final String id;
  final String title;
  final String description;
  final String fileName;
  final IconData icon;

  AdministrativeProcedure({
    required this.id,
    required this.title,
    required this.description,
    required this.fileName,
    this.icon = Icons.description,
  });
}

/// Trang danh sách thủ tục hành chính
class AdministrativeGuidesPage extends StatelessWidget {
  const AdministrativeGuidesPage({super.key});

  // Danh sách các thủ tục hành chính
  static final List<AdministrativeProcedure> procedures = [
    AdministrativeProcedure(
      id: '1',
      title: 'Đăng ký, bấm biển số online',
      description: 'Hướng dẫn đăng ký và bấm biển số xe trực tuyến',
      fileName: 'guide.pdf',
      icon: Icons.directions_car,
    ),
    AdministrativeProcedure(
      id: '2',
      title: 'Đổi GPLX trực tuyến',
      description: 'Hướng dẫn nộp hồ sơ đổi giấy phép lái xe online',
      fileName: 'gplx_guide.pdf',
      icon: Icons.credit_card,
    ),
    // Có thể thêm các thủ tục khác trong tương lai
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thủ tục hành chính'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Danh sách thủ tục',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Chọn thủ tục bạn muốn xem hướng dẫn',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: procedures.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final procedure = procedures[index];
                  return _buildProcedureCard(context, procedure);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcedureCard(
    BuildContext context,
    AdministrativeProcedure procedure,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PdfViewerPage(
                fileName: procedure.fileName,
                title: procedure.title,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  procedure.icon,
                  size: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      procedure.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      procedure.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
