import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/dtos/request/register_request_dto.dart';
import '../../data/dtos/response/register_response_dto.dart';
import '../../../../core/error/api_error.dart';

class RegisterUsecase {
  final AuthRepository repository;

  RegisterUsecase(this.repository);

  Future<Either<ApiError, RegisterResponseDto>> execute(
    RegisterRequestDto dto,
  ) async {
    try {
      final response = await repository.register(dto);
      return Right(response);
    } catch (e) {
      // If it's already an ApiError, return it
      if (e is ApiError) {
        return Left(e);
      }
      // For any other error, create unknown error
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }
}

final registerUsecaseProvider = Provider<RegisterUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return RegisterUsecase(repository);
});
