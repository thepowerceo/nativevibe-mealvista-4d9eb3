/// Configuration for NativeVibe Cloud services.
class NVConfig {
  /// The base URL for NativeVibe Edge Functions.
  static const String baseUrl = 'https://rtbewbpgvjftqgikanjq.supabase.co/functions/v1';

  /// The NativeVibe project ID, injected at build time.
  ///
  /// This value is typically set via `--dart-define=NV_PROJECT_ID=your_project_id`
  /// during the build process.
  static const String projectId = String.fromEnvironment('NV_PROJECT_ID');
}