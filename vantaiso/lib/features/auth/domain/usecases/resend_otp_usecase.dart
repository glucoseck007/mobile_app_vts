import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/dtos/request/resend_otp_request_dto.dart';
import '../../../../core/data/dtos/api_response_dto.dart';

class ResendOtpUsecase {
  final AuthRepository repository;

  ResendOtpUsecase(this.repository);

  Future<Either<String, ApiResponseDto<Map<String, dynamic>>>> execute(
    ResendOtpRequestDto dto,
  ) async {
    try {
      final response = await repository.resendOtp(dto);
      return Right(response);
    } catch (e) {
      return Left(e.toString());
    }
  }
}

final resendOtpUsecaseProvider = Provider<ResendOtpUsecase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return ResendOtpUsecase(repository);
});
