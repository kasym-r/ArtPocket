import 'package:artpocket/data/api/api_headers.dart';
import 'package:dio/dio.dart';

const _baseUrl = 'https://api.artic.edu/api/v1/';
const _connectTimeout = Duration(seconds: 10);
const _receiveTimeout = Duration(seconds: 15);

/// Creates the HTTP client for the Art Institute of Chicago API.
Dio createDio() {
  return Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
      headers: artApiHeaders,
    ),
  );
}
