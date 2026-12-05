import 'package:flutter/material.dart';

import '../../commons/font_family.dart';
import '../../commons/font_size.dart';
import '../../modules/bottom_bar/model/customer_model.dart';

Widget customerSelectListTile(CustomerData customer) {
  final title = customer.contactNo != null && customer.contactNo!.isNotEmpty
      ? "${customer.customerName ?? ""} - ${customer.contactNo}"
      : "${customer.customerName ?? ""}";
  final outstanding =
      (customer.balance?.trim().isNotEmpty ?? false) ? customer.balance! : "-";
  final creditLimit = (customer.creditLimit?.trim().isNotEmpty ?? false)
      ? customer.creditLimit!
      : "-";

  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: FontSize.s16,
            color: Colors.black,
            fontFamily: FontFamily.medium,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Outstanding: $outstanding  |  Credit Limit: $creditLimit",
          style: TextStyle(
            fontSize: FontSize.s14,
            color: Colors.black54,
            fontFamily: FontFamily.regular,
          ),
        ),
      ],
    ),
  );
}
