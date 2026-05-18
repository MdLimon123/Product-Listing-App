enum Environment { dev, staging, prod }

class EnvironmentConfig {
  static Environment _current = Environment.dev;

  static Environment get current => _current;

  static void init(Environment env) => _current = env;

  static String get baseUrl {
    return 'https://fakestoreapi.com';
  }

  static bool get isDev => _current == Environment.dev;
  static bool get isStaging => _current == Environment.staging;
  static bool get isProd => _current == Environment.prod;
}
