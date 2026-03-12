import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/vehicle_detail.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class CreateMaintenanceInfoUsecase {
  final VehiclesRepository repository;

  CreateMaintenanceInfoUsecase(this.repository);

  Future<VehicleDetail> execute({
    required int vehicleId,
    required DateTime serviceDate,
    required int odometerKm,
    required String note,
    DateTime? nextServiceDate,
  }) async {
    return await repository.createMaintenanceInfo(
      vehicleId: vehicleId,
      serviceDate: serviceDate,
      odometerKm: odometerKm,
      note: note,
      nextServiceDate: nextServiceDate,
    );
  }
}

final createMaintenanceInfoUsecaseProvider =
    Provider<CreateMaintenanceInfoUsecase>((ref) {
      final repository = ref.watch(vehiclesRepositoryProvider);
      return CreateMaintenanceInfoUsecase(repository);
    });
