import '../models/bank_statement.dart';
import '../services/statement_file_service.dart';
import '../utils/app_error.dart';
import '../utils/kaspi_statement_parser.dart';

class StatementRepository {
  const StatementRepository(this._files);

  final StatementFileService _files;

  /// Выписка из выбранного файла или null, если файл не выбран.
  Future<BankStatement?> pick() async {
    final BankStatement? statement;
    try {
      final text = await _files.pickText();
      if (text == null) return null;
      statement = parseKaspiStatement(text);
    } catch (_) {
      // Повреждённый файл, пароль или не PDF: для пользователя это одно и то же.
      throw const AppError(AppErrorType.statement);
    }
    if (statement == null) throw const AppError(AppErrorType.statement);
    return statement;
  }
}
