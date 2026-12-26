import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cj_jewellers/app/modules/job-work/model/jobwork_category_model.dart';

/// Admin Issue form — ek category line (multi-select detail).
class JobWorkIssueLine {
  int issueDetId;
  int purchaseDetailId;
  JobworkCategoryData category;

  final TextEditingController numberController;
  final TextEditingController pcsController;
  final TextEditingController rateController;
  final TextEditingController descriptionController;

  final TextEditingController perBoxPcsController;
  final TextEditingController boxCountController;
  final TextEditingController perPanniPcsController;
  final TextEditingController panniCountController;
  final TextEditingController perCardPcsController;
  final TextEditingController cardCountController;

  Uint8List? imageBytes; // naya photo (camera/gallery)
  String imageUrl;

  bool isBox;
  bool isPanni;
  bool isCard;
  bool isExpanded;

  JobWorkIssueLine({
    required this.category,
    this.issueDetId = 0,
    this.purchaseDetailId = 0,
    String number = '',
    String pcs = '',
    String rate = '',
    String description = '',
    this.imageBytes,
    this.imageUrl = '',
    this.isBox = true,
    this.isPanni = false,
    this.isCard = false,
    this.isExpanded = true,
    String perBoxPcs = '',
    String boxCount = '',
    String perPanniPcs = '',
    String panniCount = '',
    String perCardPcs = '',
    String cardCount = '',
  })  : numberController = TextEditingController(text: number),
        pcsController = TextEditingController(text: pcs),
        rateController = TextEditingController(text: rate),
        descriptionController = TextEditingController(text: description),
        perBoxPcsController = TextEditingController(text: perBoxPcs),
        boxCountController = TextEditingController(text: boxCount),
        perPanniPcsController = TextEditingController(text: perPanniPcs),
        panniCountController = TextEditingController(text: panniCount),
        perCardPcsController = TextEditingController(text: perCardPcs),
        cardCountController = TextEditingController(text: cardCount);

  int get number =>
      double.tryParse(numberController.text.trim())?.round() ?? 0;

  int get pcs => double.tryParse(pcsController.text.trim())?.round() ?? 0;

  double get rate => double.tryParse(rateController.text.trim()) ?? 0;

  double get amount => pcs * rate;

  bool get hasLocalImage => imageBytes != null && imageBytes!.isNotEmpty;
  bool get hasNetworkImage =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
  bool get hasImage => hasLocalImage || hasNetworkImage;

  int _toInt(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;
  double _toDouble(TextEditingController c) =>
      double.tryParse(c.text.trim()) ?? 0;

  int get perBoxPcs => _toInt(perBoxPcsController);
  int get boxCount => _toInt(boxCountController);
  int get perPanniPcs => _toInt(perPanniPcsController);
  int get panniCount => _toInt(panniCountController);
  int get perCardPcs => _toInt(perCardPcsController);
  int get cardCount => _toInt(cardCountController);

  /// Box + Panni + Card — same count × perPcs flow for each.
  int get packTotalPcs =>
      (isBox ? perBoxPcs * boxCount : 0) +
      (isPanni ? perPanniPcs * panniCount : 0) +
      (isCard ? perCardPcs * cardCount : 0);

  void syncPcsFromPacks() {
    final totalPcs = pcs;

    // ---------- BOX ----------
    if (isBox) {
      final per = perBoxPcs;
      boxCountController.text =
      (per > 0 && totalPcs > 0) ? _fmt(totalPcs / per) : '';
    }

    // ---------- PANNI ----------
    if (isPanni) {
      final per = perPanniPcs;
      panniCountController.text =
      (per > 0 && totalPcs > 0) ? _fmt(totalPcs / per) : '';
    }

    // ---------- CARD ----------
    if (isCard) {
      final per = perCardPcs;
      cardCountController.text =
      (per > 0 && totalPcs > 0) ? _fmt(totalPcs * per) : '';
    }
  }

  /// Count fields: decimal hatao, 416.67 => 417
  String _fmt(num value) => value.round().toString();

  void dispose() {
    numberController.dispose();
    pcsController.dispose();
    rateController.dispose();
    descriptionController.dispose();
    perBoxPcsController.dispose();
    boxCountController.dispose();
    perPanniPcsController.dispose();
    panniCountController.dispose();
    perCardPcsController.dispose();
    cardCountController.dispose();
  }
}