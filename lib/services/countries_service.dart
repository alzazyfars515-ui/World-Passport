import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/country.dart';

class CountryPage {
  final List<Country> countries;
  final int nextOffset;
  final bool hasMore;
  const CountryPage(this.countries, this.nextOffset, this.hasMore);
}

class CountriesService {
  static const pageSize = 50;
  final Dio _dio;
  final Map<int, Future<CountryPage>> _pages = {};

  CountriesService({Dio? dio})
      : _dio = dio ?? Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
        ));

  Future<CountryPage> fetchPage(int offset) async {
    // Share successful and in-flight pages; failed requests remain retryable.
    final pending = _pages.putIfAbsent(offset, () => _requestPage(offset));
    try {
      return await pending;
    } catch (_) {
      if (identical(_pages[offset], pending)) _pages.remove(offset);
      rethrow;
    }
  }

  void forgetPage(int offset) => _pages.remove(offset);

  Future<CountryPage> _requestPage(int offset) async {
    try {
      final response = await _dio.get<List<int>>(
        'https://countries.dev/countries',
        queryParameters: {
          'limit': pageSize, 'offset': offset, 'sort': 'name', 'order': 'asc',
        },
        options: Options(responseType: ResponseType.bytes),
      );
      final decoded = jsonDecode(utf8.decode(response.data!));
      final raw = decoded is List ? decoded : decoded is Map ? decoded['value'] : null;
      if (raw is! List) throw const FormatException('Expected country list');
      final countries = <Country>[];
      for (final item in raw) {
        if (item is! Map) throw const FormatException('Invalid country record');
        final country = Country.fromJson(Map<String, dynamic>.from(item));
        if (country.code.isNotEmpty) countries.add(country);
      }
      if (raw.isNotEmpty && countries.isEmpty) {
        throw const FormatException('No valid country codes');
      }
      return CountryPage(countries, offset + raw.length, raw.length >= pageSize);
    } on DioException catch (error) {
      throw CountryRequestException(_dioMessage(error));
    } on FormatException {
      throw const CountryRequestException('The server returned invalid country data.');
    }
  }

  Future<List<Country>> fetchAll() async {
    final result = <String, Country>{};
    var offset = 0;
    while (true) {
      final page = await fetchPage(offset);
      final before = result.length;
      for (final country in page.countries) {
        result[country.code] = country;
      }
      if (page.countries.isNotEmpty && result.length == before) {
        forgetPage(offset);
        throw const CountryRequestException('The server repeated a page. Please retry.');
      }
      if (!page.hasMore) break;
      if (page.nextOffset <= offset || page.nextOffset > 1000) {
        forgetPage(offset);
        throw const CountryRequestException('Unexpected pagination response.');
      }
      offset = page.nextOffset;
    }
    return result.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  void close() => _dio.close(force: true);
}

class CountryRequestException implements Exception {
  final String message;
  const CountryRequestException(this.message);
  @override
  String toString() => message;
}

String _dioMessage(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Connection timed out. Check your internet and try again.';
    case DioExceptionType.connectionError:
      return 'Unable to connect. Check your internet connection.';
    case DioExceptionType.badResponse:
      return 'Server request failed (HTTP ${error.response?.statusCode ?? "unknown"}). Please retry.';
    case DioExceptionType.badCertificate:
      return 'The server certificate could not be verified.';
    case DioExceptionType.cancel:
      return 'The request was cancelled. Please retry.';
    default:
      return 'Could not load countries. Check your connection and try again.';
  }
}
