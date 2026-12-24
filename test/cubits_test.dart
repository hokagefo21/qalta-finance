import 'package:bloc_test/bloc_test.dart';
import 'package:finance_tracker/cubit/auth_form_cubit.dart';
import 'package:finance_tracker/cubit/data_status.dart';
import 'package:finance_tracker/cubit/operation_form_cubit.dart';
import 'package:finance_tracker/cubit/operations_cubit.dart';
import 'package:finance_tracker/models/operation.dart';
import 'package:finance_tracker/repositories/auth_repository.dart';
import 'package:finance_tracker/repositories/operations_repository.dart';
import 'package:finance_tracker/repositories/settings_repository.dart';
import 'package:finance_tracker/utils/app_error.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuth extends Mock implements AuthRepository {}

class _MockOperations extends Mock implements OperationsRepository {}

void main() {
  final month = DateTime(2026, 12);
  final expense = Operation(
    id: '1',
    type: OperationType.expense,
    amount: 700,
    accountId: 'card',
    category: OperationCategory.cafe,
    date: DateTime(2026, 12, 3),
  );
  final income = Operation(
    id: '2',
    type: OperationType.income,
    amount: 5000,
    accountId: 'card',
    category: OperationCategory.scholarship,
    date: DateTime(2026, 12, 2),
  );

  test('коды Firebase переводятся в ошибки приложения', () {
    AppErrorType type(String code) =>
        AppError.from(FirebaseAuthException(code: code)).type;
    expect(type('invalid-credential'), AppErrorType.credentials);
    expect(type('network-request-failed'), AppErrorType.network);
    expect(type('email-already-in-use'), AppErrorType.emailInUse);
    expect(type('something-new'), AppErrorType.unknown);
  });

  late _MockAuth auth;
  late _MockOperations operations;
  late SettingsRepository settings;

  setUp(() async {
    auth = _MockAuth();
    operations = _MockOperations();
    SharedPreferences.setMockInitialValues({'operationFilter': 'income'});
    settings = SettingsRepository(await SharedPreferences.getInstance());
  });

  blocTest<AuthFormCubit, AuthFormState>(
    'неверный пароль показывает ошибку и снимает блокировку формы',
    build: () {
      when(() => auth.signIn(any(), any()))
          .thenThrow(const AppError(AppErrorType.credentials));
      return AuthFormCubit(auth);
    },
    act: (cubit) => cubit.submit('a@b.kz', 'wrong-password'),
    expect: () => const [
      AuthFormState(isSubmitting: true),
      AuthFormState(error: AppErrorType.credentials),
    ],
  );

  test('фильтр восстанавливается и не искажает итоги', () async {
    when(() => operations.watchMonth('u', month))
        .thenAnswer((_) => Stream.value([expense, income]));
    final cubit = OperationsCubit(operations, settings, 'u', month: month);
    await pumpEventQueue();
    expect(cubit.state.visible, [income]);
    expect(cubit.state.spent, 700);
    expect(cubit.state.earned, 5000);

    cubit.setFilter('cafe');
    expect(cubit.state.visible, [expense]);
    expect(settings.operationFilter, 'cafe');
    await cubit.close();
  });

  test('после ошибки загрузки повтор показывает данные', () async {
    final answers = [
      Stream<List<Operation>>.error(const AppError(AppErrorType.network)),
      Stream.value([income]),
    ];
    when(() => operations.watchMonth('u', month))
        .thenAnswer((_) => answers.removeAt(0));
    final cubit = OperationsCubit(operations, settings, 'u', month: month);
    await pumpEventQueue();
    expect(cubit.state.status, DataStatus.failure);
    expect(cubit.state.error, AppErrorType.network);

    cubit.retry();
    await pumpEventQueue();
    expect(cubit.state.status, DataStatus.success);
    expect(cubit.state.operations, [income]);
    await cubit.close();
  });

  test('двойное нажатие «Сохранить» создаёт одну операцию', () async {
    when(() => operations.add('u', expense, const []))
        .thenAnswer((_) => Future.delayed(const Duration(milliseconds: 10)));
    final cubit = OperationFormCubit(operations, 'u', const []);
    await Future.wait([cubit.save(expense), cubit.save(expense)]);
    expect(cubit.state.status, FormStatus.saved);
    verify(() => operations.add('u', expense, const [])).called(1);
    await cubit.close();
  });
}
