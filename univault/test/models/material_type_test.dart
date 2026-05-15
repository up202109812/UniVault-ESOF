import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/material_type.dart';

// MaterialType enum stability

void main() {
  group('MaterialType enum', () {
    test('has exactly 3 values', () {
      expect(MaterialType.values.length, 3);
    });

    test('displayName returns correct labels', () {
      expect(MaterialType.pdf.displayName, 'PDF');
      expect(MaterialType.docx.displayName, 'DOCX');
      expect(MaterialType.slides.displayName, 'Slides');
    });

    test('index ordering is stable (pdf=0, docx=1, slides=2)', () {
      // Stability matters because we persist the index to Firestore
      expect(MaterialType.pdf.index, 0);
      expect(MaterialType.docx.index, 1);
      expect(MaterialType.slides.index, 2);
    });

    test('values[index] round-trip works for all types', () {
      for (final type in MaterialType.values) {
        expect(MaterialType.values[type.index], type);
      }
    });
  });
}