import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/vehicle_detail.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class UpdateMaintenanceInfoUsecase {
  final VehiclesRepository repository;

  UpdateMaintenanceInfoUsecase(this.repository);

  Future<VehicleDetail> execute({
    required int vehicleId,
    required int maintenanceId,
    required DateTime serviceDate,
    required int odometerKm,
    required String note,
    DateTime? nextServiceDate,
  }) async {
    return await repository.updateMaintenanceInfo(
      vehicleId: vehicleId,
      maintenanceId: maintenanceId,
      serviceDate: serviceDate,
      odometerKm: odometerKm,
      note: note,
      nextServiceDate: nextServiceDate,
    );
  }
}

final updateMaintenanceInfoUsecaseProvider =
    Provider<UpdateMaintenanceInfoUsecase>((ref) {
      final repository = ref.watch(vehiclesRepositoryProvider);
      return UpdateMaintenanceInfoUsecase(repository);
    });
