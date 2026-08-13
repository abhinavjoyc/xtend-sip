import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('package layout matches BUILD.md section 1', () {
    expect(File('pubspec.yaml').existsSync(), isTrue,
        reason: 'expected a pubspec.yaml at the package root');

    const subsystems = ['sip', 'sdp', 'rtp', 'rtcp', 'codec', 'transport'];
    for (final subsystem in subsystems) {
      expect(Directory('lib/$subsystem').existsSync(), isTrue,
          reason: 'expected lib/$subsystem/ per BUILD.md section 1');
    }
  });
}
