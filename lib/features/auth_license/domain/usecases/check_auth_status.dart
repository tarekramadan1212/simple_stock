import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/shop_profile.dart';
import '../repositories/auth_repository.dart';

class CheckAuthStatus implements UseCase<ShopProfile?, NoParams> {
  final AuthRepository repository;

  CheckAuthStatus(this.repository);

  @override
  Future<Either<Failure, ShopProfile?>> call(NoParams params) async {
    return await repository.getActiveSession();
  }
}
