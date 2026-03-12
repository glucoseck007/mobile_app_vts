import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/dtos/request/verify_request_dto.dart';
import '../../data/dtos/response/verify_response_dto.dart';
import '../../../../core/error/api_error.dart';

class VerifyOtpUsecase {
  final AuthRepository repository;

  VerifyOtpUsecase(this.repository);

  Future<Either<ApiError, VerifyResponseDto>> execute(
    VerifyRequestDto dto,
  ) async {
    try {
      final response = await repository.verifyOtp(dto);
      print('VerifyOtp Success: ${response.toString()}'); // Debug log
      return Right(response);
    } catch (e) {
      print('VerifyOtp Error: ${e.toString()}'); // Debug log

      // If it's already an ApiError, return it
      if (e is ApiError) {
        return Left(e);
      }
      // For any other error, create unknown error
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }
}

final verifyOtpUsecaseProvider = Provider<VerifyOtpUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return VerifyOtpUsecase(repository);
});
