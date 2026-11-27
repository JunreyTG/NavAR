import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';

/// Loads the static, embedded-buffer triangle glTF produced by prepare_ar_models.
/// Rejects unsupported layouts rather than silently rendering the wrong geometry.
class ArModel {
  ArModel(this.primitives);
  final List<Map<String, dynamic>> primitives;
  static Future<ArModel> load(String path) async =>
      decode(await rootBundle.loadString(path));

  static ArModel decode(String source) {
    final doc = jsonDecode(source) as Map<String, dynamic>;
    if ((doc['asset'] as Map)['version'] != '2.0') {
      throw const FormatException('Expected glTF 2.0');
    }
    final buffers = (doc['buffers'] as List).map((raw) {
      final uri = Uri.parse((raw as Map)['uri'] as String);
      if (uri.scheme != 'data') {
        throw const FormatException('AR model buffers must be embedded');
      }
      final bytes = uri.data!.contentAsBytes();
      if (bytes.length != raw['byteLength']) {
        throw const FormatException('Invalid AR model buffer length');
      }
      return ByteData.sublistView(bytes);
    }).toList();
    Float32List read(int index) {
      final a = (doc['accessors'] as List)[index] as Map;
      if (a['type'] != 'VEC3' ||
          a['componentType'] != 5126 ||
          a.containsKey('sparse')) {
        throw const FormatException('Expected static float VEC3 accessor');
      }
      final view = (doc['bufferViews'] as List)[a['bufferView'] as int] as Map;
      final bytes = buffers[view['buffer'] as int];
      final start = ((view['byteOffset'] as int?) ?? 0) +
          ((a['byteOffset'] as int?) ?? 0);
      final count = a['count'] as int;
      final stride = (view['byteStride'] as int?) ?? 12;
      if (count <= 0 ||
          stride < 12 ||
          start + (count - 1) * stride + 12 > bytes.lengthInBytes) {
        throw const FormatException('AR accessor exceeds buffer bounds');
      }
      return Float32List.fromList(List<double>.generate(
          count * 3,
          (i) => bytes.getFloat32(
              start + (i ~/ 3) * stride + (i % 3) * 4, Endian.little)));
    }

    final result = <Map<String, dynamic>>[];
    for (final mesh in doc['meshes'] as List) {
      for (final raw in (mesh as Map)['primitives'] as List) {
        final p = raw as Map;
        if (p.containsKey('indices') || (p['mode'] ?? 4) != 4) {
          throw const FormatException('AR assets must use expanded triangles');
        }
        final attributes = p['attributes'] as Map;
        final positions = read(attributes['POSITION'] as int);
        final normals = read(attributes['NORMAL'] as int);
        if (positions.length % 9 != 0 ||
            positions.length != normals.length ||
            positions.any((v) => !v.isFinite) ||
            normals.any((v) => !v.isFinite)) {
          throw const FormatException('Invalid AR triangle geometry');
        }
        final material =
            (doc['materials'] as List)[p['material'] as int] as Map;
        final color = ((material['pbrMetallicRoughness']
                as Map)['baseColorFactor'] as List)
            .map((v) => (v as num).toDouble())
            .toList();
        result
            .add({'positions': positions, 'normals': normals, 'color': color});
      }
    }
    if (result.isEmpty) throw const FormatException('AR model has no geometry');
    return ArModel(result);
  }
}
