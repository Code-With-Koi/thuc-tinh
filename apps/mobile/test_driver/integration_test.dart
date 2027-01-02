import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() async {
  await integrationDriver(
    responseDataCallback: (data) async {
      if (data == null) return;

      final outputPath = Platform.environment['QA_FRAME_TIMING_OUTPUT'];
      if (outputPath == null || outputPath.isEmpty) {
        throw StateError('Set QA_FRAME_TIMING_OUTPUT to save frame metrics.');
      }

      await File(outputPath)
          .writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    },
  );
}
