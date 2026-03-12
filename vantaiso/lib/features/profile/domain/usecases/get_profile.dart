import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/api_error.dart';
import '../../data/repositories/profile_repository.dart';
import '../entities/profile.dart';

class GetProfileUsecase {
  final ProfileRepository repository;

  GetProfileUsecase(this.repository);

  Future<Either<ApiError, Profile>> execute() async {
    try {
      final profile = await repository.getProfile();
      return Right(profile);
    } catch (e) {
      // Handle errors similar to other usecases
      if (e is ApiError) {
        return Left(e);
      }
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }
}

final getProfileUsecaseProvider = Provider<GetProfileUsecase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return GetProfileUsecase(repository);
});
