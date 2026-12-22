class AppRoutes {
  // Auth
  static const String login = '/login';
  static const String signup = '/signup';

  // Core
  static const String home = '/';
  static const String onboarding = '/onboarding';
  static const String onboardingLegal = '/onboarding/legal';
  static const String onboardingSteps = '/onboarding/steps';
  static const String onboardingIntro = '/onboarding/intro';
  static const String onboardingLoading = '/onboarding/loading';

  // Profile & Support
  static const String profile = '/profile';
  static const String help = '/profile/help';
  static const String feedback = '/support/feedback';
  static const String legal = '/legal';

  // Content
  static const String drafts = '/drafts';
  static const String draftFolder = '/drafts/folder';
  static const String draftArchive = '/drafts/archive';
  static String folderFor(String key) =>
      Uri(path: draftFolder, queryParameters: {'folder': key}).toString();
  static String applicationFor(String id) =>
      Uri(path: draftFolder, queryParameters: {'application': id}).toString();
  static const String transactionHistory = '/transactions';

  // CV Creation Flow
  static const String createJobInput = '/create/job-input';
  static const String createUserData = '/create/user-data';
  static const String createStyleSelection = '/create/style-selection';
  static const String createTemplatePreview = '/create/template-preview';

  // Cover Letter Flow
  static const String coverLetterSetup = '/cover-letter/setup';
  static const String coverLetterEditor = '/cover-letter/editor';
  static const String coverLetterPreview = '/cover-letter/preview';

  // System
  static const String notifications = '/notifications';
  static const String error = '/error';
}
