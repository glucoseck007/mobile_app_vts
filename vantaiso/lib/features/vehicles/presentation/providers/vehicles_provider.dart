import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/vehicle_detail.dart';
import '../../domain/entities/vehicle_registration.dart';
import '../../domain/entities/vehicle_insurance_detail.dart';
import '../../domain/entities/vehicle_maintenance_detail.dart';
import '../../domain/usecases/get_vehicles.dart';
import '../../domain/usecases/get_vehicle_detail.dart';
import '../../domain/usecases/get_vehicle_registration.dart';
import '../../domain/usecases/get_vehicle_insurance_detail.dart';
import '../../domain/usecases/get_maintenance_detail.dart';
import '../../domain/usecases/get_maintenance_status.dart';
import '../../domain/usecases/add_vehicle.dart';
import '../../domain/usecases/create_basic_vehicle.dart';
import '../../domain/usecases/update_vehicle_registration.dart';
import '../../domain/usecases/create_vehicle_registration.dart';
import '../../domain/usecases/update_vehicle_insurance.dart';
import '../../domain/usecases/update_maintenance_info.dart';
import '../../domain/usecases/create_maintenance_info.dart';
import '../../domain/usecases/delete_maintenance_record_usecase.dart';
import '../../domain/usecases/delete_vehicle.dart';
import '../../domain/usecases/search_vehicles.dart';
import '../../domain/usecases/providers.dart';
import '../../../notifications/data/services/notification_integration_service.dart';

class VehiclesState {
  final List<Vehicle> vehicles;
  final VehicleDetail? selectedVehicleDetail;
  final VehicleRegistration? selectedVehicleRegistration;
  final VehicleInsuranceDetail? selectedVehicleInsurance;
  final VehicleMaintenanceDetail? selectedVehicleMaintenance;
  final List<VehicleMaintenanceDetail> maintenanceHistory;
  final bool isLoading;
  final bool isLoadingDetail;
  final bool isLoadingRegistration;
  final bool isLoadingInsurance;
  final bool isLoadingMaintenance;
  final String? errorMessage;
  final bool hasError;

  const VehiclesState({
    this.vehicles = const [],
    this.selectedVehicleDetail,
    this.selectedVehicleRegistration,
    this.selectedVehicleInsurance,
    this.selectedVehicleMaintenance,
    this.maintenanceHistory = const [],
    this.isLoading = false,
    this.isLoadingDetail = false,
    this.isLoadingRegistration = false,
    this.isLoadingInsurance = false,
    this.isLoadingMaintenance = false,
    this.errorMessage,
    this.hasError = false,
  });

  VehiclesState copyWith({
    List<Vehicle>? vehicles,
    VehicleDetail? selectedVehicleDetail,
    VehicleRegistration? selectedVehicleRegistration,
    VehicleInsuranceDetail? selectedVehicleInsurance,
    VehicleMaintenanceDetail? selectedVehicleMaintenance,
    List<VehicleMaintenanceDetail>? maintenanceHistory,
    bool? isLoading,
    bool? isLoadingDetail,
    bool? isLoadingRegistration,
    bool? isLoadingInsurance,
    bool? isLoadingMaintenance,
    String? errorMessage,
    bool? hasError,
    bool clearError = false,
    bool clearSelectedDetail = false,
    bool clearSelectedRegistration = false,
    bool clearSelectedInsurance = false,
    bool clearSelectedMaintenance = false,
  }) {
    return VehiclesState(
      vehicles: vehicles ?? this.vehicles,
      selectedVehicleDetail: clearSelectedDetail
          ? null
          : (selectedVehicleDetail ?? this.selectedVehicleDetail),
      selectedVehicleRegistration: clearSelectedRegistration
          ? null
          : (selectedVehicleRegistration ?? this.selectedVehicleRegistration),
      selectedVehicleInsurance: clearSelectedInsurance
          ? null
          : (selectedVehicleInsurance ?? this.selectedVehicleInsurance),
      selectedVehicleMaintenance: clearSelectedMaintenance
          ? null
          : (selectedVehicleMaintenance ?? this.selectedVehicleMaintenance),
      maintenanceHistory: maintenanceHistory ?? this.maintenanceHistory,
      isLoading: isLoading ?? this.isLoading,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      isLoadingRegistration:
          isLoadingRegistration ?? this.isLoadingRegistration,
      isLoadingInsurance: isLoadingInsurance ?? this.isLoadingInsurance,
      isLoadingMaintenance: isLoadingMaintenance ?? this.isLoadingMaintenance,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasError: clearError ? false : (hasError ?? this.hasError),
    );
  }

  // Helper method to group vehicles by type
  Map<VehicleType, List<Vehicle>> get vehiclesByType {
    final Map<VehicleType, List<Vehicle>> grouped = {};
    for (final vehicle in vehicles) {
      if (grouped[vehicle.vehicleType] == null) {
        grouped[vehicle.vehicleType] = [];
      }
      grouped[vehicle.vehicleType]!.add(vehicle);
    }
    return grouped;
  }
}

class VehiclesController extends StateNotifier<VehiclesState> {
  final GetVehiclesUsecase getVehiclesUsecase;
  final GetVehicleDetailUsecase getVehicleDetailUsecase;
  final GetVehicleRegistrationUsecase getVehicleRegistrationUsecase;
  final GetVehicleInsuranceDetailUsecase getVehicleInsuranceDetailUsecase;
  final GetMaintenanceDetailUsecase getMaintenanceDetailUsecase;
  final GetMaintenanceStatusUsecase getMaintenanceStatusUsecase;
  final AddVehicleUsecase addVehicleUsecase;
  final CreateBasicVehicleUsecase createBasicVehicleUsecase;
  final UpdateVehicleRegistrationUsecase updateVehicleRegistrationUsecase;
  final CreateVehicleRegistration createVehicleRegistrationUsecase;
  final UpdateVehicleInsuranceUsecase updateVehicleInsuranceUsecase;
  final UpdateMaintenanceInfoUsecase updateMaintenanceInfoUsecase;
  final CreateMaintenanceInfoUsecase createMaintenanceInfoUsecase;
  final DeleteMaintenanceRecordUsecase deleteMaintenanceRecordUsecase;
  final DeleteVehicleUsecase deleteVehicleUsecase;
  final SearchVehiclesUsecase searchVehiclesUsecase;

  VehiclesController(
    this.getVehiclesUsecase,
    this.getVehicleDetailUsecase,
    this.getVehicleRegistrationUsecase,
    this.getVehicleInsuranceDetailUsecase,
    this.getMaintenanceDetailUsecase,
    this.getMaintenanceStatusUsecase,
    this.addVehicleUsecase,
    this.createBasicVehicleUsecase,
    this.updateVehicleRegistrationUsecase,
    this.createVehicleRegistrationUsecase,
    this.updateVehicleInsuranceUsecase,
    this.updateMaintenanceInfoUsecase,
    this.createMaintenanceInfoUsecase,
    this.deleteMaintenanceRecordUsecase,
    this.deleteVehicleUsecase,
    this.searchVehiclesUsecase,
  ) : super(const VehiclesState());

  Future<void> loadVehicles() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final vehicles = await getVehiclesUsecase.execute();
      state = state.copyWith(isLoading: false, vehicles: vehicles);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> searchVehicles({
    String? plateNumber,
    String? chassisNumber,
    int? manufactureYear,
    String? vehicleType,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final vehicles = await searchVehiclesUsecase.execute(
        plateNumber: plateNumber,
        chassisNumber: chassisNumber,
        manufactureYear: manufactureYear,
        vehicleType: vehicleType,
      );
      state = state.copyWith(isLoading: false, vehicles: vehicles);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> loadVehicleDetail(int vehicleId) async {
    state = state.copyWith(isLoadingDetail: true, clearError: true);

    try {
      final vehicleDetail = await getVehicleDetailUsecase.execute(vehicleId);
      state = state.copyWith(
        isLoadingDetail: false,
        selectedVehicleDetail: vehicleDetail,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingDetail: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  void clearSelectedVehicleDetail() {
    state = state.copyWith(clearSelectedDetail: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> createBasicVehicle({
    required String plateNumber,
    required VehicleType vehicleType,
    int? manufactureYear,
    String? chassisNumber,
    String? color,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final newVehicle = await createBasicVehicleUsecase.execute(
        plateNumber: plateNumber,
        vehicleType: vehicleType,
        manufactureYear: manufactureYear,
        chassisNumber: chassisNumber,
        color: color,
      );

      final updatedVehicles = [...state.vehicles, newVehicle];
      state = state.copyWith(isLoading: false, vehicles: updatedVehicles);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> addVehicle({
    required VehicleType vehicleType,
    required String plateNumber,
    required int manufactureYear,
    required String chassisNumber,
    required DateTime registrationIssueDate,
    required DateTime registrationExpiryDate,
    required int registrationNotifyDays,
    required String registrationCenter,
    required DateTime insuranceDate,
    required DateTime insuranceExpiryDate,
    required int insuranceNotifyDays,
    required DateTime lastMaintenanceDate,
    required int lastKilometerAtMaintenanceDate,
    required List<File> registrationCertImages,
    required List<File> insuranceCertImages,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final newVehicle = await addVehicleUsecase.execute(
        vehicleType: vehicleType,
        plateNumber: plateNumber,
        manufactureYear: manufactureYear,
        chassisNumber: chassisNumber,
        registrationIssueDate: registrationIssueDate,
        registrationExpiryDate: registrationExpiryDate,
        registrationNotifyDays: registrationNotifyDays,
        registrationCenter: registrationCenter,
        insuranceDate: insuranceDate,
        insuranceExpiryDate: insuranceExpiryDate,
        insuranceNotifyDays: insuranceNotifyDays,
        lastMaintenanceDate: lastMaintenanceDate,
        lastKilometerAtMaintenanceDate: lastKilometerAtMaintenanceDate,
        registrationCertImages: registrationCertImages,
        insuranceCertImages: insuranceCertImages,
      );

      // Add the new vehicle to the current list
      final updatedVehicles = [...state.vehicles, newVehicle];
      state = state.copyWith(isLoading: false, vehicles: updatedVehicles);

      // Schedule notifications for the new vehicle
      try {
        final integrationService = NotificationIntegrationService();
        // Only call integration service if vehicle has registration/insurance data
        if (newVehicle.registrationExpiryDate != null &&
            newVehicle.insuranceExpiryDate != null &&
            newVehicle.registrationCenter != null &&
            newVehicle.registrationNotifyDays != null &&
            newVehicle.insuranceNotifyDays != null) {
          await integrationService.onVehicleAdded(
            vehicleId: newVehicle.id,
            plateNumber: newVehicle.plateNumber,
            registrationExpiryDate: newVehicle.registrationExpiryDate!,
            insuranceExpiryDate: newVehicle.insuranceExpiryDate!,
            registrationCenter: newVehicle.registrationCenter!,
            registrationNotifyDays: newVehicle.registrationNotifyDays!,
            insuranceNotifyDays: newVehicle.insuranceNotifyDays!,
          );
        }
      } catch (notificationError) {
        // Log notification error but don't fail the vehicle creation
        print(
          'Warning: Failed to schedule notifications for new vehicle: $notificationError',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow; // Re-throw to handle in UI
    }
  }

  Future<void> updateVehicleRegistration({
    required int vehicleId,
    required int registrationId,
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required int notifyDays,
    File? certificateImageFront,
    File? certificateImageBack,
  }) async {
    state = state.copyWith(isLoadingDetail: true, clearError: true);

    try {
      final updatedVehicleDetail = await updateVehicleRegistrationUsecase
          .execute(
            vehicleId: vehicleId,
            registrationId: registrationId,
            registrationDate: registrationDate,
            expiryDate: expiryDate,
            centerId: centerId,
            notifyDays: [notifyDays], // Convert int to List<int>
            certificateImageFront: certificateImageFront,
            certificateImageBack: certificateImageBack,
          );

      state = state.copyWith(
        isLoadingDetail: false,
        selectedVehicleDetail: updatedVehicleDetail,
      );

      // Refresh vehicles list to update home page notifications
      await loadVehicles();
    } catch (e) {
      state = state.copyWith(
        isLoadingDetail: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow; // Re-throw to handle in UI
    }
  }

  Future<void> createVehicleRegistration({
    required int vehicleId,
    required DateTime registrationDate,
    required DateTime expiryDate,
    required int centerId,
    required int notifyDays,
    File? certificateImageFront,
    File? certificateImageBack,
  }) async {
    state = state.copyWith(isLoadingDetail: true, clearError: true);

    try {
      final updatedVehicleDetail = await createVehicleRegistrationUsecase.call(
        vehicleId: vehicleId,
        registrationDate: registrationDate,
        expiryDate: expiryDate,
        centerId: centerId,
        notifyDays: [notifyDays], // Convert int to List<int>
        certificateImageFront: certificateImageFront,
        certificateImageBack: certificateImageBack,
      );

      state = state.copyWith(
        isLoadingDetail: false,
        selectedVehicleDetail: updatedVehicleDetail,
      );

      // Refresh vehicles list to update home page notifications
      await loadVehicles();
    } catch (e) {
      state = state.copyWith(
        isLoadingDetail: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow; // Re-throw to handle in UI
    }
  }

  Future<void> updateVehicleInsurance({
    required int vehicleId,
    required int insuranceId,
    required DateTime issueDate,
    required DateTime expiryDate,
    required int notifyDays,
    File? insuranceImageFront,
    File? insuranceImageBack,
  }) async {
    state = state.copyWith(isLoadingDetail: true, clearError: true);

    try {
      final updatedVehicleDetail = await updateVehicleInsuranceUsecase.execute(
        vehicleId: vehicleId,
        insuranceId: insuranceId,
        issueDate: issueDate,
        expiryDate: expiryDate,
        notifyDays: [notifyDays], // Convert int to List<int>
        insuranceImageFront: insuranceImageFront,
        insuranceImageBack: insuranceImageBack,
      );

      state = state.copyWith(
        isLoadingDetail: false,
        selectedVehicleDetail: updatedVehicleDetail,
      );

      // Refresh vehicles list to update home page notifications
      await loadVehicles();
    } catch (e) {
      state = state.copyWith(
        isLoadingDetail: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow; // Re-throw to handle in UI
    }
  }

  Future<void> updateMaintenanceInfo(
    int vehicleId,
    int maintenanceId,
    DateTime serviceDate,
    int odometerKm,
    String note,
    DateTime? nextServiceDate,
  ) async {
    state = state.copyWith(isLoadingDetail: true, clearError: true);

    try {
      final updatedVehicleDetail = await updateMaintenanceInfoUsecase.execute(
        vehicleId: vehicleId,
        maintenanceId: maintenanceId,
        serviceDate: serviceDate,
        odometerKm: odometerKm,
        note: note,
        nextServiceDate: nextServiceDate,
      );

      state = state.copyWith(
        isLoadingDetail: false,
        selectedVehicleDetail: updatedVehicleDetail,
      );

      // Refresh vehicles list to update home page notifications
      await loadVehicles();
    } catch (e) {
      state = state.copyWith(
        isLoadingDetail: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow; // Re-throw to handle in UI
    }
  }

  Future<void> createMaintenanceInfo(
    int vehicleId,
    DateTime serviceDate,
    int odometerKm,
    String note,
    DateTime? nextServiceDate,
  ) async {
    state = state.copyWith(isLoadingDetail: true, clearError: true);

    try {
      final updatedVehicleDetail = await createMaintenanceInfoUsecase.execute(
        vehicleId: vehicleId,
        serviceDate: serviceDate,
        odometerKm: odometerKm,
        note: note,
        nextServiceDate: nextServiceDate,
      );

      state = state.copyWith(
        isLoadingDetail: false,
        selectedVehicleDetail: updatedVehicleDetail,
      );

      // Refresh vehicles list to update home page notifications
      await loadVehicles();
    } catch (e) {
      state = state.copyWith(
        isLoadingDetail: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow; // Re-throw to handle in UI
    }
  }

  Future<void> loadVehicleRegistration(int vehicleId) async {
    state = state.copyWith(isLoadingRegistration: true, clearError: true);

    try {
      final registration = await getVehicleRegistrationUsecase.execute(
        vehicleId,
      );
      state = state.copyWith(
        isLoadingRegistration: false,
        selectedVehicleRegistration: registration,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingRegistration: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> loadVehicleInsurance(int vehicleId) async {
    state = state.copyWith(isLoadingInsurance: true, clearError: true);

    try {
      final insurance = await getVehicleInsuranceDetailUsecase.execute(
        vehicleId,
      );
      state = state.copyWith(
        isLoadingInsurance: false,
        selectedVehicleInsurance: insurance,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingInsurance: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> loadVehicleMaintenance(int vehicleId, int maintenanceId) async {
    state = state.copyWith(isLoadingMaintenance: true, clearError: true);

    try {
      final maintenance = await getMaintenanceDetailUsecase.call(
        vehicleId,
        maintenanceId,
      );
      state = state.copyWith(
        isLoadingMaintenance: false,
        selectedVehicleMaintenance: maintenance,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMaintenance: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> loadVehicleMaintenanceStatus(int vehicleId) async {
    state = state.copyWith(isLoadingMaintenance: true, clearError: true);

    try {
      final maintenanceList = await getMaintenanceStatusUsecase.call(vehicleId);
      // Sort maintenance history by ID descending (most recent first)
      final sortedList = List<VehicleMaintenanceDetail>.from(maintenanceList)
        ..sort((a, b) => b.id.compareTo(a.id));

      // Store the full maintenance history
      final maintenance = sortedList.isNotEmpty ? sortedList.first : null;
      state = state.copyWith(
        isLoadingMaintenance: false,
        selectedVehicleMaintenance: maintenance,
        maintenanceHistory: sortedList,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMaintenance: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> deleteMaintenanceRecord(int vehicleId, int maintenanceId) async {
    state = state.copyWith(isLoadingMaintenance: true, clearError: true);

    try {
      await deleteMaintenanceRecordUsecase.call(vehicleId, maintenanceId);

      // Reload maintenance history after deletion
      await loadVehicleMaintenanceStatus(vehicleId);

      state = state.copyWith(isLoadingMaintenance: false);
    } catch (e) {
      state = state.copyWith(
        isLoadingMaintenance: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> deleteVehicle(int vehicleId) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await deleteVehicleUsecase.call(vehicleId);

      // Reload vehicles list after deletion
      await loadVehicles();

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> updateVehicleBasicInfo({
    required int vehicleId,
    required String plateNumber,
    int? manufactureYear,
    String? chassisNumber,
    String? engineNumber,
    String? color,
  }) async {
    state = state.copyWith(isLoadingDetail: true, clearError: true);

    try {
      final repository = getVehicleDetailUsecase.repository;

      final updatedDetail = await repository.updateVehicleBasicInfo(
        vehicleId: vehicleId,
        plateNumber: plateNumber,
        manufactureYear: manufactureYear,
        chassisNumber: chassisNumber,
        engineNumber: engineNumber,
        color: color,
      );

      state = state.copyWith(
        isLoadingDetail: false,
        selectedVehicleDetail: updatedDetail,
      );

      // Reload vehicles list to update the displayed info
      await loadVehicles();
    } catch (e) {
      state = state.copyWith(
        isLoadingDetail: false,
        hasError: true,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }
}

final vehiclesControllerProvider =
    StateNotifierProvider<VehiclesController, VehiclesState>((ref) {
      return VehiclesController(
        ref.watch(getVehiclesUsecaseProvider),
        ref.watch(getVehicleDetailUsecaseProvider),
        ref.watch(getVehicleRegistrationUsecaseProvider),
        ref.watch(getVehicleInsuranceDetailUsecaseProvider),
        ref.watch(getMaintenanceDetailUsecaseProvider),
        ref.watch(getMaintenanceStatusUsecaseProvider),
        ref.watch(addVehicleUsecaseProvider),
        ref.watch(createBasicVehicleUsecaseProvider),
        ref.watch(updateVehicleRegistrationUsecaseProvider),
        ref.watch(createVehicleRegistrationUsecaseProvider),
        ref.watch(updateVehicleInsuranceUsecaseProvider),
        ref.watch(updateMaintenanceInfoUsecaseProvider),
        ref.watch(createMaintenanceInfoUsecaseProvider),
        ref.watch(deleteMaintenanceRecordUsecaseProvider),
        ref.watch(deleteVehicleUsecaseProvider),
        ref.watch(searchVehiclesUsecaseProvider),
      );
    });
