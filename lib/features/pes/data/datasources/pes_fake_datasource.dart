import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/pes_area_model.dart';
import 'pes_remote_datasource.dart';

/// API fake: lê as áreas do PES a partir do JSON em assets.
class PesFakeDataSource implements PesRemoteDataSource {
  static const _asset = 'assets/data/pes_imd_ufrn.json';

  @override
  Future<List<PesAreaModel>> getAreas() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final raw = await rootBundle.loadString(_asset);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['gradesCurriculares'] as List)
        .map((e) => PesAreaModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
