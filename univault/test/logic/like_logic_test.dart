// Like/unlike toggle logic (pure Dart)
//
// Pure unit tests for like/unlike toggling logic — no Firebase required.

import 'package:flutter_test/flutter_test.dart';

// Mirrors the toggle logic in MaterialDetailScreen and FirestoreService
int toggleLikeCount(int currentCount, bool wasLiked) {
  return wasLiked ? currentCount - 1 : currentCount + 1;
}

List<String> toggleLikedBy(List<String> likedBy, String userId, bool wasLiked) {
  final updated = List<String>.from(likedBy);
  if (wasLiked) {
    updated.remove(userId);
  } else {
    if (!updated.contains(userId)) updated.add(userId);
  }
  return updated;
}

bool isLikedBy(List<String> likedBy, String userId) => likedBy.contains(userId);

void main() {
  group('toggleLikeCount', () {
    test('liking increments count', () {
      expect(toggleLikeCount(3, false), 4);
    });

    test('unliking decrements count', () {
      expect(toggleLikeCount(3, true), 2);
    });

    test('liking from zero gives one', () {
      expect(toggleLikeCount(0, false), 1);
    });
  });

  group('toggleLikedBy', () {
    test('adds userId when not already liked', () {
      final result = toggleLikedBy(['a', 'b'], 'c', false);
      expect(result, containsAll(['a', 'b', 'c']));
      expect(result.length, 3);
    });

    test('removes userId when already liked', () {
      final result = toggleLikedBy(['a', 'b', 'c'], 'b', true);
      expect(result, isNot(contains('b')));
      expect(result.length, 2);
    });

    test('duplicate like does not add userId twice', () {
      final result = toggleLikedBy(['a'], 'a', false);
      // wasLiked=false but user is already in list — idempotent add
      expect(result.where((id) => id == 'a').length, 1);
    });

    test('original list is not mutated', () {
      final original = ['a', 'b'];
      toggleLikedBy(original, 'c', false);
      expect(original.length, 2); // unchanged
    });
  });

  group('isLikedBy', () {
    test('returns true if userId is in likedBy', () {
      expect(isLikedBy(['a', 'b'], 'a'), isTrue);
    });

    test('returns false if userId is not in likedBy', () {
      expect(isLikedBy(['a', 'b'], 'c'), isFalse);
    });

    test('returns false for empty list', () {
      expect(isLikedBy([], 'a'), isFalse);
    });
  });

  group('full like/unlike toggle cycle', () {
    test('like then unlike returns to original state', () {
      final initial = ['a', 'b'];
      int count = 3;

      // Like
      final afterLike = toggleLikedBy(initial, 'c', false);
      count = toggleLikeCount(count, false);
      expect(count, 4);
      expect(afterLike, contains('c'));

      // Unlike
      final afterUnlike = toggleLikedBy(afterLike, 'c', true);
      count = toggleLikeCount(count, true);
      expect(count, 3);
      expect(afterUnlike, isNot(contains('c')));
    });
  });
}