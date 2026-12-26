/// Client Dart et Flutter pour SelectorAddress.
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

class AddressUnit {
  const AddressUnit({
    required this.id,
    required this.parentId,
    required this.type,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.geoPrecision,
    required this.status,
    required this.isCustom,
  });

  factory AddressUnit.fromJson(Map<String, dynamic> json) => AddressUnit(
        id: json['id'] as String,
        parentId: json['parent_id'] as String?,
        type: json['type'] as String,
        name: json['name'] as String,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        geoPrecision: json['geo_precision'] as String,
        status: json['status'] as String,
        isCustom: json['is_custom'] as bool,
      );

  final String id;
  final String? parentId;
  final String type;
  final String name;
  final double? latitude;
  final double? longitude;
  final String geoPrecision;
  final String status;
  final bool isCustom;
}

class SelectorAddressException implements Exception {
  const SelectorAddressException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'SelectorAddressException($statusCode): $body';
}

class SelectorAddressClient {
  SelectorAddressClient({
    required this.baseUrl,
    required this.apiKey,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  final Uri baseUrl;
  final String apiKey;
  final http.Client _http;

  /// Renvoie le prochain niveau visible, ou les résultats de la recherche [q].
  Future<List<AddressUnit>> fetchChildren({
    String? parentId,
    String? profileCode,
    String? targetType,
    String? q,
  }) async {
    final uri = baseUrl.resolve('/v1/units/children').replace(
      queryParameters: {
        if (parentId != null) 'parent_id': parentId,
        if (profileCode != null) 'profile_code': profileCode,
        if (targetType != null) 'target_type': targetType,
        if (q != null) 'q': q,
      },
    );
    final body = _decode(await _http.get(uri, headers: {'X-API-Key': apiKey}));
    return [
      for (final item in body['items'] as List<dynamic>)
        AddressUnit.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// Propose une unité absente. Elle reste PENDING_REVIEW jusqu'à sa modération.
  Future<AddressUnit> submitManualUnit({
    required String parentId,
    required String type,
    required String name,
  }) async {
    final response = await _http.post(
      baseUrl.resolve('/v1/units/manual'),
      headers: {'Content-Type': 'application/json', 'X-API-Key': apiKey},
      body: jsonEncode({'parent_id': parentId, 'type': type, 'name': name}),
    );
    return AddressUnit.fromJson(_decode(response));
  }

  void close() => _http.close();

  Map<String, dynamic> _decode(http.Response response) {
    final body = utf8.decode(response.bodyBytes);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SelectorAddressException(response.statusCode, body);
    }
    return jsonDecode(body) as Map<String, dynamic>;
  }
}
