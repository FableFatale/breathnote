const String kAppVersionName = String.fromEnvironment(
  'APP_VERSION_NAME',
  defaultValue: '1.9.1',
);

const int kAppBuildNumber = int.fromEnvironment(
  'APP_BUILD_NUMBER',
  defaultValue: 24,
);

String get kAppDisplayVersion => 'v$kAppVersionName ($kAppBuildNumber)';
