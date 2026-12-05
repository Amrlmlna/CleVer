// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String months(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String weeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get add => 'add';

  @override
  String get added => 'added';

  @override
  String get and => ' and ';

  @override
  String get applyingDesign => 'balancing margins & spacing';

  @override
  String get back => 'back';

  @override
  String get bold => 'bold';

  @override
  String get camera => 'camera';

  @override
  String get cancel => 'cancel';

  @override
  String get checkingSystem => 'checking system...';

  @override
  String get clearLocalData => 'clear local data as well (full reset)';

  @override
  String get close => 'close';

  @override
  String get complete => 'complete';

  @override
  String get continueChooseTemplate => 'continue: choose template';

  @override
  String get continueToReview => 'continue: review data';

  @override
  String get creatingPages => 'aligning page layout';

  @override
  String get download => 'download';

  @override
  String get downloadPDF => 'download pdf';

  @override
  String get downloadPDFDescription =>
      'this pdf is stored in the cloud. would you like to download it now?';

  @override
  String get downloadComplete => 'download complete';

  @override
  String downloadFailed(String error) {
    return 'download failed: $error';
  }

  @override
  String get untitled => 'untitled';

  @override
  String get openPDF => 'open pdf';

  @override
  String get delete => 'delete';

  @override
  String get exitWithoutSaving => 'Discard';

  @override
  String get failed => 'failed';

  @override
  String get gender => 'gender';

  @override
  String get viewAll => 'view all';

  @override
  String get finalizingPdf => 'rendering crisp PDF';

  @override
  String get gallery => 'gallery';

  @override
  String get generatingPdfBadge => 'generating pdf';

  @override
  String get goHome => 'go home';

  @override
  String get improving => 'improving...';

  @override
  String get keepLocalData => 'keep my local data (master profile)';

  @override
  String get loadingPreview => 'preparing CV previews';

  @override
  String get next => 'next';

  @override
  String get or => 'or';

  @override
  String get other => 'other';

  @override
  String get pdfFile => 'pdf file';

  @override
  String get polishing => 'polishing...';

  @override
  String get preparingGallery => 'matching ATS styles';

  @override
  String get present => 'present';

  @override
  String get previewCV => 'preview cv';

  @override
  String get processingData => 'structuring CV hierarchy';

  @override
  String get rephrasing => 'rephrasing...';

  @override
  String get requiredField => 'required';

  @override
  String get requiredFieldFriendly => 'this is required!';

  @override
  String get offlineTitle => 'you\'re offline';

  @override
  String get offlineMessage =>
      'check your internet connection — clever will pick up right where you left off.';

  @override
  String get errorGeneric => 'something went wrong';

  @override
  String get errorRetryHint => 'check your connection, then try again.';

  @override
  String get retry => 'retry';

  @override
  String get save => 'save';

  @override
  String get selectDate => 'select date';

  @override
  String get skipIntro => 'skip';

  @override
  String get startNow => 'start now';

  @override
  String get stayHere => 'Cancel';

  @override
  String get syncAnywhere => 'access from any device, auto-sync';

  @override
  String get syncData => 'sync data';

  @override
  String get typeHere => 'type here...';

  @override
  String get unknownError => 'unknown error';

  @override
  String get unknownErrorDesc =>
      'something went wrong, but we aren\'t sure what.';

  @override
  String get update => 'update';

  @override
  String get untilNow => 'until now';

  @override
  String get uploadInstruction => 'tap to upload your professional photo';

  @override
  String get uploadingPhoto => 'uploading photo...';

  @override
  String get validatingLink => 'validating link...';

  @override
  String get writeSomething => 'please write something';

  @override
  String get year => 'year';

  @override
  String get uploadPhoto => 'upload photo';

  @override
  String get cleverYes => 'yes';

  @override
  String get cleverNo => 'no';

  @override
  String get total => 'total';

  @override
  String get searchResult => 'search results';

  @override
  String get alreadyHaveAccount => 'already have an account?';

  @override
  String get authWallBuyCredits => 'sign in to get pass';

  @override
  String get authWallBuyCreditsDesc =>
      'an account is required to activate a job hunter pass';

  @override
  String get authWallCreateCV => 'sign in to create your cv';

  @override
  String get authWallCreateCVDesc =>
      'an account is required to create and save your cv';

  @override
  String get authWallSelectTemplate => 'sign in to select a template';

  @override
  String get authWallSelectTemplateDesc =>
      'an account is required to choose a template';

  @override
  String get cantOpenEmail => 'could not open email app.';

  @override
  String get checkSpamFolder =>
      'can\'t find it? please check your spam or junk folder.';

  @override
  String get continueWithGoogle => 'continue with google';

  @override
  String get createAccount => 'create account';

  @override
  String get dontHaveAccount => 'don\'t have an account?';

  @override
  String get email => 'email';

  @override
  String get emailNotVerifiedYet =>
      'email not verified yet. please check your inbox.';

  @override
  String get emailVerifiedSuccess => 'email verified successfully!';

  @override
  String get forgotPassword => 'forgot password';

  @override
  String get forgotPasswordResetMessage =>
      'enter your email address and we\'ll send you a link to reset your password.';

  @override
  String get iHaveVerified => 'i have verified';

  @override
  String get logIn => 'log in';

  @override
  String get login => 'login';

  @override
  String get loginToSave => 'login to access all features';

  @override
  String get password => 'password';

  @override
  String get passwordMinLength => 'password must be at least 6 characters';

  @override
  String get pleaseEnterEmail => 'please enter your email';

  @override
  String get resendEmail => 'resend verification email';

  @override
  String get sendResetLink => 'send reset link';

  @override
  String get signUp => 'sign up';

  @override
  String get unlockFeatures => 'activate job hunter pass';

  @override
  String get userNotLoggedIn => 'user not logged in';

  @override
  String get verificationEmailSent => 'verification email sent!';

  @override
  String verificationSentTo(String email) {
    return 'a verification link has been sent to $email. please check your inbox and spam folder.';
  }

  @override
  String get verifyYourEmail => 'verify your email';

  @override
  String get cleverGetStartedTitle => 'Nice to meet you!';

  @override
  String get cleverGetStartedSubtitle1 =>
      'feel more confident with tailored cvs.';

  @override
  String get cleverGetStartedSubtitle2 => 'without the manual editing anymore.';

  @override
  String get cleverSignInGreeting => 'welcome back!';

  @override
  String get cleverGoogleSignUp => 'Sign up with Google';

  @override
  String get cleverGoogleSignIn => 'Sign in with Google';

  @override
  String get cleverEmailInvalid => 'enter a valid email';

  @override
  String get cleverConsentLine => 'I have read the Privacy Policy & Terms';

  @override
  String get addCertification => 'add certification';

  @override
  String get addEducation => 'add education';

  @override
  String get addExperience => 'add experience';

  @override
  String get addSubject => 'add subject';

  @override
  String get addSkill => 'add skill';

  @override
  String get birthDate => 'birth date';

  @override
  String get certificationName => 'certification name';

  @override
  String get certificationTitle => 'certifications & licenses';

  @override
  String get certifications => 'certifications';

  @override
  String get certificationsLicenses => 'certifications & licenses';

  @override
  String get company => 'company';

  @override
  String get companyHint => 'company name (optional)';

  @override
  String get contactHint => 'so we can get back to you...';

  @override
  String get contactOptional => 'email / whatsapp (optional)';

  @override
  String get degree => 'degree / major';

  @override
  String get descriptionHint =>
      'explain your main responsibilities and achievements...';

  @override
  String get education => 'education';

  @override
  String get educationHistory => 'education history';

  @override
  String get educationTitle => 'education history';

  @override
  String get endDate => 'end date';

  @override
  String get experience => 'experience';

  @override
  String get experienceTitle => 'work experience';

  @override
  String get fullName => 'full name';

  @override
  String get header => 'header';

  @override
  String get issuer => 'issuer';

  @override
  String get jobTitle => 'job title';

  @override
  String get locationHint => 'ex: jakarta -> dki jakarta, south jakarta';

  @override
  String get noCertifications => 'no certifications yet.';

  @override
  String get noEducation => 'no education history yet.';

  @override
  String get noExperience => 'no work experience yet.';

  @override
  String get noSkills => 'no skills yet.';

  @override
  String get personalInfo => 'contact information';

  @override
  String get phoneNumber => 'phone number';

  @override
  String get positionHint => 'position (ex: ui designer)';

  @override
  String get professionalSummary => 'professional summary';

  @override
  String get scanKHSTitle => 'Scan Study Result Card (KHS)';

  @override
  String get scanKHSMessage => 'Select a source to extract GPA and subjects';

  @override
  String get academicSubjects => 'academic subjects';

  @override
  String get subjectName => 'subject name';

  @override
  String get gradeOptional => 'grade (optional)';

  @override
  String get whatDidYouLearn => 'what did you learn? (optional)';

  @override
  String get gpaLabel => 'GPA / IPK';

  @override
  String get educationDescriptionLabel => 'description / honors';

  @override
  String get educationDescriptionHint =>
      'e.g. Summa Cum Laude, Major in Computer Science';

  @override
  String get schoolHint => 'ex: university of indonesia';

  @override
  String get schoolLabel => 'school / university';

  @override
  String get schoolName => 'school name';

  @override
  String get shortDescription => 'short description';

  @override
  String get skills => 'skills';

  @override
  String get skillsSubtitle =>
      'list all your skills. ai will highlight the ones that best match the position you are aiming for.';

  @override
  String get skillsTitle => 'what are your skills?';

  @override
  String get startDate => 'start date';

  @override
  String get summaryEmpty => 'summary cannot be empty';

  @override
  String get summaryHint => 'write a brief professional summary...';

  @override
  String get targetPosition => 'target position';

  @override
  String get whatJobApply => 'what job are you applying for?';

  @override
  String get workExperience => 'work experience';

  @override
  String get cleverWelcomePersonaTitle => 'which team are you on?';

  @override
  String get cleverPersonaStudent => 'student';

  @override
  String get cleverPersonaJobSeeker => 'active job seeker';

  @override
  String get cleverPersonaCareerSwitcher => 'switching careers';

  @override
  String get cleverWelcomeBudgetTitle =>
      'how much have you spent on a single CV service?';

  @override
  String get cleverWelcomeSingleCvTitle =>
      'do you use just 1 CV for every application?';

  @override
  String get cleverWelcomeAppsTitle =>
      'how many jobs do you apply to in a day?';

  @override
  String get cleverWelcomeReasonTitle =>
      'what makes you put off making tailored CVs?';

  @override
  String get cleverReasonCompanyResearch => 'company research';

  @override
  String get cleverReasonRepromptAi => 're-prompting chatGPT';

  @override
  String get cleverReasonManualTemplate => 'editing templates manually';

  @override
  String get cleverReasonRepeatedForms => 'filling in the same forms again';

  @override
  String get cleverWelcomeThanksTitle => 'thank you for trusting us.';

  @override
  String get cleverWelcomePrivacyNote =>
      'your privacy and personal security are our top priority.';

  @override
  String get cleverReadMore => 'read more';

  @override
  String get legalReadFull => 'Read the full document';

  @override
  String get legalSwitchToTerms => 'Read the Terms & Conditions';

  @override
  String get legalSwitchToPrivacy => 'Read the Privacy Policy';

  @override
  String get legalSectionWord => 'Section';

  @override
  String get cleverWelcomeSocialProofTitle =>
      'applying to 100 openings becomes effective with tailored CVs!';

  @override
  String get cleverIntroTagline => 'Your experience, always within reach.';

  @override
  String get cleverIntroSupport =>
      'build a professional track record you can use every time an opportunity comes.';

  @override
  String get cleverIntroCta => 'start now';

  @override
  String get cleverPanelHeaderTitle => 'header';

  @override
  String get cleverPanelHeaderSubtitle =>
      'this information appears in your CV header as contact details.';

  @override
  String get cleverPhoneField => 'phone number';

  @override
  String get cleverTooltipBirthDate =>
      'some job offers list age requirements — the AI tailoring uses this to match you.';

  @override
  String get cleverTooltipGender =>
      'some job offers target a specific gender — the AI tailoring uses this to match you.';

  @override
  String cleverYearsOld(Object age) {
    return '$age y.o.';
  }

  @override
  String get cleverGenderMale => 'male';

  @override
  String get cleverGenderFemale => 'female';

  @override
  String get cleverGenderNone => 'rather not say';

  @override
  String get cleverConfirmTitle => 'save your changes?';

  @override
  String get cleverConfirmMessage =>
      'you have unsaved progress on your profile.';

  @override
  String get cleverConfirmSave => 'save draft';

  @override
  String get cleverConfirmDiscard => 'discard';

  @override
  String get cleverMethodTitle => 'choose your method';

  @override
  String get cleverMethodSubtitle =>
      'pick whatever is most comfortable for filling in your career bank.';

  @override
  String get cleverMethodScan => 'scan';

  @override
  String get cleverMethodScanDesc =>
      'import your professional history from an old cv draft.';

  @override
  String get cleverMethodCerita => 'story';

  @override
  String get cleverMethodCeritaDesc =>
      'no cv yet? just tell us your whole professional history';

  @override
  String get cleverScanSheetSubtitle =>
      'your professional history gets extracted automatically by AI.';

  @override
  String get cleverUploadPhoto => 'upload photo';

  @override
  String get cleverUploadPhotoHint =>
      'use the camera or pick from your gallery.';

  @override
  String get cleverUploadFile => 'upload file';

  @override
  String get cleverUploadFileHint => 'pick a document from this device.';

  @override
  String get cleverExperienceSubtitle => 'add every work experience you have.';

  @override
  String get cleverListLabel => 'list';

  @override
  String get cleverEmptyTitle => 'nothing here yet';

  @override
  String get cleverEmptyExperiencePrompt =>
      'start adding your work experience!';

  @override
  String get cleverSkip => 'skip';

  @override
  String get cleverDeleteExperienceTitle => 'delete this experience?';

  @override
  String get cleverConfirmDelete => 'delete';

  @override
  String get cleverToggleType => 'type';

  @override
  String get cleverToggleDictate => 'dictate';

  @override
  String get cleverEducationSubtitle =>
      'add every education you have completed.';

  @override
  String get cleverEmptyEducationPrompt => 'start adding your education!';

  @override
  String get cleverDeleteEducationTitle => 'delete this education?';

  @override
  String get cleverCertificationSubtitle =>
      'add every certification and license you hold.';

  @override
  String get cleverEmptyCertificationPrompt =>
      'start adding your certifications!';

  @override
  String get cleverDeleteCertificationTitle => 'delete this certification?';

  @override
  String get cleverEmptySkillsPrompt => 'start adding your skills!';

  @override
  String get cleverCompleteTitle => 'all set!';

  @override
  String get cleverCompleteSubtitle =>
      'your profile is complete.\nnow all that\'s left is making your first CV.';

  @override
  String get cleverCompleteSummary => 'profile summary';

  @override
  String cleverCompleteProgress(int completed) {
    return '$completed of 5';
  }

  @override
  String cleverCompleteCount(int count) {
    return '$count entries';
  }

  @override
  String get cleverCompleteRowHeader => 'header — name, contact, birth date';

  @override
  String get cleverCompleteFootnote =>
      'you can edit everything anytime in your profile.';

  @override
  String get cleverImportingTitle => 'importing';

  @override
  String get cvDataExists => 'cv data already exists in your profile.';

  @override
  String get cvImportedSuccess =>
      'cv imported successfully! let\'s complete your profile.';

  @override
  String get importCV => 'import cv';

  @override
  String get importCVMessage => 'choose how to import your cv:';

  @override
  String get importCVTitle => 'import cv';

  @override
  String get importFailedMessage => 'failed to import cv. please try again!';

  @override
  String get importFromCV => 'import from cv';

  @override
  String importSuccessMessage(
    Object eduCount,
    Object expCount,
    Object skillsCount,
  ) {
    return 'cv imported successfully!\nadded: $expCount experience, $eduCount education, $skillsCount skills';
  }

  @override
  String get importSuccessTitle => 'import successful!';

  @override
  String get importSuccessSubtitle => 'here\'s what we found in your cv:';

  @override
  String get importSuccessPersonalInfo => 'personal info detected';

  @override
  String importSuccessExperience(int count) {
    return '$count experience(s)';
  }

  @override
  String importSuccessEducation(int count) {
    return '$count education(s)';
  }

  @override
  String importSuccessSkills(int count) {
    return '$count skill(s)';
  }

  @override
  String importSuccessCertifications(int count) {
    return '$count certification(s)';
  }

  @override
  String get importSuccessContinue => 'continue';

  @override
  String get importSuccessNoNewData =>
      'all data already exists in your profile.';

  @override
  String get jobExtractionFailed => 'failed to extract job posting';

  @override
  String get jobExtractionSuccess => 'job posting extracted successfully!';

  @override
  String get noTextFound => 'no text found in image';

  @override
  String get noTextFoundInCV => 'no text found in cv';

  @override
  String get ocrReadingDocument => 'scanning job posting';

  @override
  String get ocrExtractingText => 'extracting vacancy text';

  @override
  String get ocrReadingVacancy => 'identifying role details';

  @override
  String get ocrOrganizingData => 'auto-filling your form';

  @override
  String get scanJobPosting => 'scan job posting';

  @override
  String get searchJob => 'search for jobs...';

  @override
  String get cv => 'cv';

  @override
  String get aiAnalysisTitle => 'ai analysis';

  @override
  String get aiTailoringOptions => 'ai tailoring options';

  @override
  String get aiTailoringOptionsDesc => 'tune how the ai tailors your cv.';

  @override
  String get aiHelpCreateCV =>
      'ai will help create a cv perfectly tailored for this goal.';

  @override
  String get aiTailoringReadingRequirements => 'studying job requirements';

  @override
  String get aiTailoringResearchingCompany => 'researching the company';

  @override
  String get aiTailoringStudyingJobdesk => 'mapping role responsibilities';

  @override
  String get aiTailoringCheckingCareerBank => 'scanning career bank';

  @override
  String get aiTailoringPickingRelevantHistory => 'picking relevant experience';

  @override
  String get aiTailoringRewritingDescriptions => 'rewriting impact bullets';

  @override
  String aiAnalysisScoreSentence(int met, int total) {
    return 'matches $met of $total requirements';
  }

  @override
  String get cvDataLabel => 'cv data';

  @override
  String get reviewRowsHint =>
      'tap a section above to view & adjust its details';

  @override
  String reviewForJob(String jobTitle, String company) {
    return 'for the $jobTitle role at $company';
  }

  @override
  String reviewForJobTitleOnly(String jobTitle) {
    return 'for the $jobTitle role';
  }

  @override
  String usedCount(int count) {
    return '$count used';
  }

  @override
  String fromBankCount(int count) {
    return '$count from career bank';
  }

  @override
  String get sectionRowEmpty => 'nothing here yet';

  @override
  String get summaryRowEmpty => 'no summary yet';

  @override
  String get analysisSheetLoadingTitle => 'analyzing your fit';

  @override
  String get analysisSheetLoadingSubtitle =>
      'matching your experience, education, and skills against this job\'s requirements';

  @override
  String get analysisSheetLoadingHint =>
      'usually just a few seconds. you can continue to the review without waiting.';

  @override
  String get analysisSkip => 'skip analysis';

  @override
  String get analysisAcknowledge => 'got it';

  @override
  String get analysisCheckYoe => 'experience';

  @override
  String get analysisCheckSkills => 'skills';

  @override
  String get analysisCheckLocation => 'location';

  @override
  String get analysisCheckRelevance => 'relevance';

  @override
  String get analysisCheckLevel => 'level';

  @override
  String get sectionSheetHintList =>
      'tap to view & edit · hold to remove from the list';

  @override
  String get contactSheetBankNote =>
      'changes here are saved straight to your career bank.';

  @override
  String get tambahTitle => 'add';

  @override
  String get tambahFromBank => 'from career bank';

  @override
  String get tambahFromBankSubtitle =>
      'pick from data already in your career bank';

  @override
  String get tambahCreateNew => 'create new';

  @override
  String get tambahCreateNewSubtitle =>
      'fill in manually, starting from scratch';

  @override
  String get pickerSubtitle => 'choose what to use in this cv';

  @override
  String pickerOpenerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unused entries · tap to pick',
      one: '1 unused entry · tap to pick',
    );
    return '$_temp0';
  }

  @override
  String get pickerAllUsed =>
      'everything in your career bank is already used in this cv.';

  @override
  String get pickerEmptyBank => 'your career bank has nothing here yet.';

  @override
  String get removeFromCvTitle => 'remove from this cv\'s list?';

  @override
  String get removeFromCvAction => 'remove';

  @override
  String get maxSkills => 'max skills';

  @override
  String get honestAiFeedback => 'honest ai feedback';

  @override
  String get honestAiFeedbackDesc => 'get strict & critical advice';

  @override
  String get conciseFormat => 'concise format';

  @override
  String get conciseFormatDesc => 'focus on brevity & impact';

  @override
  String get cvOutputLanguage => 'cv output language';

  @override
  String get cvOutputLanguageDesc =>
      'ai will write your cv content in this language';

  @override
  String get cvOutputLanguageAuto => 'auto';

  @override
  String get atsStandard => 'ats standard';

  @override
  String get autoFillFromMaster => 'data auto-filled from your master profile';

  @override
  String get createCV => 'create cv';

  @override
  String get creativeDesign => 'creative design';

  @override
  String get cvGeneratedSuccess => 'cv generated successfully';

  @override
  String cvReadyMessage(Object jobTitle) {
    return 'your cv for $jobTitle is ready!';
  }

  @override
  String get generateCVFirst => 'generate your first cv to see it here';

  @override
  String get draftsEmptySubtitle =>
      'start creating a cv — your drafts will show up here.';

  @override
  String get drafts => 'drafts';

  @override
  String get exportPdf => 'export pdf';

  @override
  String get fetchingTemplates => 'curating best templates';

  @override
  String get folderEmpty => 'folder is empty';

  @override
  String get includeProfilePhoto => 'include profile photo';

  @override
  String get jobListScannerHint =>
      'found a job here? take a screenshot and use our smart scanner to instantly auto-fill your cv!';

  @override
  String get locked => 'locked';

  @override
  String get loadingTemplatesBadge => 'loading templates';

  @override
  String get myCVs => 'my cvs';

  @override
  String get myDrafts => 'my drafts';

  @override
  String get navCareerBank => 'career bank';

  @override
  String get noDrafts => 'no drafts yet.';

  @override
  String get noMatchingPdfs => 'no pdfs match your search.';

  @override
  String get searchGeneratedCvs => 'search generated cvs...';

  @override
  String get premium => 'premium';

  @override
  String get previewTemplate => 'preview template';

  @override
  String get reviewData => 'review data';

  @override
  String get reviewedByAI => 'data & summary tailored by ai';

  @override
  String get selectTemplate => 'select template';

  @override
  String templateLoadError(Object error) {
    return 'error loading templates: $error';
  }

  @override
  String get usingMasterPhoto => 'using master profile photo';

  @override
  String get viewDrafts => 'view drafts';

  @override
  String get generateCvFree => 'generate';

  @override
  String get cvExport => 'cv export';

  @override
  String freeExportsLeft(Object count) {
    return '$count free exports left';
  }

  @override
  String get templateRequiresPhoto => 'this template needs a photo';

  @override
  String get templateRequiresPhotoDesc =>
      'you selected a style with a profile photo, but no photo has been uploaded yet.';

  @override
  String get useStyleWithoutPhoto => 'use style without photo';

  @override
  String accountDeleteError(Object error) {
    return 'failed to delete account: $error';
  }

  @override
  String get accountDeletedGoodbye => 'account successfully deleted. goodbye!';

  @override
  String get cleverUser => 'clever user';

  @override
  String get bugReport => 'bug report';

  @override
  String get completeProfileFirst => 'complete profile first for best results';

  @override
  String get confirmDelete => 'confirm deletion';

  @override
  String folderDeleteConfirm(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drafts',
      one: '1 draft',
    );
    return 'are you sure you want to delete $_temp0 in \'$title\'?';
  }

  @override
  String get contactSupport => 'contact support';

  @override
  String get noCompletedCVs => 'no generated cvs yet';

  @override
  String get deleteAccount => 'delete account';

  @override
  String get deleteAccountQuestion => 'delete account?';

  @override
  String get deleteAccountWarning =>
      'this action is irreversible. all your data, including generated cvs and active subscriptions, will be permanently deleted.';

  @override
  String get editExperienceTitle => 'edit experience';

  @override
  String get faqDataAnswer =>
      'your data is stored locally (master profile). data sent to ai is processed briefly and not stored.';

  @override
  String get faqDataQuestion => 'is my data safe?';

  @override
  String get faqEditAnswer =>
      'go to the profile menu, edit the section you want, and hit save.';

  @override
  String get faqEditQuestion => 'how to edit profile?';

  @override
  String get faqFreeAnswer =>
      'yes, basic features are free. we might add premium features in the future.';

  @override
  String get faqFreeQuestion => 'is cv master free?';

  @override
  String get faqPdfAnswer =>
      'sure! after creating your cv, you can download/print pdf in the preview.';

  @override
  String get faqPdfQuestion => 'can i export to pdf?';

  @override
  String get featureRequest => 'feature request';

  @override
  String get feedback => 'feedback';

  @override
  String get feedbackSubtitle => 'share your experience or report an issue.';

  @override
  String get message => 'message';

  @override
  String get recentTransactions => 'recent transactions';

  @override
  String get recentPdfsEmptySubtitle => 'your recent cvs will appear here.';

  @override
  String get recentPdfsEmptyTitle => 'no recent cvs yet';

  @override
  String get recentPdfsError => 'couldn\'t load recent cvs.';

  @override
  String get recentPdfsTitle => 'recent pdfs';

  @override
  String relTimeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
    );
    return '$_temp0';
  }

  @override
  String relTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
    );
    return '$_temp0';
  }

  @override
  String get relTimeJustNow => 'just now';

  @override
  String relTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
    );
    return '$_temp0';
  }

  @override
  String relTimeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
    );
    return '$_temp0';
  }

  @override
  String get feedbackThanksMessage =>
      'your feedback is valuable for cv master development.';

  @override
  String get frequentQuestions => 'common questions';

  @override
  String get helpSupport => 'help & support';

  @override
  String get home => 'home';

  @override
  String homeGreeting(String userName) {
    return 'hello, $userName';
  }

  @override
  String get homeGreetingFallback => 'hello';

  @override
  String get howCanWeHelp => 'how can we help you?';

  @override
  String get logOut => 'log out';

  @override
  String get masterProfileUpdated => 'master profile updated successfully';

  @override
  String get noMatchingJobs => 'no matching jobs found.';

  @override
  String get notifChipAll => 'all';

  @override
  String get notifChipUnread => 'unread';

  @override
  String get notifEmptySubtitle =>
      'your latest notifications will appear here.';

  @override
  String get notifEmptyTitle => 'no new notifications';

  @override
  String get notifMarkAllRead => 'mark all read';

  @override
  String get notificationChannelCVDesc =>
      'notifications for cv generation updates';

  @override
  String get notificationChannelCVTitle => 'cv generation';

  @override
  String get notificationChannelGeneralDesc => 'general app notifications';

  @override
  String get notificationChannelGeneralTitle => 'general alerts';

  @override
  String get notificationNew => 'new notification';

  @override
  String get notifications => 'notifications';

  @override
  String get photoSettings => 'photo settings';

  @override
  String photoUpdateError(String error) {
    return 'error uploading photo: $error';
  }

  @override
  String get photoUpdateSuccess => 'profile photo updated successfully!';

  @override
  String get profilePhotoExportTooltip =>
      'this photo will be used for every pdf export that includes a photo.';

  @override
  String get privacyPolicy => 'privacy policy';

  @override
  String get proBadge => 'pro';

  @override
  String get profile => 'profile';

  @override
  String get profileEditNameSaved => 'name updated';

  @override
  String get profileEditNameTitle => 'edit name';

  @override
  String get profileLanguageName => 'english';

  @override
  String get profilePasswordResetSent => 'reset link sent to your email';

  @override
  String get profileRowFeedback => 'feedback';

  @override
  String get profileRowHelpCenter => 'help center';

  @override
  String get profileRowLanguage => 'language';

  @override
  String get profileRowPassword => 'password';

  @override
  String get profileRowSubscription => 'subscription';

  @override
  String get profileRowTermsPrivacy => 'privacy & terms';

  @override
  String get profileSectionHelp => 'help';

  @override
  String get profileSectionOthers => 'others';

  @override
  String get profileSectionPreferences => 'preferences';

  @override
  String get profileSectionSubscriptionAndSecurity => 'subscription & security';

  @override
  String get profileSettingsTitle => 'settings';

  @override
  String get profileSavedSuccess =>
      'profile saved! will be used for your next cv.';

  @override
  String get saveChangesMessage =>
      'You have unsaved changes. Would you like to save them before leaving?';

  @override
  String get saveChangesTitle => 'Unsaved Changes';

  @override
  String get saveProfile => 'save profile';

  @override
  String get sendFeedback => 'send feedback';

  @override
  String get suggestionsBugs => 'suggestions & bugs';

  @override
  String get termsOfService => 'terms of service';

  @override
  String get wallet => 'wallet';

  @override
  String get noTransactionsYet => 'no transactions yet';

  @override
  String get walletEmptySubtitle =>
      'your transactions will show up here once you buy or use credits';

  @override
  String get failedToLoadTransactions => 'failed to load transactions';

  @override
  String get transactionHistory => 'transaction history';

  @override
  String get reviewPromptTitle => 'Loving your new CV?';

  @override
  String get reviewPromptContent =>
      'Your support keeps CleVer running. If you\'re happy, a quick review means the world to us!';

  @override
  String get reviewPromptPositive => 'I love it!';

  @override
  String get reviewPromptNegative => 'Needs improvement';

  @override
  String get tutorialJobOcrTitle => 'Scan Job Postings';

  @override
  String get tutorialJobOcrDesc =>
      'Did you know you can screenshot a job posting? We\'ll extract the details for you instantly!';

  @override
  String get tutorialDraftsTitle => 'Your Drafts';

  @override
  String get tutorialDraftsDesc =>
      'You can edit your drafts here and export them with different designs anytime.';

  @override
  String get tutorialProfileTitle => 'Master Profile';

  @override
  String get tutorialProfileDesc =>
      'Manage your Master Profile here to keep your base CV data up to date.';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialFinish => 'Got it!';

  @override
  String get active => 'active';

  @override
  String get activePass => 'active pass';

  @override
  String get free => 'free';

  @override
  String get membershipStatus => 'membership status';

  @override
  String get subscriptionWarning =>
      'you have an active job hunter pass. deleting your account will terminate your access immediately and cannot be refunded.';

  @override
  String get jobHunterPass => 'job hunter pass';

  @override
  String get getJobHunterPassNow => 'subscribe';

  @override
  String get paywallHeadline => 'Land Your Dream Job';

  @override
  String get bestValue => 'Best Value';

  @override
  String get downsellHeadline => 'Just Need It Today?';

  @override
  String get downsellCta => 'Try It for 24 Hours';

  @override
  String get downsellTrust => 'No auto-renew · One-time pass';

  @override
  String get noThanks => 'No thanks';

  @override
  String get paywallSimpleBenefit =>
      'access all features and templates unlimited. no ads';

  @override
  String get product24hTitle => '24 Hour Pass';

  @override
  String get product24hDesc => 'Full access for 24 hours';

  @override
  String get product3dTitle => '3 Day Pass';

  @override
  String get product3dDesc => 'Full access for 3 days';

  @override
  String get productWeeklyTitle => 'Weekly';

  @override
  String productWeeklyDesc(String price) {
    return '≈ $price/day';
  }

  @override
  String get productMonthlyTitle => 'Monthly';

  @override
  String productMonthlyDesc(String price) {
    return '≈ $price/day';
  }

  @override
  String get productYearlyTitle => 'Yearly';

  @override
  String productYearlyDesc(String price) {
    return '≈ $price/day';
  }

  @override
  String get productLifetimeTitle => 'Lifetime Access';

  @override
  String get productLifetimeDesc => 'One-time payment · Forever';

  @override
  String get passLifetime => 'lifetime';

  @override
  String get activate => 'activate';

  @override
  String subscriptionExpiryCount(String time) {
    return 'expires in $time';
  }

  @override
  String get upgradeNow => 'upgrade now';

  @override
  String get deviceLimitReached =>
      'Device limit reached. Free exports are limited to 2 per device.';

  @override
  String get lifetimeAccessActive => 'You have Lifetime Access!';

  @override
  String get lifetimeAccessActiveDesc =>
      'Enjoy unlimited CV generation and premium templates forever. No further actions needed.';

  @override
  String get upgradeToLifetime => 'Upgrade to Lifetime';

  @override
  String get upgradeToLifetimeDesc =>
      'Get unlimited access forever and stop recurring billing.';

  @override
  String get cancelRecurringWarning =>
      'You currently have an active subscription. Confirm now to instantly upgrade to Lifetime!';

  @override
  String get almostThere => 'almost there...';

  @override
  String analyzeProfileError(Object error) {
    return 'failed to analyze profile: $error';
  }

  @override
  String get category => 'category';

  @override
  String get created => 'created';

  @override
  String get dateLabel => 'date:';

  @override
  String get errorDetailsCopied => 'error details copied to clipboard';

  @override
  String get fillDescriptionFirst =>
      'please fill in the description first to use ai rewrite!';

  @override
  String get fillJobTitle => 'fill job title first!';

  @override
  String get fillNameError => 'please fill in your full name first.';

  @override
  String get generated => 'generated';

  @override
  String get getStarted => 'get started';

  @override
  String get jobDetailHint =>
      'paste job description, requirements, or qualifications here...';

  @override
  String get jobDetailLabel => 'detail / qualification (optional)';

  @override
  String get messageDetail => 'message / detail';

  @override
  String get allFilter => 'all';

  @override
  String get question => 'question';

  @override
  String get rewrite => 'rewrite';

  @override
  String get rewriteAI => 'rewrite ai';

  @override
  String rewriteFailed(String error) {
    return 'rewrite failed: $error';
  }

  @override
  String get sending => 'sending...';

  @override
  String get skillHint => 'ex: flutter, leadership';

  @override
  String get technicalDetails => 'technical details';

  @override
  String get thankYou => 'thank you!';

  @override
  String get voiceListening => 'listening...';

  @override
  String get voiceProcessing => 'processing...';

  @override
  String get voiceParseError =>
      'couldn\'t process your voice input. please try again.';

  @override
  String get voiceUseSuara => 'Use voice';

  @override
  String get voiceAnalyzing => 'analyzing...';

  @override
  String get voiceAlmostDone => 'almost done...';

  @override
  String get voiceSpeechUnavailable => 'Speech recognition unavailable';

  @override
  String get legalVersionLine => 'Version 1.0  ·  Effective November 1, 2026';

  @override
  String get legalPrivacyDocName => 'Privacy Policy';

  @override
  String get legalTermsDocName => 'Terms & Conditions';

  @override
  String get legalPrivacy01Label => 'Summary';

  @override
  String get legalPrivacy01Title => 'The 30-second summary';

  @override
  String get legalPrivacy01SlideTitle => 'The 30-second summary';

  @override
  String get legalPrivacy01Summary =>
      'CleverCV uses your data to build your CV. We don’t sell it and never send your CV to any recruiter.';

  @override
  String get legalPrivacy01Body1 =>
      'CleverCV helps you write and tailor your CV with AI. To do that, we need to know who you are, what your experience is, and what kind of CV you want.';

  @override
  String get legalPrivacy01Body2 =>
      'What we do: use that data to create, store, and export your CV; process payments; keep the service safe; and understand which parts need improvement.';

  @override
  String get legalPrivacy01Body3 =>
      'What we don’t do: we don’t sell your personal data, don’t use your CV content to train public AI models, and don’t send your CV to any company or recruiter. You decide when and where your CV is sent.';

  @override
  String get legalPrivacy01Body4 =>
      'We process data under Law No. 27 of 2022 on Personal Data Protection (“UU PDP”), and we are preparing our practices to align with Government Regulation No. 33 of 2026, effective January 16, 2027.';

  @override
  String get legalPrivacy02Label => 'Data control';

  @override
  String get legalPrivacy02Title => 'Who controls your data';

  @override
  String get legalPrivacy02SlideTitle => 'Who holds your data';

  @override
  String get legalPrivacy02Summary =>
      'Clever Labs is the Personal Data Controller under the PDP Law. All privacy requests go through cvfast-contact@gmail.com.';

  @override
  String get legalPrivacy02Body1 =>
      'CleverCV is operated by Clever Labs (“we”). Under the PDP Law we act as the Personal Data Controller: the party that decides the purposes and means of processing.';

  @override
  String get legalPrivacy02Body2 =>
      'Contact for all privacy matters:\nEmail: cvfast-contact@gmail.com\nSuggested email subject: “CleverCV Privacy — [type of request]”';

  @override
  String get legalPrivacy02Body3 =>
      'Rights requests, questions, and incident reports are handled by our privacy team through that address. We don’t charge for reasonable requests.';

  @override
  String get legalPrivacy02Body4 =>
      'A limit you should know: at the time this document was published, Clever Labs had not yet listed its business address and electronic system operator registration number on this page. We flag it as something to complete before production release rather than inventing it here.';

  @override
  String get legalPrivacy03Label => 'Data we collect';

  @override
  String get legalPrivacy03Title => 'What data we collect';

  @override
  String get legalPrivacy03SlideTitle => 'What data we take';

  @override
  String get legalPrivacy03Summary =>
      'Account identity, CV profile, transcripts, CV content, and device data. We don’t take contacts, SMS, or precise GPS location.';

  @override
  String get legalPrivacy03Head1 => '3.1  Data you give us directly';

  @override
  String get legalPrivacy03List1Item1 => 'Account identity';

  @override
  String get legalPrivacy03List1Item1Detail =>
      'name, email address, phone number (if you fill it in), and profile photo.';

  @override
  String get legalPrivacy03List1Item2 => 'CV profile data';

  @override
  String get legalPrivacy03List1Item2Detail =>
      'date of birth, gender, address/city, self summary, work experience, education, certifications, skills, languages, and achievements.';

  @override
  String get legalPrivacy03List1Item3 => 'Academic data';

  @override
  String get legalPrivacy03List1Item3Detail =>
      'GPA, course grades, and transcripts or Study Result Cards (KHS) you upload.';

  @override
  String get legalPrivacy03List1Item4 => 'CV and job content';

  @override
  String get legalPrivacy03List1Item4Detail =>
      'the CV text you write or import, the job description you paste, and AI-generated results.';

  @override
  String get legalPrivacy03List1Item5 => 'Feedback';

  @override
  String get legalPrivacy03List1Item5Detail =>
      'the type of input, contact address, and message content you send.';

  @override
  String get legalPrivacy03List1Item6 => 'Voice';

  @override
  String get legalPrivacy03List1Item6Detail =>
      'temporary audio while you use the dictate feature. Audio is processed into text and is not stored as a recording.';

  @override
  String get legalPrivacy03Head2 => '3.2  Data created while you use the app';

  @override
  String get legalPrivacy03List2Item1 => 'Device';

  @override
  String get legalPrivacy03List2Item1Detail =>
      'the app-generated device identifier (not IMEI or serial number), device model, OS version, and app version.';

  @override
  String get legalPrivacy03List2Item2 => 'Activity';

  @override
  String get legalPrivacy03List2Item2Detail =>
      'screens opened, onboarding steps viewed, interactions with subscription offers, and CV exports.';

  @override
  String get legalPrivacy03List2Item3 => 'Approximate location';

  @override
  String get legalPrivacy03List2Item3Detail =>
      'city and country estimated from your IP address. We don’t request precise (GPS) location permission.';

  @override
  String get legalPrivacy03List2Item4 => 'Notifications';

  @override
  String get legalPrivacy03List2Item4Detail =>
      'the device token used to deliver notifications.';

  @override
  String get legalPrivacy03List2Item5 => 'Purchases';

  @override
  String get legalPrivacy03List2Item5Detail =>
      'products purchased, subscription status, and transaction history. Card numbers and full payment data never reach us; payments are processed by Google Play or the App Store.';

  @override
  String get legalPrivacy03Head3 => '3.3  Data we receive from others';

  @override
  String get legalPrivacy03List3Item1 => 'Google';

  @override
  String get legalPrivacy03List3Item1Detail =>
      'email address, name, profile photo, and account identifier when you sign in with Google.';

  @override
  String get legalPrivacy03List3Item2 => 'Google Play / App Store';

  @override
  String get legalPrivacy03List3Item2Detail =>
      'purchase confirmations and refund status.';

  @override
  String get legalPrivacy03List3Item3 => 'RevenueCat';

  @override
  String get legalPrivacy03List3Item3Detail =>
      'subscription entitlement status synced from the app store.';

  @override
  String get legalPrivacy03Head4 => '3.4  Data we don’t take';

  @override
  String get legalPrivacy03Body1 =>
      'We don’t access contacts, SMS, calendar, call history, files on your device other than the ones you pick yourself, or precise GPS location. The microphone is only active while you hold the dictate button.';

  @override
  String get legalPrivacy04Label => 'Legal basis';

  @override
  String get legalPrivacy04Title => 'Why we process your data';

  @override
  String get legalPrivacy04SlideTitle => 'Why we process it';

  @override
  String get legalPrivacy04Summary =>
      'Every processing has a legal basis: contract, consent, legal obligation, and legitimate interest. Sensitive data needs your consent.';

  @override
  String get legalPrivacy04Body1 =>
      'Every processing has a legal basis under Article 20 of the PDP Law. In short:';

  @override
  String get legalPrivacy04List1Item1 =>
      'Creating an account and providing the CV service';

  @override
  String get legalPrivacy04List1Item1Detail =>
      'Legal basis: contract performance.';

  @override
  String get legalPrivacy04List1Item2 => 'Storing drafts and CV history';

  @override
  String get legalPrivacy04List1Item2Detail =>
      'Legal basis: contract performance.';

  @override
  String get legalPrivacy04List1Item3 => 'Generating and editing CVs with AI';

  @override
  String get legalPrivacy04List1Item3Detail =>
      'Legal basis: contract performance, and consent for specific personal data.';

  @override
  String get legalPrivacy04List1Item4 =>
      'Processing payments and tax obligations';

  @override
  String get legalPrivacy04List1Item4Detail =>
      'Legal basis: contract performance and legal obligation.';

  @override
  String get legalPrivacy04List1Item5 =>
      'Keeping the service secure, detecting abuse, fixing errors';

  @override
  String get legalPrivacy04List1Item5Detail =>
      'Legal basis: legitimate interest.';

  @override
  String get legalPrivacy04List1Item6 => 'Product analytics to improve the app';

  @override
  String get legalPrivacy04List1Item6Detail =>
      'Legal basis: legitimate interest, with the right to object.';

  @override
  String get legalPrivacy04List1Item7 => 'Reward ads';

  @override
  String get legalPrivacy04List1Item7Detail => 'Legal basis: consent.';

  @override
  String get legalPrivacy04List1Item8 => 'Push notifications';

  @override
  String get legalPrivacy04List1Item8Detail =>
      'Legal basis: consent, can be turned off anytime.';

  @override
  String get legalPrivacy04List1Item9 => 'Responding to lawful requests';

  @override
  String get legalPrivacy04List1Item9Detail => 'Legal basis: legal obligation.';

  @override
  String get legalPrivacy04Body2 =>
      'Specific personal data. Date of birth, gender, photos, academic grades, and career history may qualify as specific personal data under the PDP Law. For such data we rely on the consent you give when filling in forms, and you can withdraw it anytime. Withdrawing consent doesn’t undo processing already carried out, but we will stop processing that data for the purposes you rejected.';

  @override
  String get legalPrivacy04Body3 =>
      'Rejecting or withdrawing consent. If you refuse processing that is required for the service, some features can’t be used — for example we can’t build a CV without your experience data. We’ll explain the consequences when you ask.';

  @override
  String get legalPrivacy05Label => 'AI';

  @override
  String get legalPrivacy05Title => 'AI, and what happens to your writing';

  @override
  String get legalPrivacy05SlideTitle => 'Your writing and AI';

  @override
  String get legalPrivacy05Summary =>
      'Vertex AI writes and edits your CV. Google Cloud doesn’t use your data to train public models, but AI mistakes are still possible.';

  @override
  String get legalPrivacy05Body1 =>
      'We use Vertex AI from Google Cloud (Gemini models) to build CVs, tailor CVs to job openings, and extract information from CVs or KHS.';

  @override
  String get legalPrivacy05List1Item1 => 'What is sent to the model';

  @override
  String get legalPrivacy05List1Item1Detail =>
      'the profile data relevant to the request, including name, email address, phone number, date of birth, gender, profile photo link, education and work history, CV text, and the job description.';

  @override
  String get legalPrivacy05List1Item2 => 'The consequence';

  @override
  String get legalPrivacy05List1Item2Detail =>
      'specific personal data can be included. We don’t yet automatically split out name and contact details before sending a request to the model. We state this openly because you have the right to know, not because we consider it ideal.';

  @override
  String get legalPrivacy05List1Item3 => 'Model training';

  @override
  String get legalPrivacy05List1Item3Detail =>
      'under Google Cloud’s Vertex AI terms, the content we send isn’t used to train public AI models.';

  @override
  String get legalPrivacy05List1Item4 => 'Google Search';

  @override
  String get legalPrivacy05List1Item4Detail =>
      'some requests use Google Search to fetch job context. Queries derived from your request may be sent to Google Search and logged for up to 3 days. We can’t turn this off per request.';

  @override
  String get legalPrivacy05List1Item5 => 'Cache';

  @override
  String get legalPrivacy05List1Item5Detail =>
      'AI results are stored temporarily for at most 24 hours so repeated requests aren’t reprocessed from scratch.';

  @override
  String get legalPrivacy05List1Item6 => 'Automated decisions';

  @override
  String get legalPrivacy05List1Item6Detail =>
      'we don’t use AI results to make automated decisions with legal or significant impact on you, such as rejecting job applications. All AI output is advice you must review.';

  @override
  String get legalPrivacy05List1Item7 => 'AI errors';

  @override
  String get legalPrivacy05List1Item7Detail =>
      'language models can produce incorrect information, including invented experience or numbers. You are responsible for checking your CV before sending it to recruiters.';

  @override
  String get legalPrivacy06Label => 'Third parties';

  @override
  String get legalPrivacy06Title => 'Who else processes your data';

  @override
  String get legalPrivacy06SlideTitle => 'Who else processes it';

  @override
  String get legalPrivacy06Summary =>
      'Firebase, Vertex AI, PostHog, RevenueCat, AdMob, and ipapi.co process data on our instructions, not for their own purposes.';

  @override
  String get legalPrivacy06Body1 =>
      'We use service providers that process data on our behalf (processors). They may only process data per our instructions and may not use it for their own purposes.';

  @override
  String get legalPrivacy06List1Item1 =>
      'Google Firebase (Authentication, Firestore, Cloud Storage, Cloud Messaging)';

  @override
  String get legalPrivacy06List1Item1Detail =>
      'Purpose: accounts, database, CV files, notifications.\nMain data: identity, profile, CV, device token.';

  @override
  String get legalPrivacy06List1Item2 => 'Google Cloud Vertex AI';

  @override
  String get legalPrivacy06List1Item2Detail =>
      'Purpose: CV creation and editing.\nMain data: profile, CV text, job description.';

  @override
  String get legalPrivacy06List1Item3 => 'Google Cloud Storage';

  @override
  String get legalPrivacy06List1Item3Detail =>
      'Purpose: storing profile photos and CV files.\nMain data: photos, PDF files.';

  @override
  String get legalPrivacy06List1Item4 => 'PostHog';

  @override
  String get legalPrivacy06List1Item4Detail =>
      'Purpose: usage analytics.\nMain data: screen events, device, job titles searched.';

  @override
  String get legalPrivacy06List1Item5 => 'RevenueCat';

  @override
  String get legalPrivacy06List1Item5Detail =>
      'Purpose: managing subscription status.\nMain data: user identifier, product, purchase status.';

  @override
  String get legalPrivacy06List1Item6 => 'Google AdMob';

  @override
  String get legalPrivacy06List1Item6Detail =>
      'Purpose: rewarded ads in the free version.\nMain data: advertising ID, ad interactions.';

  @override
  String get legalPrivacy06List1Item7 => 'Google ML Kit';

  @override
  String get legalPrivacy06List1Item7Detail =>
      'Purpose: reading text from CV/KHS images.\nMain data: images processed on-device, not sent to Google.';

  @override
  String get legalPrivacy06List1Item8 => 'ipapi.co (Kloudend, Inc.)';

  @override
  String get legalPrivacy06List1Item8Detail =>
      'Purpose: estimating city/country from IP.\nMain data: IP address.';

  @override
  String get legalPrivacy06List1Item9 => 'Google Sheets';

  @override
  String get legalPrivacy06List1Item9Detail =>
      'Purpose: receiving feedback you send.\nMain data: input type, contact, message content.';

  @override
  String get legalPrivacy06List1Item10 =>
      'System speech recognition (Google/Apple)';

  @override
  String get legalPrivacy06List1Item10Detail =>
      'Purpose: turning speech into text.\nMain data: temporary audio.';

  @override
  String get legalPrivacy06Body2 =>
      'What we don’t do: we don’t sell personal data, don’t share CV content with recruiter networks, and don’t let ad providers read your CV content.';

  @override
  String get legalPrivacy06Body3 =>
      'Third-party links. The app may open links to other sites, such as job boards or app store policies. Those sites have their own privacy policies that we don’t control.';

  @override
  String get legalPrivacy07Label => 'International transfers';

  @override
  String get legalPrivacy07Title => 'Data leaving Indonesia';

  @override
  String get legalPrivacy07SlideTitle => 'Data leaving Indonesia';

  @override
  String get legalPrivacy07Summary =>
      'Data is stored in the United States and other regions. Transfers follow Article 56 of the PDP Law, with standard contractual clauses for the EEA and UK.';

  @override
  String get legalPrivacy07Body1 =>
      'Most data is stored and processed in the United States and other regions where Google Cloud, PostHog, RevenueCat, and AdMob operate.';

  @override
  String get legalPrivacy07Body2 =>
      'The transfer basis follows Article 56 of the PDP Law: we ensure recipients are bound by data processing agreements providing an equivalent level of protection, including EU Standard Contractual Clauses (SCC) for users in the EEA and UK.';

  @override
  String get legalPrivacy07Body3 =>
      'The honest risk: other countries’ laws can demand access to data. We pick providers that reject requests without a lawful basis and publish transparency reports, but we can’t promise such requests will never happen.';

  @override
  String get legalPrivacy07Body4 =>
      'You can ask for more information about transfer safeguards through the privacy contact.';

  @override
  String get legalPrivacy08Label => 'Retention';

  @override
  String get legalPrivacy08Title => 'How long we keep it';

  @override
  String get legalPrivacy08SlideTitle => 'How long we keep it';

  @override
  String get legalPrivacy08Summary =>
      'AI cache at most 24 hours, server logs 30 days, analytics 12 months. After that data is deleted or destroyed.';

  @override
  String get legalPrivacy08List1Item1 => 'Account and profile';

  @override
  String get legalPrivacy08List1Item1Detail =>
      'While the account is active, deleted when the account is deleted.';

  @override
  String get legalPrivacy08List1Item2 => 'Saved CVs and server drafts';

  @override
  String get legalPrivacy08List1Item2Detail =>
      'Until you delete them yourself or the account is deleted.';

  @override
  String get legalPrivacy08List1Item3 =>
      'CV files and photos in object storage';

  @override
  String get legalPrivacy08List1Item3Detail =>
      'Until you delete them yourself or the account is deleted.';

  @override
  String get legalPrivacy08List1Item4 => 'AI result cache';

  @override
  String get legalPrivacy08List1Item4Detail => 'At most 24 hours.';

  @override
  String get legalPrivacy08List1Item5 => 'Processing status notes';

  @override
  String get legalPrivacy08List1Item5Detail => 'At most 30 days.';

  @override
  String get legalPrivacy08List1Item6 => 'Server logs';

  @override
  String get legalPrivacy08List1Item6Detail => 'At most 30 days.';

  @override
  String get legalPrivacy08List1Item7 => 'Analytics data';

  @override
  String get legalPrivacy08List1Item7Detail => 'At most 12 months.';

  @override
  String get legalPrivacy08List1Item8 => 'Feedback you send';

  @override
  String get legalPrivacy08List1Item8Detail => 'At most 24 months.';

  @override
  String get legalPrivacy08List1Item9 => 'Transaction and tax data';

  @override
  String get legalPrivacy08List1Item9Detail =>
      '10 years, per legal obligation.';

  @override
  String get legalPrivacy08List1Item10 =>
      'Ad and subscription data on the provider side';

  @override
  String get legalPrivacy08List1Item10Detail =>
      'Following each provider’s own policy.';

  @override
  String get legalPrivacy08Body1 =>
      'When the retention period ends, we delete or destroy the data and notify you as required by Article 45 of the PDP Law.';

  @override
  String get legalPrivacy08CalloutTitle => 'Still needs fixing';

  @override
  String get legalPrivacy08CalloutBody =>
      'Drafts stored on the server and device usage notes aren’t always deleted when an account is deleted. We list this in our internal compliance matrix as work that must be done before release, and we don’t claim otherwise here.';

  @override
  String get legalPrivacy09Label => 'User rights';

  @override
  String get legalPrivacy09Title => 'Your rights';

  @override
  String get legalPrivacy09SlideTitle => 'Your rights over your data';

  @override
  String get legalPrivacy09Summary =>
      'You can access, correct, delete, withdraw consent, and complain to Komdigi. We respond within 3×24 hours.';

  @override
  String get legalPrivacy09Body1 =>
      'As a Personal Data Subject, you are entitled to:';

  @override
  String get legalPrivacy09List1Item1 =>
      'Information about our identity, processing purposes, and the parties receiving data.';

  @override
  String get legalPrivacy09List1Item2 =>
      'Accessing and getting a copy of your personal data.';

  @override
  String get legalPrivacy09List1Item3 =>
      'Correcting inaccurate data — we follow up within 3 × 24 hours of receiving the request.';

  @override
  String get legalPrivacy09List1Item4 =>
      'Deleting data and stopping processing.';

  @override
  String get legalPrivacy09List1Item5 => 'Withdrawing consent anytime.';

  @override
  String get legalPrivacy09List1Item6 =>
      'Restricting or objecting to certain processing.';

  @override
  String get legalPrivacy09List1Item7 =>
      'Porting data you provided in a machine-readable format.';

  @override
  String get legalPrivacy09List1Item8 =>
      'Objecting to processing based on legitimate interest.';

  @override
  String get legalPrivacy09List1Item9 =>
      'Complaining to Indonesia’s personal data protection authority, currently the Ministry of Communication and Digital Affairs (Komdigi).';

  @override
  String get legalPrivacy09Body2 =>
      'How to request: email cvfast-contact@gmail.com with the subject “CleverCV Privacy — [type of request]”. We’ll ask for enough identity proof to make sure data isn’t given to the wrong person.';

  @override
  String get legalPrivacy09Body3 =>
      'Response time: 3 × 24 hours for data correction, and at most 14 working days for other requests. If we need more time, we’ll tell you why.';

  @override
  String get legalPrivacy09Body4 =>
      'Users in the EEA and UK. You also have rights under the GDPR and UK GDPR to access, correct, delete, restrict, port data, object to processing, and complain to the data protection authority where you live. We respond to GDPR requests within 1 month. We don’t make automated decisions with significant impact on you.';

  @override
  String get legalPrivacy10Label => 'Security';

  @override
  String get legalPrivacy10Title => 'How we keep it secure';

  @override
  String get legalPrivacy10SlideTitle => 'How we protect it';

  @override
  String get legalPrivacy10Summary =>
      'Encryption in transit, restricted access, and logs. If a breach happens, we tell you within 3×24 hours.';

  @override
  String get legalPrivacy10List1Item1 =>
      'Data moves over encrypted connections (TLS).';

  @override
  String get legalPrivacy10List1Item2 =>
      'Data is stored on services that encrypt storage at rest.';

  @override
  String get legalPrivacy10List1Item3 =>
      'Database access is restricted through Firebase security rules and server authentication.';

  @override
  String get legalPrivacy10List1Item4 =>
      'Only personnel who need access can open production data.';

  @override
  String get legalPrivacy10List1Item5 =>
      'We log system activity to detect abuse.';

  @override
  String get legalPrivacy10Body1 =>
      'If a data protection failure happens, we notify you and the supervisory authority in writing within 3 × 24 hours of becoming aware, per Article 46 of the PDP Law, explaining what data was affected and what steps you can take.';

  @override
  String get legalPrivacy10Body2 =>
      'Your role: keep your password secret, enable your device’s screen lock, and don’t share private CV links. If you suspect your account was taken over, contact us immediately.';

  @override
  String get legalPrivacy11Label => 'Minimum age';

  @override
  String get legalPrivacy11Title => 'Users under 18';

  @override
  String get legalPrivacy11SlideTitle => 'If you’re under 18';

  @override
  String get legalPrivacy11Summary =>
      'Minimum age 13. Under 18 requires parental or guardian consent, and parents share responsibility.';

  @override
  String get legalPrivacy11List1Item1 =>
      'CleverCV is intended for users aged 13 and up.';

  @override
  String get legalPrivacy11List1Item2 =>
      'If you are under 18, you may only use CleverCV with parental or guardian consent, per Article 25 of the PDP Law. That consent covers processing of specific personal data such as date of birth, photos, and academic grades.';

  @override
  String get legalPrivacy11List1Item3 =>
      'Children under 13 may not use this service.';

  @override
  String get legalPrivacy11List1Item4 =>
      'In the EU, the digital consent age is 16, unless an EU member state sets it lower, no less than 13.';

  @override
  String get legalPrivacy11List1Item5 =>
      'If we learn that a child under 13’s data was collected without a lawful basis, we will delete it.';

  @override
  String get legalPrivacy11CalloutTitle => 'Needs fixing';

  @override
  String get legalPrivacy11CalloutBody =>
      'The app doesn’t have an age-verification gate yet. We list it as a release blocker, not as a control that’s already running.';

  @override
  String get legalPrivacy12Label => 'Document versions';

  @override
  String get legalPrivacy12Title => 'Changes, versions, and contact';

  @override
  String get legalPrivacy12SlideTitle => 'Version and changes';

  @override
  String get legalPrivacy12Summary =>
      'Material changes are announced before taking effect. The version and effective date always show in the app.';

  @override
  String get legalPrivacy12List1Item1 =>
      'Every version has a number and effective date. Current version: 1.0, effective November 1, 2026.';

  @override
  String get legalPrivacy12List1Item2 =>
      'Material changes will be announced in the app at most 14 days before taking effect, except changes required by law.';

  @override
  String get legalPrivacy12List1Item3 =>
      'Old versions can be requested via the privacy contact.';

  @override
  String get legalPrivacy12List1Item4 =>
      'Continuing to use the service after the effective date means you accept the newest version. If you disagree, you can stop using the service and delete your account.';

  @override
  String get legalPrivacy12Body1 => 'Contact: cvfast-contact@gmail.com';

  @override
  String get legalPrivacy12Head1 => 'Legal references';

  @override
  String get legalPrivacy12List2Item1 =>
      'Law No. 27 of 2022 on Personal Data Protection — peraturan.bpk.go.id/Details/229798/uu-no-27-tahun-2022';

  @override
  String get legalPrivacy12List2Item2 =>
      'Government Regulation No. 33 of 2026 on the PDP Law Implementing Regulation — effective January 16, 2027';

  @override
  String get legalPrivacy12List2Item3 =>
      'Law No. 1 of 2024 on the Second Amendment to the ITE Law — peraturan.bpk.go.id/Details/274494';

  @override
  String get legalPrivacy12List2Item4 =>
      'Law No. 8 of 1999 on Consumer Protection, Article 18';

  @override
  String get legalTerms01Label => 'Summary';

  @override
  String get legalTerms01Title => 'Summary';

  @override
  String get legalTerms01SlideTitle => 'Before you start';

  @override
  String get legalTerms01Summary =>
      'CleverCV is a CV writing tool, not a recruitment agency. We don’t promise jobs, and AI can be wrong.';

  @override
  String get legalTerms01List1Item1 =>
      'CleverCV is a tool for writing and tailoring CVs with AI. We are not a recruitment agency, not a job placement company, and we don’t promise employment.';

  @override
  String get legalTerms01List1Item2 =>
      'You own your CV content. We only process it to run the service.';

  @override
  String get legalTerms01List1Item3 =>
      'Some features are paid. Prices and purchase terms are shown on Google Play or the App Store before you pay.';

  @override
  String get legalTerms01List1Item4 =>
      'AI can be wrong. Check every CV before sending it to recruiters.';

  @override
  String get legalTerms01List1Item5 =>
      'You can delete your account anytime from within the app.';

  @override
  String get legalTerms02Label => 'Definitions';

  @override
  String get legalTerms02Title => 'Definitions';

  @override
  String get legalTerms02SlideTitle => 'Terms we use';

  @override
  String get legalTerms02Summary =>
      'Service, Account, Your Content, AI Output, Job Hunter Pass, and App Store have specific meanings in this document.';

  @override
  String get legalTerms02List1Item1 => 'Service';

  @override
  String get legalTerms02List1Item1Detail =>
      'the CleverCV app, website, and features we provide.';

  @override
  String get legalTerms02List1Item2 => 'Account';

  @override
  String get legalTerms02List1Item2Detail =>
      'the access you create with email, a password, or a Google account.';

  @override
  String get legalTerms02List1Item3 => 'Your Content';

  @override
  String get legalTerms02List1Item3Detail =>
      'the text, data, photos, and files you enter, including CV content, work history, and job descriptions.';

  @override
  String get legalTerms02List1Item4 => 'AI Output';

  @override
  String get legalTerms02List1Item4Detail =>
      'text generated by the language model based on your request.';

  @override
  String get legalTerms02List1Item5 => 'Job Hunter Pass';

  @override
  String get legalTerms02List1Item5Detail =>
      'a paid access package with a specific duration.';

  @override
  String get legalTerms02List1Item6 => 'App Store';

  @override
  String get legalTerms02List1Item6Detail =>
      'Google Play Store or Apple App Store.';

  @override
  String get legalTerms03Label => 'Account';

  @override
  String get legalTerms03Title => 'Account and eligibility';

  @override
  String get legalTerms03SlideTitle => 'Account and eligibility';

  @override
  String get legalTerms03Summary =>
      'Minimum age 13, data must be accurate, and you keep your account credentials secret.';

  @override
  String get legalTerms03List1Item1 =>
      'You must be at least 13 years old. If you are under 18, you may only use the Service with parental or guardian consent, and that parent or guardian is also responsible for your use.';

  @override
  String get legalTerms03List1Item2 =>
      'You must provide accurate information and keep it correct. A CV built from false data is your responsibility.';

  @override
  String get legalTerms03List1Item3 =>
      'One person should use one account. You are responsible for keeping your password and device secret.';

  @override
  String get legalTerms03List1Item4 =>
      'You are responsible for all activity that happens through your Account. Tell us immediately if you suspect unauthorized access.';

  @override
  String get legalTerms03List1Item5 =>
      'We may request additional verification if there are indications of abuse, fraud, or violation of these terms.';

  @override
  String get legalTerms04Label => 'Service';

  @override
  String get legalTerms04Title => 'The service we provide';

  @override
  String get legalTerms04SlideTitle => 'The service we provide';

  @override
  String get legalTerms04Summary =>
      'Build, tailor, and export CVs — without promising uninterrupted availability or hiring outcomes.';

  @override
  String get legalTerms04Body1 => 'CleverCV helps you:';

  @override
  String get legalTerms04List1Item1 =>
      'build a CV from profile data, importing an old CV, or uploading transcripts;';

  @override
  String get legalTerms04List1Item2 =>
      'tailor a CV to a specific job description;';

  @override
  String get legalTerms04List1Item3 =>
      'choose a template and export the CV to PDF;';

  @override
  String get legalTerms04List1Item4 => 'store drafts and CV history;';

  @override
  String get legalTerms04List1Item5 =>
      'buy extra access through the Job Hunter Pass.';

  @override
  String get legalTerms04Head1 => 'What we don’t promise:';

  @override
  String get legalTerms04List2Item1 =>
      'uninterrupted availability. We may do maintenance, and features can change or stop;';

  @override
  String get legalTerms04List2Item2 => 'any hiring outcome of any kind;';

  @override
  String get legalTerms04List2Item3 =>
      'that AI Output is error-free or fits a particular position;';

  @override
  String get legalTerms04List2Item4 =>
      'that specific templates will be available forever.';

  @override
  String get legalTerms04Body2 =>
      'Beta features. Some features may be marked beta. Beta features can change or stop without long notice, and we’ll try to warn before shutting them down permanently.';

  @override
  String get legalTerms05Label => 'AI';

  @override
  String get legalTerms05Title => 'AI and AI Output';

  @override
  String get legalTerms05SlideTitle => 'AI and AI Output';

  @override
  String get legalTerms05Summary =>
      'AI output can be wrong and isn’t professional advice. Check every result before use.';

  @override
  String get legalTerms05List1Item1 =>
      'AI Output is generated automatically and can be wrong, including invented experience, numbers, or certifications. You must check and edit it before use.';

  @override
  String get legalTerms05List1Item2 =>
      'AI Output isn’t legal, tax, immigration, or professional career advice. For important decisions, consult a competent human.';

  @override
  String get legalTerms05List1Item3 =>
      'We don’t use AI results to make automated decisions with legal impact on you, such as denying access or setting employability scores.';

  @override
  String get legalTerms05List1Item4 =>
      'You must not rely on CleverCV as the single source of truth about your life history. The data you enter must be provable if a recruiter asks.';

  @override
  String get legalTerms05List1Item5 =>
      'We may limit the number of AI requests per account to keep the service stable and prevent abuse.';

  @override
  String get legalTerms06Label => 'Subscription';

  @override
  String get legalTerms06Title => 'Subscriptions, payments, and refunds';

  @override
  String get legalTerms06SlideTitle => 'Subscriptions and refunds';

  @override
  String get legalTerms06Summary =>
      'Prices shown on Google Play or the App Store. Cancellation through the store. Your rights under Indonesian law still apply.';

  @override
  String get legalTerms06List1Item1 => 'Price';

  @override
  String get legalTerms06List1Item1Detail =>
      'Job Hunter Pass prices are shown on the App Store before purchase, in the currency of your account. We don’t set or charge payments directly.';

  @override
  String get legalTerms06List1Item2 => 'Billing';

  @override
  String get legalTerms06List1Item2Detail =>
      'Payments are processed by Google Play or the Apple App Store under their terms. Recurring subscriptions auto-renew until you cancel through the App Store, by the store’s deadline (usually 24 hours before the next period).';

  @override
  String get legalTerms06List1Item3 => 'Cancellation';

  @override
  String get legalTerms06List1Item3Detail =>
      'You can cancel anytime through the subscription settings on the App Store. Cancellation stops the next renewal; access continues until the end of the paid period.';

  @override
  String get legalTerms06List1Item4 => 'Refunds';

  @override
  String get legalTerms06List1Item4Detail =>
      'Refund requests go through the App Store under their policy. Your rights under Indonesian law still apply and aren’t reduced by these terms, including the right to goods or services that don’t match what was promised.';

  @override
  String get legalTerms06List1Item5 => 'Price changes';

  @override
  String get legalTerms06List1Item5Detail =>
      'We may change prices for the next period. Changes don’t apply retroactively and will be shown on the App Store before you pay.';

  @override
  String get legalTerms06List1Item6 =>
      'Deleting an account with an active subscription';

  @override
  String get legalTerms06List1Item6Detail =>
      'Deleting your account removes access to the remainder of the paid period. The app will warn you before continuing. Refunds follow App Store policy and applicable law.';

  @override
  String get legalTerms07Label => 'Your Content';

  @override
  String get legalTerms07Title => 'Your Content';

  @override
  String get legalTerms07SlideTitle => 'Your Content';

  @override
  String get legalTerms07Summary =>
      'You still own your CV content. We only process it to run the service.';

  @override
  String get legalTerms07Body1 =>
      'You keep ownership of Your Content. We don’t claim ownership of CV content, work history, or files you upload.';

  @override
  String get legalTerms07List1Item1 => 'Limited license';

  @override
  String get legalTerms07List1Item1Detail =>
      'You grant us a non-exclusive license to store, copy, transmit to processing providers, and display Your Content solely to run the Service. The license ends when you delete the content or your account, except copies we must keep by law.';

  @override
  String get legalTerms07List1Item2 => 'Rights warranty';

  @override
  String get legalTerms07List1Item2Detail =>
      'You declare that you have the rights to Your Content and that entering it doesn’t violate others’ rights. Don’t upload CVs, transcripts, or other people’s personal data without their permission.';

  @override
  String get legalTerms07List1Item3 => 'Usage limits';

  @override
  String get legalTerms07List1Item3Detail =>
      'We don’t use your CV content to train public AI models and we don’t sell it.';

  @override
  String get legalTerms07List1Item4 => 'Storage';

  @override
  String get legalTerms07List1Item4Detail =>
      'You’re responsible for keeping copies of important CVs. We’re not a backup service and don’t guarantee recovery of data you’ve deleted.';

  @override
  String get legalTerms08Label => 'Prohibited use';

  @override
  String get legalTerms08Title => 'Prohibited use';

  @override
  String get legalTerms08SlideTitle => 'Prohibited use';

  @override
  String get legalTerms08Summary =>
      'Fake data, reverse engineering, scraping, and other abuse can lead to account suspension.';

  @override
  String get legalTerms08Body1 => 'You must not:';

  @override
  String get legalTerms08List1Item1 =>
      'break the law, including the ITE Law and the PDP Law;';

  @override
  String get legalTerms08List1Item2 =>
      'create CVs or documents with fake data, fake diplomas, or someone else’s identity;';

  @override
  String get legalTerms08List1Item3 =>
      'upload other people’s personal data without their consent;';

  @override
  String get legalTerms08List1Item4 =>
      'copy, sell, or resublicense the Service or our templates;';

  @override
  String get legalTerms08List1Item5 =>
      'reverse engineer, access source code, or try to bypass paid restrictions;';

  @override
  String get legalTerms08List1Item6 =>
      'automate excessive access, scrape data in bulk, or overload the servers;';

  @override
  String get legalTerms08List1Item7 => 'upload malware or malicious code;';

  @override
  String get legalTerms08List1Item8 =>
      'use the Service for spam, fraud, or impersonation;';

  @override
  String get legalTerms08List1Item9 =>
      'disrupt the security or integrity of the Service.';

  @override
  String get legalTerms08Body2 =>
      'Violations can lead to account suspension or termination per section 10.';

  @override
  String get legalTerms09Label => 'Intellectual property';

  @override
  String get legalTerms09Title => 'Intellectual property';

  @override
  String get legalTerms09SlideTitle => 'Intellectual property';

  @override
  String get legalTerms09Summary =>
      'The app, templates, and mascot belong to Clever Labs. Feedback you send is used to improve the service.';

  @override
  String get legalTerms09List1Item1 =>
      'The app, code, interface design, mascot, illustrations, and CV templates belong to Clever Labs and are protected by law.';

  @override
  String get legalTerms09List1Item2 =>
      'We grant you a limited, non-transferable, non-exclusive license to use the Service under these terms. The license ends when your account is closed.';

  @override
  String get legalTerms09List1Item3 =>
      'You must not use our brand or logo without written permission.';

  @override
  String get legalTerms09List1Item4 =>
      'Feedback. If you send suggestions or reports, you allow us to use them to improve the Service without payment. We won’t publish your identity without permission.';

  @override
  String get legalTerms10Label => 'Account suspension';

  @override
  String get legalTerms10Title =>
      'Suspension, termination, and account deletion';

  @override
  String get legalTerms10SlideTitle => 'Suspension and deletion';

  @override
  String get legalTerms10Summary =>
      'You can delete your account anytime; suspensions come with a reason and a chance to object.';

  @override
  String get legalTerms10List1Item1 =>
      'You can stop anytime. Delete your account through the profile menu in the app, or request it through the contact below. Deletion follows the Privacy Policy.';

  @override
  String get legalTerms10List1Item2 =>
      'We may suspend an Account if there are indications of serious violations, fraud, security threats, or legal obligations. Unless urgent or legally required, we will: tell you the reason for suspension; give you a reasonable chance to fix it; explain how to object.';

  @override
  String get legalTerms10List1Item3 =>
      'Service termination. If we shut down the Service entirely, we’ll notify you at most 30 days in advance and, where possible, help you export your CV. Rights to remaining paid periods are settled under applicable law.';

  @override
  String get legalTerms10List1Item4 =>
      'We don’t delete an Account just because you filed a complaint or asked for your privacy rights.';

  @override
  String get legalTerms11Label => 'Limitation of liability';

  @override
  String get legalTerms11Title => 'Limitation of liability';

  @override
  String get legalTerms11SlideTitle => 'If there’s a problem';

  @override
  String get legalTerms11Summary =>
      'The service is provided as is, but we don’t limit liability for gross negligence or consumer rights.';

  @override
  String get legalTerms11List1Item1 =>
      'The Service is provided as is. To the extent allowed by law, we don’t guarantee that the Service will always be available, error-free, or fit particular needs.';

  @override
  String get legalTerms11List1Item2 =>
      'We aren’t responsible for recruiters’ decisions, selection outcomes, or losses arising from CV content you created or approved.';

  @override
  String get legalTerms11List1Item3 =>
      'What we don’t limit. Nothing in these terms limits our liability for: losses arising from our intent or gross negligence; death or bodily injury; fraud; consumer rights that can’t be excluded under Law No. 8 of 1999.';

  @override
  String get legalTerms11List1Item4 =>
      'If we fail to run the Service as agreed, we’re liable for direct losses that are reasonable and provable, to the extent allowed by law.';

  @override
  String get legalTerms11List1Item5 =>
      'You’re responsible for losses arising from data you provided that violates others’ rights or from unlawful use of the Service.';

  @override
  String get legalTerms12Label => 'Governing law';

  @override
  String get legalTerms12Title => 'Governing law and dispute resolution';

  @override
  String get legalTerms12SlideTitle => 'Law and disputes';

  @override
  String get legalTerms12Summary =>
      'Governed by Indonesian law — 30 days of deliberation first, then BPSK or the courts.';

  @override
  String get legalTerms12List1Item1 =>
      'These terms are governed by the law of the Republic of Indonesia.';

  @override
  String get legalTerms12List1Item2 =>
      'Before going to court, we ask you to contact us first at cvfast-contact@gmail.com so the dispute can be settled by deliberation within 30 days.';

  @override
  String get legalTerms12List1Item3 =>
      'If no agreement is reached, you can use consumer dispute resolution mechanisms, including the Consumer Dispute Resolution Body (BPSK) or the competent courts in Indonesia, per your rights as a consumer.';

  @override
  String get legalTerms12List1Item4 =>
      'Language. The Indonesian version is the binding version. Translations, if available, are for convenience only.';

  @override
  String get legalTerms12List1Item5 =>
      'Severability. If one provision is held invalid, the others remain in force.';

  @override
  String get legalTerms12List1Item6 =>
      'Changes to terms. We may update these terms. Material changes are announced at most 14 days before taking effect. Continuing to use means you accept the new version; if you disagree, you can stop and delete your account.';

  @override
  String get legalTerms13Label => 'Contact';

  @override
  String get legalTerms13Title => 'Contact';

  @override
  String get legalTerms13SlideTitle => 'Contact';

  @override
  String get legalTerms13Summary =>
      'Clever Labs — cvfast-contact@gmail.com. Use a clear email subject so it reaches the right person.';

  @override
  String get legalTerms13Body1 => 'Clever Labs — the operator of CleverCV';

  @override
  String get legalTerms13Body2 => 'Email: cvfast-contact@gmail.com';

  @override
  String get legalTerms13Body3 =>
      'For legal questions, privacy, or objections to account suspension, use a clear email subject so your request quickly reaches the right person.';

  @override
  String get legalTerms13Head1 => 'Legal references';

  @override
  String get legalTerms13List1Item1 =>
      'Law No. 8 of 1999 on Consumer Protection, especially Article 18 on standard clauses';

  @override
  String get legalTerms13List1Item2 =>
      'Law No. 27 of 2022 on Personal Data Protection';

  @override
  String get legalTerms13List1Item3 =>
      'Law No. 1 of 2024 on the Second Amendment to the ITE Law';

  @override
  String get legalTerms13List1Item4 =>
      'Indonesian Civil Code, Articles 1320 and 1338 on contract validity and binding force';

  @override
  String get paywallHeadlineDefault => 'your cv is ready.\none last step.';

  @override
  String get paywallSubtitleDefault =>
      'unlock full access to send unlimited tailored applications.';

  @override
  String get paywallHeadlineWallet => 'one pass,\nevery application.';

  @override
  String get paywallSubtitleWallet =>
      'full access for all your job applications, no limits.';

  @override
  String get paywallFeatureUnlimitedDownloads => 'unlimited pdf cv downloads';

  @override
  String get paywallFeatureAllTemplates => 'all 9 professional templates';

  @override
  String get paywallFeatureAiTailoring => 'ai tailoring for every role';

  @override
  String get paywallFeatureAdFree => 'clean, ad-free experience';

  @override
  String get paywallAnnualToggleLabel => 'annual plan';

  @override
  String paywallSavePercent(int percent) {
    return 'save $percent%';
  }

  @override
  String get paywallPerYear => 'per year';

  @override
  String get paywallPerMonth => 'per month';

  @override
  String get paywallPerWeekShort => '/week';

  @override
  String get paywallPer24hShort => '/24 hours';

  @override
  String paywallEquivalentMonthly(String price) {
    return 'only $price/month';
  }

  @override
  String paywallPerDayFlexible(String price) {
    return '$price/day · flexible';
  }

  @override
  String paywallPerDayPill(String price) {
    return '$price/day';
  }

  @override
  String get paywallOneTimePill => 'one-time';

  @override
  String paywallAnnualSavingsSubline(String savings, String perApp) {
    return 'save $savings vs monthly · ≈ $perApp per application';
  }

  @override
  String paywallAnnualSavingsSimple(String savings) {
    return 'save $savings vs monthly';
  }

  @override
  String paywallMonthlyNudge(String savings) {
    return 'switch to annual above to save $savings/year';
  }

  @override
  String paywallCtaAnnual(String price) {
    return 'continue · $price/year';
  }

  @override
  String paywallCtaMonthly(String price) {
    return 'continue · $price/month';
  }

  @override
  String get paywallFooterPrepaid => 'billed via Google Play · no auto-renewal';

  @override
  String get paywallFooterAutoRenew =>
      'billed via Google Play · auto-renews · cancel anytime';

  @override
  String get paywallRestore => 'restore purchases';

  @override
  String get paywallTerms => 'terms';

  @override
  String get paywallPrivacy => 'privacy';

  @override
  String get paywallDownsellPill => 'start small';

  @override
  String get paywallDownsellHeadline =>
      'not ready for a year?\nstart with what you need.';

  @override
  String get paywallTabWeekly => 'weekly';

  @override
  String get paywallTab24h => '24-hour pass';

  @override
  String get paywallWeeklyCaptionAutoRenew =>
      'auto-renews weekly · cancel anytime';

  @override
  String get paywallWeeklyCaptionPrepaid =>
      'full 7-day access · no auto-renewal';

  @override
  String get paywall24hCaption => 'full 24-hour access · no auto-renewal';

  @override
  String paywallHintTry24h(String price) {
    return 'only need it today? pick 24-hour pass · $price one-time';
  }

  @override
  String paywallHintTryWeekly(String price) {
    return 'applying all week? pick weekly · $price';
  }

  @override
  String paywallCtaWeekly(String price) {
    return 'get weekly · $price';
  }

  @override
  String paywallCta24h(String price) {
    return 'get 24-hour pass · $price';
  }

  @override
  String get paywallBackToAnnual => 'back to annual';

  @override
  String get paywallNoThanks => 'no, thanks';

  @override
  String get paywallSuccessPill => '✓ pass active';

  @override
  String get paywallSuccessHeadline => 'welcome to Pro.';

  @override
  String get paywallSuccessSubtitle =>
      'all 9 templates & unlimited cv downloads are now unlocked.';

  @override
  String get paywallPlanLabelAnnual => 'Pro · annual';

  @override
  String get paywallPlanLabelMonthly => 'Pro · monthly';

  @override
  String get paywallPlanLabelWeekly => 'Pro · weekly';

  @override
  String get paywallPlanLabel24h => 'Pro · 24-hour pass';

  @override
  String paywallSavingsChip(String amount) {
    return 'save $amount';
  }

  @override
  String paywallActiveUntil(String date, String price) {
    return 'active until $date · $price';
  }

  @override
  String get paywallSuccessCtaDownload => 'download my cv now';

  @override
  String get paywallSuccessCtaStart => 'start creating cv';

  @override
  String get paywallSuccessViewWallet => 'view transaction history';

  @override
  String get paywallPendingPill => 'payment pending';

  @override
  String get paywallPendingHeadline => 'your payment is processing.';

  @override
  String get paywallPendingSubtitle =>
      'complete payment via Google Play. your Pro pass will unlock automatically once confirmed.';

  @override
  String get paywallPendingCta => 'got it';

  @override
  String get paywallErrorNoProducts =>
      'plans are unavailable right now. please try again shortly.';

  @override
  String get paywallErrorGeneric =>
      'couldn\'t complete purchase. please try again.';

  @override
  String get paywallRestoreSuccess => 'purchases restored!';

  @override
  String get paywallRestoreEmpty => 'no active subscription found.';

  @override
  String templateQuotaRemaining(int count) {
    return '$count free';
  }

  @override
  String get templateUnlockProBadge => 'get Pro';

  @override
  String get templateLockedBannerTitle => 'free exports used up';

  @override
  String get templateLockedBannerSubtitle =>
      'go Pro to unlock all 9 templates with unlimited exports';

  @override
  String get templateUnlockAllCta => 'unlock all templates · Pro';

  @override
  String get aiTailoringAnalyzingMatch => 'analyzing profile match';

  @override
  String get aiTailoringMatchingKeywords => 'matching ATS keywords';

  @override
  String get aiTailoringCheckingRecruiter => 'checking recruiter standards';

  @override
  String get ocrFilteringRequirements => 'filtering key requirements';

  @override
  String get pdfVerifyingAts => 'verifying ATS structure';

  @override
  String get importCvReading => 'reading existing CV';

  @override
  String get importCvExtractingHistory => 'extracting work history';

  @override
  String get importCvDetectingSkills => 'detecting education & skills';

  @override
  String get importCvFillingBank => 'auto-filling career bank';

  @override
  String get importKhsScanning => 'scanning academic transcript';

  @override
  String get importKhsReadingCourses => 'reading course list';

  @override
  String get importKhsExtractingGrades => 'extracting grades & credits';

  @override
  String get importKhsOrganizing => 'organizing academic records';

  @override
  String get authLoadingVerifying => 'verifying your account';

  @override
  String get authLoadingSyncingBank => 'loading career bank';

  @override
  String get authLoadingPreparing => 'preparing your workspace';

  @override
  String get profileSectionSubscription => 'subscription';

  @override
  String get profileSectionSecurity => 'security';

  @override
  String get subscriptionPlanFree => 'free plan';

  @override
  String subscriptionFreeQuotaUsed(int used, int max) {
    return '$used of $max free exports used';
  }

  @override
  String get subscriptionFreeUpgradeDesc =>
      'go Pro to unlock all 9 templates & unlimited pdf exports.';

  @override
  String get subscriptionUpgradeCta => 'upgrade to Pro';

  @override
  String get subscriptionManagePlan => 'manage plan';

  @override
  String subscriptionActiveUntilDate(String date) {
    return 'active until $date';
  }

  @override
  String get subscriptionActiveLifetime => 'active forever';

  @override
  String subscriptionProPerksSummary(String remaining) {
    return '$remaining left · 9 templates & unlimited pdf exports';
  }

  @override
  String get subscriptionProPerksOnly => '9 templates & unlimited pdf exports';

  @override
  String get subscriptionTierAnnual => 'annual';

  @override
  String get subscriptionTierMonthly => 'monthly';

  @override
  String get subscriptionTierWeekly => 'weekly';

  @override
  String get subscriptionTier3d => '3 days';

  @override
  String get subscriptionTier24h => '24 hours';

  @override
  String get subscriptionTierLifetime => 'lifetime';

  @override
  String get subscriptionPass24hTitle => '24h Pass';

  @override
  String get subscriptionPass3dTitle => '3-Day Pass';

  @override
  String get txEventPurchase => 'new purchase';

  @override
  String get txEventRenewal => 'renewal';

  @override
  String get txEventCanceled => 'canceled';

  @override
  String get txEventExpired => 'expired';

  @override
  String get txEventPlanChanged => 'plan changed';

  @override
  String get txEventActivated => 'pass activated';

  @override
  String get txStatusActive => 'active';

  @override
  String get txStatusLifetime => 'lifetime';

  @override
  String get txStatusCanceled => 'canceled';

  @override
  String get txStatusExpired => 'expired';

  @override
  String get txFooterProcessedByStore => 'payments processed via Google Play';

  @override
  String get txEmptyTitle => 'no transactions yet';

  @override
  String get txEmptySubtitle =>
      'your Pro purchases and renewal history will show up here.';

  @override
  String get txEmptyCta => 'explore Pro plans';

  @override
  String get previewWithPhoto => 'with photo';

  @override
  String get previewWithoutPhoto => 'no photo';

  @override
  String get previewEditPhotoShort => 'edit';

  @override
  String get slideToExport => 'slide to export';

  @override
  String get justNow => 'just now';

  @override
  String get copyLabel => 'copy';
}
