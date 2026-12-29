import 'dart:io';

import 'package:dinflow_app/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('versão exibida é a mesma do pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: ${AppConfig.appVersion}+'));
  });
}
