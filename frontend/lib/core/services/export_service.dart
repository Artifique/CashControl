import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/income_model.dart';
import '../models/expense_model.dart';
import 'income_service.dart';
import 'expense_service.dart';

class ExportService {
  final _incomeService = IncomeService();
  final _expenseService = ExpenseService();
  final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  final _currency = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA');

  Future<void> exportCsv({int? year, int? month}) async {
    final now = DateTime.now();
    final y = year ?? now.year;
    final m = month ?? now.month;

    final incomes = await _incomeService.getByMonth(y, m);
    final expenses = await _expenseService.getByMonth(y, m);

    final buffer = StringBuffer();
    buffer.writeln('Type;Date;Montant;Catégorie;Description;Mode paiement');

    for (final inc in incomes) {
      buffer.writeln(_csvRow('Revenu', inc.date, inc.montant, inc.category?.nom ?? '', inc.description ?? '', ''));
    }
    for (final exp in expenses) {
      buffer.writeln(_csvRow('Dépense', exp.date, exp.montant, exp.category?.nom ?? '', exp.description ?? '', exp.modePaiement));
    }

    final totalIn = incomes.fold<double>(0, (s, e) => s + e.montant);
    final totalOut = expenses.fold<double>(0, (s, e) => s + e.montant);
    buffer.writeln();
    buffer.writeln('Bilan;;${_currency.format(totalIn - totalOut)};;;');
    buffer.writeln('Total revenus;;${_currency.format(totalIn)};;;');
    buffer.writeln('Total dépenses;;${_currency.format(totalOut)};;;');

    await Share.share(buffer.toString(), subject: 'CashControl_export_${y}_$m.csv');
  }

  Future<void> exportPdf({int? year, int? month}) async {
    final now = DateTime.now();
    final y = year ?? now.year;
    final m = month ?? now.month;
    final monthLabel = DateFormat('MMMM yyyy', 'fr_FR').format(DateTime(y, m));

    final incomes = await _incomeService.getByMonth(y, m);
    final expenses = await _expenseService.getByMonth(y, m);
    final totalIn = incomes.fold<double>(0, (s, e) => s + e.montant);
    final totalOut = expenses.fold<double>(0, (s, e) => s + e.montant);

    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(level: 0, child: pw.Text('CashControl — Rapport $monthLabel')),
          pw.SizedBox(height: 12),
          pw.Text('Revenus : ${_currency.format(totalIn)}'),
          pw.Text('Dépenses : ${_currency.format(totalOut)}'),
          pw.Text('Solde : ${_currency.format(totalIn - totalOut)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 20),
          pw.Text('Revenus', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          ...incomes.map((i) => pw.Text('${_dateFormat.format(i.date)} — ${i.category?.nom ?? ''} — ${_currency.format(i.montant)}')),
          pw.SizedBox(height: 16),
          pw.Text('Dépenses', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          ...expenses.map((e) => pw.Text('${_dateFormat.format(e.date)} — ${e.category?.nom ?? ''} — ${_currency.format(e.montant)}')),
        ],
      ),
    );

    final bytes = await pdf.save();
    await Share.shareXFiles(
      [XFile.fromData(Uint8List.fromList(bytes), name: 'cashcontrol_$y\_$m.pdf', mimeType: 'application/pdf')],
      subject: 'Rapport CashControl',
    );
  }

  String _csvRow(String type, DateTime date, double amount, String category, String desc, String mode) {
    String esc(String s) => '"${s.replaceAll('"', '""')}"';
    return '${esc(type)};${_dateFormat.format(date)};${amount.toStringAsFixed(0)};${esc(category)};${esc(desc)};${esc(mode)}';
  }
}
