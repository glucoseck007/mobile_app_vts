import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/taxi_companies_controller.dart';

class TaxiCompaniesPage extends ConsumerStatefulWidget {
  const TaxiCompaniesPage({super.key});

  @override
  ConsumerState<TaxiCompaniesPage> createState() => _TaxiCompaniesPageState();
}

class _TaxiCompaniesPageState extends ConsumerState<TaxiCompaniesPage> {
  @override
  void initState() {
    super.initState();
    // Load taxi companies when page is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(taxiCompaniesControllerProvider.notifier).loadTaxiCompanies();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taxiCompaniesControllerProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go('/');
          },
        ),
        title: const Text('Gọi taxi'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref
              .read(taxiCompaniesControllerProvider.notifier)
              .loadTaxiCompanies();
        },
        child: _buildBody(state),
      ),
    );
  }

  Widget _buildBody(TaxiCompaniesState state) {
    // Show development message
    return _buildDevelopmentView();
  }

  Widget _buildDevelopmentView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
            ),
            const SizedBox(height: 24),
            Text(
              'Tính năng đang phát triển',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Tính năng gọi taxi sẽ được cập nhật trong phiên bản tiếp theo. Vui lòng quay lại sau.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
