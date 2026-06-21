import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../entities/employee_entity.dart';
import '../../repositories/auth_repository.dart';
import '../base/base_usecase.dart';

class LoginParams {
  final String employeeNumber;
  final String password;

  const LoginParams({
    required this.employeeNumber,
    required this.password,
  });
}

class LoginUseCase extends BaseUseCase<EmployeeEntity, LoginParams> {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  @override
  Future<Either<Failure, EmployeeEntity>> call(LoginParams params) {
    return _repository.login(
      employeeNumber: params.employeeNumber,
      password: params.password,
    );
  }
}
