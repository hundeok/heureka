import 'package:flutter/services.dart';

import '../../../../core/errors/app_failure.dart';

typedef PackStringLoader = Future<String> Function(String assetPath);

class UniverseAssetDataSource {
  UniverseAssetDataSource({PackStringLoader? loadString})
    : _loadString = loadString ?? rootBundle.loadString;

  final PackStringLoader _loadString;

  Future<String> readAsset(String assetPath, {required String label}) async {
    try {
      return await _loadString(assetPath);
    } catch (error) {
      throw AppFailure(
        AppFailureCode.packRead,
        'The $label could not be read.',
        cause: error,
      );
    }
  }
}
