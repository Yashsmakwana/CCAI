import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static Future<void> init() async {
    // ponytail: Load .env file or fallback silently in tests
    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      // Ignored for tests or if .env is missing
    }
  }
}
