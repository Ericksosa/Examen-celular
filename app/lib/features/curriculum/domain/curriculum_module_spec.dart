import 'dart:convert';

/// Node types, from the top of the tree to the bottom. A child's type must
/// come after its parent's (levels may be skipped, e.g. a grade directly at
/// the root in the generic module).
enum CurriculumNodeType { level, cycle, grade, area, competency, indicator }

/// One node of a curriculum module, as read from the JSON asset.
class CurriculumNodeSpec {
  const CurriculumNodeSpec({
    required this.id,
    required this.type,
    required this.name,
    required this.sortOrder,
    this.parentId,
    this.code = '',
  });

  /// Stable id, unique across all modules (prefix it with the module id).
  /// Teachers' tags point to it, so it must never change between versions.
  final String id;
  final String? parentId;
  final CurriculumNodeType type;
  final String code;
  final String name;

  /// Position among its siblings.
  final int sortOrder;
}

/// A curriculum module (country or generic) parsed from
/// `assets/curriculum/<id>.json`. Format: docs/formato-curriculo.md.
class CurriculumModuleSpec {
  const CurriculumModuleSpec({
    required this.id,
    required this.country,
    required this.name,
    required this.language,
    required this.version,
    required this.nodes,
  });

  final String id;

  /// ISO 3166-1 alpha-2 (e.g. "DO"), or empty for the generic module.
  final String country;
  final String name;

  /// BCP 47 language of the names (e.g. "es").
  final String language;

  /// Bumped on every content change; the app re-imports when it grows.
  final int version;

  /// All nodes, flattened, parents before children.
  final List<CurriculumNodeSpec> nodes;

  /// Parses and validates a module. Throws [FormatException] naming the
  /// offending node, so a bad file fails loudly in tests, never silently.
  static CurriculumModuleSpec parse(String source) {
    final Object? root;
    try {
      root = jsonDecode(source);
    } on FormatException catch (e) {
      throw FormatException('invalid JSON: ${e.message}');
    }
    if (root is! Map<String, Object?>) {
      throw const FormatException('module must be a JSON object');
    }
    final id = _string(root, 'id', 'module');
    final version = root['version'];
    if (version is! int || version < 1) {
      throw FormatException('module $id: "version" must be an integer ≥ 1');
    }

    final nodes = <CurriculumNodeSpec>[];
    final seen = <String>{};

    void walk(Object? list, CurriculumNodeSpec? parent, String path) {
      if (list == null) return;
      if (list is! List) throw FormatException('$path: "nodes" must be a list');
      for (final (i, raw) in list.indexed) {
        final where = '$path[$i]';
        if (raw is! Map<String, Object?>) {
          throw FormatException('$where: node must be an object');
        }
        final nodeId = _string(raw, 'id', where);
        if (!seen.add(nodeId)) {
          throw FormatException('$where: duplicate id "$nodeId"');
        }
        final typeName = _string(raw, 'type', nodeId);
        final type = CurriculumNodeType.values
            .where((t) => t.name == typeName)
            .firstOrNull;
        if (type == null) {
          throw FormatException('$nodeId: unknown type "$typeName"');
        }
        if (parent != null && type.index <= parent.type.index) {
          throw FormatException(
            '$nodeId: a ${type.name} cannot be inside a ${parent.type.name}',
          );
        }
        final code = raw['code'];
        if (code != null && code is! String) {
          throw FormatException('$nodeId: "code" must be a string');
        }
        final node = CurriculumNodeSpec(
          id: nodeId,
          parentId: parent?.id,
          type: type,
          code: (code as String?) ?? '',
          name: _string(raw, 'name', nodeId),
          sortOrder: i,
        );
        nodes.add(node);
        walk(raw['children'], node, nodeId);
      }
    }

    walk(root['nodes'], null, id);
    final country = root['country'];
    if (country != null && country is! String) {
      throw FormatException('module $id: "country" must be a string');
    }
    return CurriculumModuleSpec(
      id: id,
      country: (country as String?) ?? '',
      name: _string(root, 'name', id),
      language: _string(root, 'language', id),
      version: version,
      nodes: nodes,
    );
  }

  static String _string(Map<String, Object?> map, String key, String where) {
    final v = map[key];
    if (v is! String || v.trim().isEmpty) {
      throw FormatException('$where: "$key" is required (text)');
    }
    return v.trim();
  }
}
