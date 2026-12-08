import 'package:test/test.dart';
import 'package:dispatch/domain/models/event/event.dart';

void main() {
  group('Constructors and factories', () {
    group('Constructors', () {});

    group('Factories', () {
      group('EventID.fromString()', () {
        test('Valid id', () {
          final eventID = EventID.fromString('S2612081234');
          expect(eventID.date, DateTime(2026, 12, 8));
          expect(eventID.id, 1234);
        });
      });
    });
  });
}
