// Marketplace search + filter logic (pure Dart)
//
// Tests the filtering logic that lives in MarketplaceScreen without
// spinning up Flutter widgets or Firebase.  We extract the pure filtering
// into helper functions here so they can be unit-tested in isolation.

import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/study_material.dart';
import 'package:univault/models/material_type.dart';

// ── Replicated filtering helpers (mirror MarketplaceScreen logic) ─────────────

List<StudyMaterial> filterBySearch(List<StudyMaterial> materials, String query) {
  if (query.isEmpty) return materials;
  return materials
      .where((m) => m.title.toLowerCase().contains(query.toLowerCase()))
      .toList();
}

List<StudyMaterial> filterByDegree(List<StudyMaterial> materials, String? degreeId) {
  if (degreeId == null) return materials;
  return materials.where((m) => m.courseId == degreeId).toList();
}

List<StudyMaterial> filterBySubject(List<StudyMaterial> materials, String? subjectName) {
  if (subjectName == null) return materials;
  return materials.where((m) => m.subjectName == subjectName).toList();
}

List<StudyMaterial> excludeOwnAndUnlocked(
  List<StudyMaterial> all,
  String userId,
  Set<String> unlockedIds,
) {
  return all.where((m) {
    if (m.authorId == userId) return false;
    if (unlockedIds.contains(m.id)) return false;
    return true;
  }).toList();
}

// ── Fixtures ──────────────────────────────────────────────────────────────────

StudyMaterial _mat({
  required String id,
  required String title,
  String courseId = 'leic',
  String courseName = 'L.EIC',
  String subjectName = 'AED',
  String authorId = 'author_x',
  String authorName = 'author_y',
}) =>
    StudyMaterial(
      id: id,
      title: title,
      description: '',
      fileURL: '',
      type: MaterialType.pdf,
      unlockCost: 5,
      likeCount: 0,
      authorId: authorId,
      authorName: authorName,
      courseId: courseId,
      courseName: courseName,
      subjectName: subjectName,
      likedBy: [],
    );

void main() {
  final materials = [
    _mat(id: 'm1', title: 'Resumo AED', subjectName: 'AED'),
    _mat(id: 'm2', title: 'Resumo RCOM', subjectName: 'RCOM'),
    _mat(id: 'm3', title: 'Apontamentos Estruturas', courseId: 'lec', courseName: 'L.EC', subjectName: 'Estruturas'),
    _mat(id: 'm4', title: 'Resumo Compiladores', subjectName: 'COM'),
    _mat(id: 'm5', title: 'Resumo AED avançado', subjectName: 'AED'),
  ];

  // ── Search filter ────────────────────────────────────────────────────────────

  group('filterBySearch', () {
    test('empty query returns all', () {
      expect(filterBySearch(materials, ''), materials);
    });

    test('case-insensitive match', () {
      final result = filterBySearch(materials, 'aed');
      expect(result.map((m) => m.id), containsAll(['m1', 'm5']));
      expect(result.length, 2);
    });

    test('partial title match works', () {
      final result = filterBySearch(materials, 'RCOM');
      expect(result.length, 1);
      expect(result.first.id, 'm2');
    });

    test('no match returns empty list', () {
      final result = filterBySearch(materials, 'xyzzy');
      expect(result, isEmpty);
    });

    test('full title match returns single item', () {
      final result = filterBySearch(materials, 'Resumo Compiladores');
      expect(result.length, 1);
      expect(result.first.id, 'm4');
    });
  });

  // ── Degree filter ────────────────────────────────────────────────────────────

  group('filterByDegree', () {
    test('null returns all', () {
      expect(filterByDegree(materials, null), materials);
    });

    test('known degree filters correctly', () {
      final result = filterByDegree(materials, 'leic');
      expect(result.every((m) => m.courseId == 'leic'), isTrue);
      expect(result.map((m) => m.id), containsAll(['m1', 'm2', 'm4', 'm5']));
    });

    test('unknown degree returns empty list', () {
      expect(filterByDegree(materials, 'lem'), isEmpty);
    });

    test('cross-degree filter isolates correctly', () {
      final lecOnly = filterByDegree(materials, 'lec');
      expect(lecOnly.length, 1);
      expect(lecOnly.first.id, 'm3');
    });
  });

  // ── Subject filter ───────────────────────────────────────────────────────────

  group('filterBySubject', () {
    test('null returns all', () {
      expect(filterBySubject(materials, null), materials);
    });

    test('known subject filters correctly', () {
      final result = filterBySubject(materials, 'AED');
      expect(result.map((m) => m.id), containsAll(['m1', 'm5']));
      expect(result.length, 2);
    });

    test('unknown subject returns empty list', () {
      expect(filterBySubject(materials, 'Álgebra'), isEmpty);
    });
  });

  // ── Combined filters ─────────────────────────────────────────────────────────

  group('combined filters', () {
    test('degree + subject narrows correctly', () {
      var result = filterByDegree(materials, 'leic');
      result = filterBySubject(result, 'AED');
      expect(result.length, 2);
      expect(result.every((m) => m.subjectName == 'AED'), isTrue);
    });

    test('search + degree + subject returns precise result', () {
      var result = filterBySearch(materials, 'avançado');
      result = filterByDegree(result, 'leic');
      result = filterBySubject(result, 'AED');
      expect(result.length, 1);
      expect(result.first.id, 'm5');
    });
  });

  // ── Exclusion logic ──────────────────────────────────────────────────────────

  group('excludeOwnAndUnlocked', () {
    final withOwn = [
      _mat(id: 'own1', title: 'My note', authorId: 'me'),
      _mat(id: 'unlocked1', title: 'Already unlocked', authorId: 'other'),
      _mat(id: 'visible1', title: 'Buy me', authorId: 'other'),
    ];

    test('own materials are excluded', () {
      final result = excludeOwnAndUnlocked(withOwn, 'me', {});
      expect(result.any((m) => m.id == 'own1'), isFalse);
    });

    test('unlocked materials are excluded', () {
      final result = excludeOwnAndUnlocked(withOwn, 'me', {'unlocked1'});
      expect(result.any((m) => m.id == 'unlocked1'), isFalse);
    });

    test('purchasable materials remain', () {
      final result = excludeOwnAndUnlocked(withOwn, 'me', {'unlocked1'});
      expect(result.any((m) => m.id == 'visible1'), isTrue);
    });

    test('empty unlocked set only removes own', () {
      final result = excludeOwnAndUnlocked(withOwn, 'me', {});
      expect(result.length, 2); // unlocked1 and visible1 remain
    });
  });
}