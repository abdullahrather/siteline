/// Where the Siteline server is. Set it at build time:
/// `flutter run --dart-define=SITELINE_API=http://192.168.1.20:8100`.
const apiBaseUrl = String.fromEnvironment('SITELINE_API', defaultValue: 'http://localhost:8100');
