import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../entities/employee_entity.dart';
import '../../repositories/auth_repository.dart';
import '../base/base_usecase.dart';

class GetCurrentUserUseCase extends BaseUseCase<EmployeeEntity?, NoParams> {
  final AuthRepository _repository;

  GetCurrentUserUseCase(this._repository);

  @override
  Future<Either<Failure, EmployeeEntity?>> call(NoParams params) {
    return _repository.getCurrentUser();
  }
}
