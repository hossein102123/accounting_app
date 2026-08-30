import 'package:flutter/material.dart';

class InvoiceFormItem {
  final TextEditingController descriptionController;
  final TextEditingController quantityController;
  final TextEditingController unitPriceController;
  final TextEditingController discountController;
  final TextEditingController taxController;

  InvoiceFormItem({
    String description = '',
    String quantity = '1',
    String unitPrice = '0',
    String discount = '0',
    String tax = '0',
  })  : descriptionController = TextEditingController(text: description),
        quantityController = TextEditingController(text: quantity),
        unitPriceController = TextEditingController(text: unitPrice),
        discountController = TextEditingController(text: discount),
        taxController = TextEditingController(text: tax);

  double get totalPrice {
    final qty = int.tryParse(quantityController.text) ?? 0;
    final price = double.tryParse(unitPriceController.text) ?? 0;
    final disc = double.tryParse(discountController.text) ?? 0;
    final tx = double.tryParse(taxController.text) ?? 0;
    return (qty * price) - disc + tx;
  }

  void dispose() {
    descriptionController.dispose();
    quantityController.dispose();
    unitPriceController.dispose();
    discountController.dispose();
    taxController.dispose();
  }
}
