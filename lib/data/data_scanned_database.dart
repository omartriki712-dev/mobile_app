
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class HiveProvider extends ChangeNotifier {
  final Box box = Hive.box('scanned_invoices');
  final Box statistics = Hive.box('statistics');

  Future<void> addData(
    String date,
    String controlInvoiceNumber,
    String traderSystemInvoiceNumber,
    String supplier,
    dynamic netAmount,
    String currency,
    dynamic tva,
    dynamic vatRate,
    dynamic total,
    String category,
    String paymentMethod,
    String referenceMobileMoney,
    String notes,
  ) async {
    DateTime dateObject = DateFormat("yyyy/MM/dd").parse(date);
    String monthName = DateFormat.MMM().format(dateObject);
    dynamic stat = await statistics.get(monthName);
    double data = stat != null ?  double.parse(stat.toString()) : 0;
    data += double.parse(total);
    final length = box.length;
    await statistics.put(monthName, data.toString());
    await box.put(length.toString(), {
      'controlInvoiceNumber': controlInvoiceNumber,
      'traderSystemInvoiceNumber': traderSystemInvoiceNumber,
      'date': date,
      'supplier': supplier,
      'netAmount': netAmount,
      'currency': currency,
      'vatRate': vatRate,
      'total': total,
      'category': category,
      'tva': tva,
      'paymentMethod': paymentMethod,
      'referenceMobileMoney': referenceMobileMoney,
      'notes': notes,
    });
    notifyListeners();
  }

  Map<String, Map<String, String>> getAllData() {
    return box.toMap().map(
      (key, value) => MapEntry(key.toString(), Map<String, String>.from(value)),
    );
  }

  Future<void> updateData(
    String id,
    String date,
    String controlInvoiceNumber,
    String traderSystemInvoiceNumber,
    String supplier,
    dynamic netAmount,
    String currency,
    dynamic tva,
    dynamic vatRate,
    dynamic total,
    String category,
    String paymentMethod,
    String referenceMobileMoney,
    String notes,
  ) async {
    print(date);
    DateTime dateObject = DateFormat("yyyy/MM/dd").parse(date);
    String monthName = DateFormat.MMM().format(dateObject);
    print(monthName);
    final instance = await box.get(id);
    if (instance == null) {
      throw Exception("invoice not found");
    }

    String instanceMonth = DateFormat.MMM().format(
      DateFormat("yyyy/MM/dd").parse(instance['date']),
    );
    double newStat = double.parse((await statistics.get(monthName)).toString());
    double oldStat = double.parse(
      (await statistics.get(instanceMonth)).toString(),
    );
    if (instanceMonth == monthName) {
      newStat -= double.parse(instance['total']);
      newStat += double.parse(total);
    } else {
      oldStat -= double.parse(total);
      newStat += double.parse(total);
      await statistics.put(instanceMonth, oldStat);
    }
    await statistics.put(monthName, newStat);
    if (box.containsKey(id.toString())) {
      await box.put(id.toString(), {
        'controlInvoiceNumber': controlInvoiceNumber,
        'traderSystemInvoiceNumber': traderSystemInvoiceNumber,
        'date': date,
        'supplier': supplier,
        'netAmount': netAmount,
        'currency': currency,
        'vatRate': vatRate,
        'total': total,
        'category': category,
        'tva': tva,
        'paymentMethod': paymentMethod,
        'referenceMobileMoney': referenceMobileMoney,
        'notes': notes,
      });
      notifyListeners();
    }
  }

  Future<void> deleteData(String id) async {
    dynamic content = box.get(id);
    if (content != null) {
      DateTime dateObject = DateFormat("dd/MM/yyyy").parse(content['date']);
      String monthName = DateFormat.MMM().format(dateObject);
      dynamic stat = statistics.get(monthName);
      if (stat != null) {
        stat = double.parse(stat);
        stat -= double.parse(content['total']);
        await statistics.put(monthName, stat.toString());
      }
    }
    await box.delete(id);
    notifyListeners();
  }
}
