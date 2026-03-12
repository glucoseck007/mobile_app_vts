import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/registration_center.dart';
import '../../features/registration_centers/presentation/providers/registration_centers_provider.dart';

// Shared provider that exposes registration centers for other features
final sharedRegistrationCentersProvider =
    Provider<AsyncValue<List<RegistrationCenter>>>((ref) {
      final registrationCentersState = ref.watch(registrationCentersProvider);

      if (registrationCentersState.isLoading) {
        return const AsyncValue.loading();
      }

      if (registrationCentersState.hasError) {
        return AsyncValue.error(
          registrationCentersState.errorMessage ?? 'Unknown error',
          StackTrace.current,
        );
      }

      return AsyncValue.data(
        registrationCentersState.centers
            .map(
              (center) => RegistrationCenter(
                id: center.id,
                name: center.name,
                address: center.address,
                phone: center.phone,
                email: center.email,
                province: center.province,
              ),
            )
            .toList(),
      );
    });
