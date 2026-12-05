
import '../repositories/auth_repository.dart';

class GetCurrentUserId
{
  final AuthRepository repository;
  GetCurrentUserId({required this.repository});

  String call() => repository.currentUserId;
}