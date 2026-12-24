import 'package:file_selector/file_selector.dart';
import 'package:pdfrx/pdfrx.dart';

/// Выбор PDF на телефоне и чтение его текста. Файл никуда не отправляется.
class StatementFileService {
  const StatementFileService();

  /// Текст выбранного PDF или null, если пользователь передумал.
  Future<String?> pickText() async {
    const pdf = XTypeGroup(
      label: 'PDF',
      extensions: ['pdf'],
      mimeTypes: ['application/pdf'],
      uniformTypeIdentifiers: ['com.adobe.pdf'],
    );
    final file = await openFile(acceptedTypeGroups: const [pdf]);
    if (file == null) return null;
    await pdfrxFlutterInitialize();
    final document = await PdfDocument.openData(await file.readAsBytes());
    try {
      final pages = <String>[];
      for (final page in document.pages) {
        pages.add((await page.loadText())?.fullText ?? '');
      }
      return pages.join('\n');
    } finally {
      await document.dispose();
    }
  }
}
