import 'package:flutter_test/flutter_test.dart';
import 'package:oraimo_flutter_app/services/api_service.dart';

void main() {
  group('admin login fallback', () {
    test('accepts built-in admin credentials', () {
      expect(ApiService.isAdminLogin('+212600000000', 'admin123'), isTrue);
    });

    test('rejects non-admin credentials', () {
      expect(ApiService.isAdminLogin('+212600000000', 'wrongpass'), isFalse);
    });
  });
}
