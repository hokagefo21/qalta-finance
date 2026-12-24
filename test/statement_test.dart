import 'dart:io';

import 'package:finance_tracker/models/bank_statement.dart';
import 'package:finance_tracker/models/operation.dart';
import 'package:finance_tracker/utils/kaspi_statement_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';

/// Все данные в test/fixtures/sample_statement.pdf вымышлены.
Future<String> readSample() async {
  await pdfrxInitialize();
  final document = await PdfDocument.openData(
    File('test/fixtures/sample_statement.pdf').readAsBytesSync(),
  );
  final text = (await document.pages.single.loadText())!.fullText;
  await document.dispose();
  return text;
}

void main() {
  test('PDF превращается в список операций', () async {
    final statement = parseKaspiStatement(await readSample())!;
    expect(statement.closing, (date: DateTime(2026, 12, 10), balance: 48350));
    expect(statement.rows, hasLength(10));
    expect(
      statement.rows.first,
      StatementRow(
        date: DateTime(2026, 12, 10),
        amount: 2450,
        kind: StatementRowKind.expense,
        details: 'Супермаркет Пример',
      ),
    );
    expect(statement.rows.map((row) => row.kind), [
      StatementRowKind.expense,
      StatementRowKind.expense,
      StatementRowKind.income,
      StatementRowKind.ownTransfer,
      StatementRowKind.cashOut,
      StatementRowKind.expense,
      StatementRowKind.expense,
      // «+ Покупка» это возврат денег.
      StatementRowKind.income,
      StatementRowKind.expense,
      StatementRowKind.expense,
    ]);
    // 2 499,60 округляется до целых тенге.
    expect(statement.rows[5].amount, 2500);
  });

  test('чужой документ не принимается за выписку', () {
    expect(parseKaspiStatement('Договор аренды'), isNull);
    expect(parseKaspiStatement('Kaspi Gold без операций'), isNull);
  });

  test('категория угадывается по названию', () {
    expect(guessCategory('Супермаркет Пример'), OperationCategory.groceries);
    expect(guessCategory('Yandex.Go'), OperationCategory.transport);
    expect(guessCategory('Что-то новое'), OperationCategory.other);
  });
}
