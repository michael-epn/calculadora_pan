class AppConfig {
  const AppConfig({
    this.cloudinaryCloudName = const String.fromEnvironment(
      'CLOUDINARY_CLOUD_NAME',
    ),
    this.cloudinaryUploadPreset = const String.fromEnvironment(
      'CLOUDINARY_UPLOAD_PRESET',
    ),
    this.googleWebClientId = const String.fromEnvironment(
      'GOOGLE_WEB_CLIENT_ID',
    ),
  });

  final String cloudinaryCloudName;
  final String cloudinaryUploadPreset;
  final String googleWebClientId;

  bool get cloudinaryConfigured =>
      cloudinaryCloudName.isNotEmpty && cloudinaryUploadPreset.isNotEmpty;
}

const appConfig = AppConfig();
