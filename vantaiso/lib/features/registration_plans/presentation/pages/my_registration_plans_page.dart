import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/registration_plan.dart';
import '../providers/registration_plans_provider.dart';

class MyRegistrationPlansPage extends ConsumerStatefulWidget {
  const MyRegistrationPlansPage({super.key});

  @override
  ConsumerState<MyRegistrationPlansPage> createState() =>
      _MyRegistrationPlansPageState();
}

class _MyRegistrationPlansPageState
    extends ConsumerState<MyRegistrationPlansPage> {
  @override
  void initState() {
    super.initState();
    // Load plans when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(registrationPlansProvider.notifier).loadPlans();
    });
  }

  Future<void> _refreshPlans() async {
    await ref.read(registrationPlansProvider.notifier).loadPlans();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(registrationPlansProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch hẹn đăng kiểm'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshPlans),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshPlans,
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.error != null
            ? _buildErrorView(state.error!)
            : state.plans.isEmpty
            ? _buildEmptyView()
            : _buildPlansList(state.plans, theme),
      ),
    );
  }

  Widget _buildErrorView(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Đã có lỗi xảy ra',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _refreshPlans,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Chưa có lịch hẹn nào',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Hãy đặt lịch đăng kiểm để theo dõi',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.add),
              label: const Text('Đặt lịch mới'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlansList(List<RegistrationPlan> plans, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: plans.length,
      itemBuilder: (context, index) {
        final plan = plans[index];
        return _buildPlanCard(plan, theme);
      },
    );
  }

  Widget _buildPlanCard(RegistrationPlan plan, ThemeData theme) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final statusInfo = _getStatusInfo(plan.status ?? 'PENDING');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.directions_car,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          plan.plateNumber,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusInfo['color'],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusInfo['text'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),

            // Vehicle type
            _buildInfoRow(
              Icons.category,
              'Loại xe',
              _getVehicleTypeDisplay(plan.vehicleType),
              theme,
            ),

            const SizedBox(height: 8),

            // Planned date
            _buildInfoRow(
              Icons.calendar_today,
              'Ngày hẹn',
              dateFormat.format(DateTime.parse(plan.plannedDate)),
              theme,
            ),

            const SizedBox(height: 8),

            // Center info
            if (plan.centerName != null) ...[
              _buildInfoRow(
                Icons.location_on,
                'Trung tâm',
                plan.centerName!,
                theme,
              ),
              if (plan.centerAddress != null) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 32),
                  child: Text(
                    plan.centerAddress!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ],

            // Note
            if (plan.note != null && plan.note!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildInfoRow(Icons.note, 'Ghi chú', plan.note!, theme),
            ],

            // Created date
            const SizedBox(height: 8),
            Text(
              'Tạo lúc: ${dateFormat.format(DateTime.parse(plan.createdAt))}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
    ThemeData theme,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getVehicleTypeDisplay(String vehicleType) {
    switch (vehicleType.toUpperCase()) {
      case 'CAR':
        return 'Xe ô tô';
      case 'BUS':
        return 'Xe buýt';
      case 'TRUCK':
        return 'Xe tải';
      case 'MOTORBIKE':
        return 'Xe máy';
      default:
        return vehicleType;
    }
  }

  Map<String, dynamic> _getStatusInfo(String status) {
    switch (status) {
      case 'PENDING':
        return {'text': 'Chờ duyệt', 'color': Colors.orange};
      case 'ACCEPTED':
        return {'text': 'Đã duyệt', 'color': Colors.green};
      case 'REJECTED':
        return {'text': 'Từ chối', 'color': Colors.red};
      case 'COMPLETED':
        return {'text': 'Hoàn thành', 'color': Colors.blue};
      default:
        return {'text': status, 'color': Colors.grey};
    }
  }
}
