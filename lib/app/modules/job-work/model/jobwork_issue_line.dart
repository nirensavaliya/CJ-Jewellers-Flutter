import 'package:flutter/material.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_category_model.dart';

/// Admin Issue form — ek category line (multi-select detail).
class JobWorkIssueLine {
  int issueDetId;
  JobworkCategoryData category;
  final TextEditingController numberController;
  final TextEditingController pcsController;
  final TextEditingController rateController;
  final TextEditingController descriptionController;

  JobWorkIssueLine({
    required this.category,
    this.issueDetId = 0,
    String number = '',
    String pcs = '',
    String rate = '',
    String description = '',
  })  : numberController = TextEditingController(text: number),
        pcsController = TextEditingController(text: pcs),
        rateController = TextEditingController(text: rate),
        descriptionController = TextEditingController(text: description);

  int get number =>
      double.tryParse(numberController.text.trim())?.round() ?? 0;

  int get pcs => double.tryParse(pcsController.text.trim())?.round() ?? 0;

  double get rate => double.tryParse(rateController.text.trim()) ?? 0;

  double get amount => pcs * rate;

  void dispose() {
    numberController.dispose();
    pcsController.dispose();
    rateController.dispose();
    descriptionController.dispose();
  }
}
