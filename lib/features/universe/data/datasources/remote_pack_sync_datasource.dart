import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/config/live_universe_config.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/universe_pack.dart';
import '../parsers/pack_manifest_parser.dart';
import '../parsers/universe_pack_parser.dart';

class RemoteManifestFetchResult {
  const RemoteManifestFetchResult({
    required this.notModified,
    this.manifest,
    this.rawJson,
    this.etag,
  });

  final bool notModified;
  final PackManifest? manifest;
  final String? rawJson;
  final String? etag;
}

class RemotePackFetchResult {
  const RemotePackFetchResult({
    required this.notModified,
    this.pack,
    this.rawJson,
    this.etag,
  });

  final bool notModified;
  final UniversePack? pack;
  final String? rawJson;
  final String? etag;
}

/// Network datasource for Stage 2 manifest & delta-pack synchronization.
///
/// Uses conditional `If-None-Match` requests (`304 Not Modified` short-circuit)
/// and validates every payload through [PackManifestParser] / [UniversePackParser]
/// before callers persist anything into local storage.
class RemotePackSyncDataSource {
  RemotePackSyncDataSource({
    required this.config,
    Dio? dio,
    this.manifestParser = const PackManifestParser(),
    this.packParser = const UniversePackParser(),
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 4),
               receiveTimeout: const Duration(seconds: 6),
               sendTimeout: const Duration(seconds: 4),
               validateStatus: (status) =>
                   status != null && (status == 200 || status == 304),
             ),
           );

  final LiveUniverseConfig config;
  final Dio _dio;
  final PackManifestParser manifestParser;
  final UniversePackParser packParser;

  bool get isConfigured => config.isRemoteConfigured;
  String get manifestEndpoint => config.manifestUrl;

  Future<RemoteManifestFetchResult> fetchManifest({String? ifNoneMatch}) async {
    if (!config.isRemoteConfigured) {
      return const RemoteManifestFetchResult(notModified: true);
    }

    final headers = <String, String>{
      ...config.defaultHeaders,
      if (ifNoneMatch != null && ifNoneMatch.isNotEmpty)
        'If-None-Match': ifNoneMatch,
    };

    try {
      final response = await _dio.get<String>(
        config.manifestUrl,
        options: Options(headers: headers, responseType: ResponseType.plain),
      );
      if (response.statusCode == 304) {
        return RemoteManifestFetchResult(notModified: true, etag: ifNoneMatch);
      }
      final raw = response.data;
      if (raw == null || raw.trim().isEmpty) {
        throw const AppFailure(
          AppFailureCode.packParse,
          'Remote manifest response was empty.',
        );
      }
      final Object? decoded = json.decode(raw);
      final manifest = manifestParser.parse(decoded);
      final etag = response.headers.value('etag');
      return RemoteManifestFetchResult(
        notModified: false,
        manifest: manifest,
        rawJson: raw,
        etag: etag,
      );
    } on AppFailure {
      rethrow;
    } on DioException catch (error) {
      throw AppFailure(
        AppFailureCode.packRead,
        'Remote manifest could not be reached.',
        cause: error,
      );
    } catch (error) {
      throw AppFailure(
        AppFailureCode.packParse,
        'Remote manifest payload was malformed.',
        cause: error,
      );
    }
  }

  Future<RemotePackFetchResult> fetchPack(
    String remoteUrl, {
    String? ifNoneMatch,
  }) async {
    final headers = <String, String>{
      ...config.defaultHeaders,
      if (ifNoneMatch != null && ifNoneMatch.isNotEmpty)
        'If-None-Match': ifNoneMatch,
    };

    try {
      final response = await _dio.get<String>(
        remoteUrl,
        options: Options(headers: headers, responseType: ResponseType.plain),
      );
      if (response.statusCode == 304) {
        return RemotePackFetchResult(notModified: true, etag: ifNoneMatch);
      }
      final raw = response.data;
      if (raw == null || raw.trim().isEmpty) {
        throw const AppFailure(
          AppFailureCode.packParse,
          'Remote universe pack response was empty.',
        );
      }
      final Object? decoded = json.decode(raw);
      final pack = packParser.parse(decoded);
      final etag = response.headers.value('etag');
      return RemotePackFetchResult(
        notModified: false,
        pack: pack,
        rawJson: raw,
        etag: etag,
      );
    } on AppFailure {
      rethrow;
    } on DioException catch (error) {
      throw AppFailure(
        AppFailureCode.packRead,
        'Remote universe pack could not be downloaded.',
        cause: error,
      );
    } catch (error) {
      throw AppFailure(
        AppFailureCode.packParse,
        'Remote universe pack payload was malformed.',
        cause: error,
      );
    }
  }
}
