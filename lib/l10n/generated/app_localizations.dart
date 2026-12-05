import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String years(int count);

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String months(int count);

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String weeks(int count);

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String hours(int count);

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String minutes(int count);

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'add'**
  String get add;

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'added'**
  String get added;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get and;

  /// No description provided for @applyingDesign.
  ///
  /// In en, this message translates to:
  /// **'balancing margins & spacing'**
  String get applyingDesign;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'back'**
  String get back;

  /// No description provided for @bold.
  ///
  /// In en, this message translates to:
  /// **'bold'**
  String get bold;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'camera'**
  String get camera;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'cancel'**
  String get cancel;

  /// No description provided for @checkingSystem.
  ///
  /// In en, this message translates to:
  /// **'checking system...'**
  String get checkingSystem;

  /// No description provided for @clearLocalData.
  ///
  /// In en, this message translates to:
  /// **'clear local data as well (full reset)'**
  String get clearLocalData;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'close'**
  String get close;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'complete'**
  String get complete;

  /// No description provided for @continueChooseTemplate.
  ///
  /// In en, this message translates to:
  /// **'continue: choose template'**
  String get continueChooseTemplate;

  /// No description provided for @continueToReview.
  ///
  /// In en, this message translates to:
  /// **'continue: review data'**
  String get continueToReview;

  /// No description provided for @creatingPages.
  ///
  /// In en, this message translates to:
  /// **'aligning page layout'**
  String get creatingPages;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'download'**
  String get download;

  /// No description provided for @downloadPDF.
  ///
  /// In en, this message translates to:
  /// **'download pdf'**
  String get downloadPDF;

  /// No description provided for @downloadPDFDescription.
  ///
  /// In en, this message translates to:
  /// **'this pdf is stored in the cloud. would you like to download it now?'**
  String get downloadPDFDescription;

  /// No description provided for @downloadComplete.
  ///
  /// In en, this message translates to:
  /// **'download complete'**
  String get downloadComplete;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'download failed: {error}'**
  String downloadFailed(String error);

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'untitled'**
  String get untitled;

  /// No description provided for @openPDF.
  ///
  /// In en, this message translates to:
  /// **'open pdf'**
  String get openPDF;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'delete'**
  String get delete;

  /// No description provided for @exitWithoutSaving.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get exitWithoutSaving;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'failed'**
  String get failed;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'gender'**
  String get gender;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'view all'**
  String get viewAll;

  /// No description provided for @finalizingPdf.
  ///
  /// In en, this message translates to:
  /// **'rendering crisp PDF'**
  String get finalizingPdf;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'gallery'**
  String get gallery;

  /// No description provided for @generatingPdfBadge.
  ///
  /// In en, this message translates to:
  /// **'generating pdf'**
  String get generatingPdfBadge;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'go home'**
  String get goHome;

  /// No description provided for @improving.
  ///
  /// In en, this message translates to:
  /// **'improving...'**
  String get improving;

  /// No description provided for @keepLocalData.
  ///
  /// In en, this message translates to:
  /// **'keep my local data (master profile)'**
  String get keepLocalData;

  /// No description provided for @loadingPreview.
  ///
  /// In en, this message translates to:
  /// **'preparing CV previews'**
  String get loadingPreview;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'next'**
  String get next;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get other;

  /// No description provided for @pdfFile.
  ///
  /// In en, this message translates to:
  /// **'pdf file'**
  String get pdfFile;

  /// No description provided for @polishing.
  ///
  /// In en, this message translates to:
  /// **'polishing...'**
  String get polishing;

  /// No description provided for @preparingGallery.
  ///
  /// In en, this message translates to:
  /// **'matching ATS styles'**
  String get preparingGallery;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'present'**
  String get present;

  /// No description provided for @previewCV.
  ///
  /// In en, this message translates to:
  /// **'preview cv'**
  String get previewCV;

  /// No description provided for @processingData.
  ///
  /// In en, this message translates to:
  /// **'structuring CV hierarchy'**
  String get processingData;

  /// No description provided for @rephrasing.
  ///
  /// In en, this message translates to:
  /// **'rephrasing...'**
  String get rephrasing;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'required'**
  String get requiredField;

  /// No description provided for @requiredFieldFriendly.
  ///
  /// In en, this message translates to:
  /// **'this is required!'**
  String get requiredFieldFriendly;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'you\'re offline'**
  String get offlineTitle;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'check your internet connection — clever will pick up right where you left off.'**
  String get offlineMessage;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'something went wrong'**
  String get errorGeneric;

  /// No description provided for @errorRetryHint.
  ///
  /// In en, this message translates to:
  /// **'check your connection, then try again.'**
  String get errorRetryHint;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'retry'**
  String get retry;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'save'**
  String get save;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'select date'**
  String get selectDate;

  /// No description provided for @skipIntro.
  ///
  /// In en, this message translates to:
  /// **'skip'**
  String get skipIntro;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'start now'**
  String get startNow;

  /// No description provided for @stayHere.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get stayHere;

  /// No description provided for @syncAnywhere.
  ///
  /// In en, this message translates to:
  /// **'access from any device, auto-sync'**
  String get syncAnywhere;

  /// No description provided for @syncData.
  ///
  /// In en, this message translates to:
  /// **'sync data'**
  String get syncData;

  /// No description provided for @typeHere.
  ///
  /// In en, this message translates to:
  /// **'type here...'**
  String get typeHere;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'unknown error'**
  String get unknownError;

  /// No description provided for @unknownErrorDesc.
  ///
  /// In en, this message translates to:
  /// **'something went wrong, but we aren\'t sure what.'**
  String get unknownErrorDesc;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'update'**
  String get update;

  /// No description provided for @untilNow.
  ///
  /// In en, this message translates to:
  /// **'until now'**
  String get untilNow;

  /// No description provided for @uploadInstruction.
  ///
  /// In en, this message translates to:
  /// **'tap to upload your professional photo'**
  String get uploadInstruction;

  /// No description provided for @uploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'uploading photo...'**
  String get uploadingPhoto;

  /// No description provided for @validatingLink.
  ///
  /// In en, this message translates to:
  /// **'validating link...'**
  String get validatingLink;

  /// No description provided for @writeSomething.
  ///
  /// In en, this message translates to:
  /// **'please write something'**
  String get writeSomething;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get year;

  /// No description provided for @uploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'upload photo'**
  String get uploadPhoto;

  /// No description provided for @cleverYes.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get cleverYes;

  /// No description provided for @cleverNo.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get cleverNo;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'total'**
  String get total;

  /// No description provided for @searchResult.
  ///
  /// In en, this message translates to:
  /// **'search results'**
  String get searchResult;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @authWallBuyCredits.
  ///
  /// In en, this message translates to:
  /// **'sign in to get pass'**
  String get authWallBuyCredits;

  /// No description provided for @authWallBuyCreditsDesc.
  ///
  /// In en, this message translates to:
  /// **'an account is required to activate a job hunter pass'**
  String get authWallBuyCreditsDesc;

  /// No description provided for @authWallCreateCV.
  ///
  /// In en, this message translates to:
  /// **'sign in to create your cv'**
  String get authWallCreateCV;

  /// No description provided for @authWallCreateCVDesc.
  ///
  /// In en, this message translates to:
  /// **'an account is required to create and save your cv'**
  String get authWallCreateCVDesc;

  /// No description provided for @authWallSelectTemplate.
  ///
  /// In en, this message translates to:
  /// **'sign in to select a template'**
  String get authWallSelectTemplate;

  /// No description provided for @authWallSelectTemplateDesc.
  ///
  /// In en, this message translates to:
  /// **'an account is required to choose a template'**
  String get authWallSelectTemplateDesc;

  /// No description provided for @cantOpenEmail.
  ///
  /// In en, this message translates to:
  /// **'could not open email app.'**
  String get cantOpenEmail;

  /// No description provided for @checkSpamFolder.
  ///
  /// In en, this message translates to:
  /// **'can\'t find it? please check your spam or junk folder.'**
  String get checkSpamFolder;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'continue with google'**
  String get continueWithGoogle;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'create account'**
  String get createAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'email'**
  String get email;

  /// No description provided for @emailNotVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'email not verified yet. please check your inbox.'**
  String get emailNotVerifiedYet;

  /// No description provided for @emailVerifiedSuccess.
  ///
  /// In en, this message translates to:
  /// **'email verified successfully!'**
  String get emailVerifiedSuccess;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'forgot password'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordResetMessage.
  ///
  /// In en, this message translates to:
  /// **'enter your email address and we\'ll send you a link to reset your password.'**
  String get forgotPasswordResetMessage;

  /// No description provided for @iHaveVerified.
  ///
  /// In en, this message translates to:
  /// **'i have verified'**
  String get iHaveVerified;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'log in'**
  String get logIn;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'login'**
  String get login;

  /// No description provided for @loginToSave.
  ///
  /// In en, this message translates to:
  /// **'login to access all features'**
  String get loginToSave;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'password'**
  String get password;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'please enter your email'**
  String get pleaseEnterEmail;

  /// No description provided for @resendEmail.
  ///
  /// In en, this message translates to:
  /// **'resend verification email'**
  String get resendEmail;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'send reset link'**
  String get sendResetLink;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'sign up'**
  String get signUp;

  /// No description provided for @unlockFeatures.
  ///
  /// In en, this message translates to:
  /// **'activate job hunter pass'**
  String get unlockFeatures;

  /// No description provided for @userNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'user not logged in'**
  String get userNotLoggedIn;

  /// No description provided for @verificationEmailSent.
  ///
  /// In en, this message translates to:
  /// **'verification email sent!'**
  String get verificationEmailSent;

  /// No description provided for @verificationSentTo.
  ///
  /// In en, this message translates to:
  /// **'a verification link has been sent to {email}. please check your inbox and spam folder.'**
  String verificationSentTo(String email);

  /// No description provided for @verifyYourEmail.
  ///
  /// In en, this message translates to:
  /// **'verify your email'**
  String get verifyYourEmail;

  /// No description provided for @cleverGetStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nice to meet you!'**
  String get cleverGetStartedTitle;

  /// No description provided for @cleverGetStartedSubtitle1.
  ///
  /// In en, this message translates to:
  /// **'feel more confident with tailored cvs.'**
  String get cleverGetStartedSubtitle1;

  /// No description provided for @cleverGetStartedSubtitle2.
  ///
  /// In en, this message translates to:
  /// **'without the manual editing anymore.'**
  String get cleverGetStartedSubtitle2;

  /// No description provided for @cleverSignInGreeting.
  ///
  /// In en, this message translates to:
  /// **'welcome back!'**
  String get cleverSignInGreeting;

  /// No description provided for @cleverGoogleSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Google'**
  String get cleverGoogleSignUp;

  /// No description provided for @cleverGoogleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get cleverGoogleSignIn;

  /// No description provided for @cleverEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'enter a valid email'**
  String get cleverEmailInvalid;

  /// No description provided for @cleverConsentLine.
  ///
  /// In en, this message translates to:
  /// **'I have read the Privacy Policy & Terms'**
  String get cleverConsentLine;

  /// No description provided for @addCertification.
  ///
  /// In en, this message translates to:
  /// **'add certification'**
  String get addCertification;

  /// No description provided for @addEducation.
  ///
  /// In en, this message translates to:
  /// **'add education'**
  String get addEducation;

  /// No description provided for @addExperience.
  ///
  /// In en, this message translates to:
  /// **'add experience'**
  String get addExperience;

  /// No description provided for @addSubject.
  ///
  /// In en, this message translates to:
  /// **'add subject'**
  String get addSubject;

  /// No description provided for @addSkill.
  ///
  /// In en, this message translates to:
  /// **'add skill'**
  String get addSkill;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'birth date'**
  String get birthDate;

  /// No description provided for @certificationName.
  ///
  /// In en, this message translates to:
  /// **'certification name'**
  String get certificationName;

  /// No description provided for @certificationTitle.
  ///
  /// In en, this message translates to:
  /// **'certifications & licenses'**
  String get certificationTitle;

  /// No description provided for @certifications.
  ///
  /// In en, this message translates to:
  /// **'certifications'**
  String get certifications;

  /// No description provided for @certificationsLicenses.
  ///
  /// In en, this message translates to:
  /// **'certifications & licenses'**
  String get certificationsLicenses;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'company'**
  String get company;

  /// No description provided for @companyHint.
  ///
  /// In en, this message translates to:
  /// **'company name (optional)'**
  String get companyHint;

  /// No description provided for @contactHint.
  ///
  /// In en, this message translates to:
  /// **'so we can get back to you...'**
  String get contactHint;

  /// No description provided for @contactOptional.
  ///
  /// In en, this message translates to:
  /// **'email / whatsapp (optional)'**
  String get contactOptional;

  /// No description provided for @degree.
  ///
  /// In en, this message translates to:
  /// **'degree / major'**
  String get degree;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'explain your main responsibilities and achievements...'**
  String get descriptionHint;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'education'**
  String get education;

  /// No description provided for @educationHistory.
  ///
  /// In en, this message translates to:
  /// **'education history'**
  String get educationHistory;

  /// No description provided for @educationTitle.
  ///
  /// In en, this message translates to:
  /// **'education history'**
  String get educationTitle;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'end date'**
  String get endDate;

  /// No description provided for @experience.
  ///
  /// In en, this message translates to:
  /// **'experience'**
  String get experience;

  /// No description provided for @experienceTitle.
  ///
  /// In en, this message translates to:
  /// **'work experience'**
  String get experienceTitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'full name'**
  String get fullName;

  /// No description provided for @header.
  ///
  /// In en, this message translates to:
  /// **'header'**
  String get header;

  /// No description provided for @issuer.
  ///
  /// In en, this message translates to:
  /// **'issuer'**
  String get issuer;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'job title'**
  String get jobTitle;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'ex: jakarta -> dki jakarta, south jakarta'**
  String get locationHint;

  /// No description provided for @noCertifications.
  ///
  /// In en, this message translates to:
  /// **'no certifications yet.'**
  String get noCertifications;

  /// No description provided for @noEducation.
  ///
  /// In en, this message translates to:
  /// **'no education history yet.'**
  String get noEducation;

  /// No description provided for @noExperience.
  ///
  /// In en, this message translates to:
  /// **'no work experience yet.'**
  String get noExperience;

  /// No description provided for @noSkills.
  ///
  /// In en, this message translates to:
  /// **'no skills yet.'**
  String get noSkills;

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'contact information'**
  String get personalInfo;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'phone number'**
  String get phoneNumber;

  /// No description provided for @positionHint.
  ///
  /// In en, this message translates to:
  /// **'position (ex: ui designer)'**
  String get positionHint;

  /// No description provided for @professionalSummary.
  ///
  /// In en, this message translates to:
  /// **'professional summary'**
  String get professionalSummary;

  /// No description provided for @scanKHSTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Study Result Card (KHS)'**
  String get scanKHSTitle;

  /// No description provided for @scanKHSMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a source to extract GPA and subjects'**
  String get scanKHSMessage;

  /// No description provided for @academicSubjects.
  ///
  /// In en, this message translates to:
  /// **'academic subjects'**
  String get academicSubjects;

  /// No description provided for @subjectName.
  ///
  /// In en, this message translates to:
  /// **'subject name'**
  String get subjectName;

  /// No description provided for @gradeOptional.
  ///
  /// In en, this message translates to:
  /// **'grade (optional)'**
  String get gradeOptional;

  /// No description provided for @whatDidYouLearn.
  ///
  /// In en, this message translates to:
  /// **'what did you learn? (optional)'**
  String get whatDidYouLearn;

  /// No description provided for @gpaLabel.
  ///
  /// In en, this message translates to:
  /// **'GPA / IPK'**
  String get gpaLabel;

  /// No description provided for @educationDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'description / honors'**
  String get educationDescriptionLabel;

  /// No description provided for @educationDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Summa Cum Laude, Major in Computer Science'**
  String get educationDescriptionHint;

  /// No description provided for @schoolHint.
  ///
  /// In en, this message translates to:
  /// **'ex: university of indonesia'**
  String get schoolHint;

  /// No description provided for @schoolLabel.
  ///
  /// In en, this message translates to:
  /// **'school / university'**
  String get schoolLabel;

  /// No description provided for @schoolName.
  ///
  /// In en, this message translates to:
  /// **'school name'**
  String get schoolName;

  /// No description provided for @shortDescription.
  ///
  /// In en, this message translates to:
  /// **'short description'**
  String get shortDescription;

  /// No description provided for @skills.
  ///
  /// In en, this message translates to:
  /// **'skills'**
  String get skills;

  /// No description provided for @skillsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'list all your skills. ai will highlight the ones that best match the position you are aiming for.'**
  String get skillsSubtitle;

  /// No description provided for @skillsTitle.
  ///
  /// In en, this message translates to:
  /// **'what are your skills?'**
  String get skillsTitle;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'start date'**
  String get startDate;

  /// No description provided for @summaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'summary cannot be empty'**
  String get summaryEmpty;

  /// No description provided for @summaryHint.
  ///
  /// In en, this message translates to:
  /// **'write a brief professional summary...'**
  String get summaryHint;

  /// No description provided for @targetPosition.
  ///
  /// In en, this message translates to:
  /// **'target position'**
  String get targetPosition;

  /// No description provided for @whatJobApply.
  ///
  /// In en, this message translates to:
  /// **'what job are you applying for?'**
  String get whatJobApply;

  /// No description provided for @workExperience.
  ///
  /// In en, this message translates to:
  /// **'work experience'**
  String get workExperience;

  /// No description provided for @cleverWelcomePersonaTitle.
  ///
  /// In en, this message translates to:
  /// **'which team are you on?'**
  String get cleverWelcomePersonaTitle;

  /// No description provided for @cleverPersonaStudent.
  ///
  /// In en, this message translates to:
  /// **'student'**
  String get cleverPersonaStudent;

  /// No description provided for @cleverPersonaJobSeeker.
  ///
  /// In en, this message translates to:
  /// **'active job seeker'**
  String get cleverPersonaJobSeeker;

  /// No description provided for @cleverPersonaCareerSwitcher.
  ///
  /// In en, this message translates to:
  /// **'switching careers'**
  String get cleverPersonaCareerSwitcher;

  /// No description provided for @cleverWelcomeBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'how much have you spent on a single CV service?'**
  String get cleverWelcomeBudgetTitle;

  /// No description provided for @cleverWelcomeSingleCvTitle.
  ///
  /// In en, this message translates to:
  /// **'do you use just 1 CV for every application?'**
  String get cleverWelcomeSingleCvTitle;

  /// No description provided for @cleverWelcomeAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'how many jobs do you apply to in a day?'**
  String get cleverWelcomeAppsTitle;

  /// No description provided for @cleverWelcomeReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'what makes you put off making tailored CVs?'**
  String get cleverWelcomeReasonTitle;

  /// No description provided for @cleverReasonCompanyResearch.
  ///
  /// In en, this message translates to:
  /// **'company research'**
  String get cleverReasonCompanyResearch;

  /// No description provided for @cleverReasonRepromptAi.
  ///
  /// In en, this message translates to:
  /// **'re-prompting chatGPT'**
  String get cleverReasonRepromptAi;

  /// No description provided for @cleverReasonManualTemplate.
  ///
  /// In en, this message translates to:
  /// **'editing templates manually'**
  String get cleverReasonManualTemplate;

  /// No description provided for @cleverReasonRepeatedForms.
  ///
  /// In en, this message translates to:
  /// **'filling in the same forms again'**
  String get cleverReasonRepeatedForms;

  /// No description provided for @cleverWelcomeThanksTitle.
  ///
  /// In en, this message translates to:
  /// **'thank you for trusting us.'**
  String get cleverWelcomeThanksTitle;

  /// No description provided for @cleverWelcomePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'your privacy and personal security are our top priority.'**
  String get cleverWelcomePrivacyNote;

  /// No description provided for @cleverReadMore.
  ///
  /// In en, this message translates to:
  /// **'read more'**
  String get cleverReadMore;

  /// No description provided for @legalReadFull.
  ///
  /// In en, this message translates to:
  /// **'Read the full document'**
  String get legalReadFull;

  /// No description provided for @legalSwitchToTerms.
  ///
  /// In en, this message translates to:
  /// **'Read the Terms & Conditions'**
  String get legalSwitchToTerms;

  /// No description provided for @legalSwitchToPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Read the Privacy Policy'**
  String get legalSwitchToPrivacy;

  /// No description provided for @legalSectionWord.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get legalSectionWord;

  /// No description provided for @cleverWelcomeSocialProofTitle.
  ///
  /// In en, this message translates to:
  /// **'applying to 100 openings becomes effective with tailored CVs!'**
  String get cleverWelcomeSocialProofTitle;

  /// No description provided for @cleverIntroTagline.
  ///
  /// In en, this message translates to:
  /// **'Your experience, always within reach.'**
  String get cleverIntroTagline;

  /// No description provided for @cleverIntroSupport.
  ///
  /// In en, this message translates to:
  /// **'build a professional track record you can use every time an opportunity comes.'**
  String get cleverIntroSupport;

  /// No description provided for @cleverIntroCta.
  ///
  /// In en, this message translates to:
  /// **'start now'**
  String get cleverIntroCta;

  /// No description provided for @cleverPanelHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'header'**
  String get cleverPanelHeaderTitle;

  /// No description provided for @cleverPanelHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'this information appears in your CV header as contact details.'**
  String get cleverPanelHeaderSubtitle;

  /// No description provided for @cleverPhoneField.
  ///
  /// In en, this message translates to:
  /// **'phone number'**
  String get cleverPhoneField;

  /// No description provided for @cleverTooltipBirthDate.
  ///
  /// In en, this message translates to:
  /// **'some job offers list age requirements — the AI tailoring uses this to match you.'**
  String get cleverTooltipBirthDate;

  /// No description provided for @cleverTooltipGender.
  ///
  /// In en, this message translates to:
  /// **'some job offers target a specific gender — the AI tailoring uses this to match you.'**
  String get cleverTooltipGender;

  /// No description provided for @cleverYearsOld.
  ///
  /// In en, this message translates to:
  /// **'{age} y.o.'**
  String cleverYearsOld(Object age);

  /// No description provided for @cleverGenderMale.
  ///
  /// In en, this message translates to:
  /// **'male'**
  String get cleverGenderMale;

  /// No description provided for @cleverGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'female'**
  String get cleverGenderFemale;

  /// No description provided for @cleverGenderNone.
  ///
  /// In en, this message translates to:
  /// **'rather not say'**
  String get cleverGenderNone;

  /// No description provided for @cleverConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'save your changes?'**
  String get cleverConfirmTitle;

  /// No description provided for @cleverConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'you have unsaved progress on your profile.'**
  String get cleverConfirmMessage;

  /// No description provided for @cleverConfirmSave.
  ///
  /// In en, this message translates to:
  /// **'save draft'**
  String get cleverConfirmSave;

  /// No description provided for @cleverConfirmDiscard.
  ///
  /// In en, this message translates to:
  /// **'discard'**
  String get cleverConfirmDiscard;

  /// No description provided for @cleverMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'choose your method'**
  String get cleverMethodTitle;

  /// No description provided for @cleverMethodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'pick whatever is most comfortable for filling in your career bank.'**
  String get cleverMethodSubtitle;

  /// No description provided for @cleverMethodScan.
  ///
  /// In en, this message translates to:
  /// **'scan'**
  String get cleverMethodScan;

  /// No description provided for @cleverMethodScanDesc.
  ///
  /// In en, this message translates to:
  /// **'import your professional history from an old cv draft.'**
  String get cleverMethodScanDesc;

  /// No description provided for @cleverMethodCerita.
  ///
  /// In en, this message translates to:
  /// **'story'**
  String get cleverMethodCerita;

  /// No description provided for @cleverMethodCeritaDesc.
  ///
  /// In en, this message translates to:
  /// **'no cv yet? just tell us your whole professional history'**
  String get cleverMethodCeritaDesc;

  /// No description provided for @cleverScanSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'your professional history gets extracted automatically by AI.'**
  String get cleverScanSheetSubtitle;

  /// No description provided for @cleverUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'upload photo'**
  String get cleverUploadPhoto;

  /// No description provided for @cleverUploadPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'use the camera or pick from your gallery.'**
  String get cleverUploadPhotoHint;

  /// No description provided for @cleverUploadFile.
  ///
  /// In en, this message translates to:
  /// **'upload file'**
  String get cleverUploadFile;

  /// No description provided for @cleverUploadFileHint.
  ///
  /// In en, this message translates to:
  /// **'pick a document from this device.'**
  String get cleverUploadFileHint;

  /// No description provided for @cleverExperienceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'add every work experience you have.'**
  String get cleverExperienceSubtitle;

  /// No description provided for @cleverListLabel.
  ///
  /// In en, this message translates to:
  /// **'list'**
  String get cleverListLabel;

  /// No description provided for @cleverEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'nothing here yet'**
  String get cleverEmptyTitle;

  /// No description provided for @cleverEmptyExperiencePrompt.
  ///
  /// In en, this message translates to:
  /// **'start adding your work experience!'**
  String get cleverEmptyExperiencePrompt;

  /// No description provided for @cleverSkip.
  ///
  /// In en, this message translates to:
  /// **'skip'**
  String get cleverSkip;

  /// No description provided for @cleverDeleteExperienceTitle.
  ///
  /// In en, this message translates to:
  /// **'delete this experience?'**
  String get cleverDeleteExperienceTitle;

  /// No description provided for @cleverConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'delete'**
  String get cleverConfirmDelete;

  /// No description provided for @cleverToggleType.
  ///
  /// In en, this message translates to:
  /// **'type'**
  String get cleverToggleType;

  /// No description provided for @cleverToggleDictate.
  ///
  /// In en, this message translates to:
  /// **'dictate'**
  String get cleverToggleDictate;

  /// No description provided for @cleverEducationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'add every education you have completed.'**
  String get cleverEducationSubtitle;

  /// No description provided for @cleverEmptyEducationPrompt.
  ///
  /// In en, this message translates to:
  /// **'start adding your education!'**
  String get cleverEmptyEducationPrompt;

  /// No description provided for @cleverDeleteEducationTitle.
  ///
  /// In en, this message translates to:
  /// **'delete this education?'**
  String get cleverDeleteEducationTitle;

  /// No description provided for @cleverCertificationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'add every certification and license you hold.'**
  String get cleverCertificationSubtitle;

  /// No description provided for @cleverEmptyCertificationPrompt.
  ///
  /// In en, this message translates to:
  /// **'start adding your certifications!'**
  String get cleverEmptyCertificationPrompt;

  /// No description provided for @cleverDeleteCertificationTitle.
  ///
  /// In en, this message translates to:
  /// **'delete this certification?'**
  String get cleverDeleteCertificationTitle;

  /// No description provided for @cleverEmptySkillsPrompt.
  ///
  /// In en, this message translates to:
  /// **'start adding your skills!'**
  String get cleverEmptySkillsPrompt;

  /// No description provided for @cleverCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'all set!'**
  String get cleverCompleteTitle;

  /// No description provided for @cleverCompleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'your profile is complete.\nnow all that\'s left is making your first CV.'**
  String get cleverCompleteSubtitle;

  /// No description provided for @cleverCompleteSummary.
  ///
  /// In en, this message translates to:
  /// **'profile summary'**
  String get cleverCompleteSummary;

  /// No description provided for @cleverCompleteProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} of 5'**
  String cleverCompleteProgress(int completed);

  /// No description provided for @cleverCompleteCount.
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String cleverCompleteCount(int count);

  /// No description provided for @cleverCompleteRowHeader.
  ///
  /// In en, this message translates to:
  /// **'header — name, contact, birth date'**
  String get cleverCompleteRowHeader;

  /// No description provided for @cleverCompleteFootnote.
  ///
  /// In en, this message translates to:
  /// **'you can edit everything anytime in your profile.'**
  String get cleverCompleteFootnote;

  /// Import loading screen title per staging
  ///
  /// In en, this message translates to:
  /// **'importing'**
  String get cleverImportingTitle;

  /// No description provided for @cvDataExists.
  ///
  /// In en, this message translates to:
  /// **'cv data already exists in your profile.'**
  String get cvDataExists;

  /// No description provided for @cvImportedSuccess.
  ///
  /// In en, this message translates to:
  /// **'cv imported successfully! let\'s complete your profile.'**
  String get cvImportedSuccess;

  /// No description provided for @importCV.
  ///
  /// In en, this message translates to:
  /// **'import cv'**
  String get importCV;

  /// No description provided for @importCVMessage.
  ///
  /// In en, this message translates to:
  /// **'choose how to import your cv:'**
  String get importCVMessage;

  /// No description provided for @importCVTitle.
  ///
  /// In en, this message translates to:
  /// **'import cv'**
  String get importCVTitle;

  /// No description provided for @importFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'failed to import cv. please try again!'**
  String get importFailedMessage;

  /// No description provided for @importFromCV.
  ///
  /// In en, this message translates to:
  /// **'import from cv'**
  String get importFromCV;

  /// No description provided for @importSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'cv imported successfully!\nadded: {expCount} experience, {eduCount} education, {skillsCount} skills'**
  String importSuccessMessage(
    Object eduCount,
    Object expCount,
    Object skillsCount,
  );

  /// No description provided for @importSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'import successful!'**
  String get importSuccessTitle;

  /// No description provided for @importSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'here\'s what we found in your cv:'**
  String get importSuccessSubtitle;

  /// No description provided for @importSuccessPersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'personal info detected'**
  String get importSuccessPersonalInfo;

  /// No description provided for @importSuccessExperience.
  ///
  /// In en, this message translates to:
  /// **'{count} experience(s)'**
  String importSuccessExperience(int count);

  /// No description provided for @importSuccessEducation.
  ///
  /// In en, this message translates to:
  /// **'{count} education(s)'**
  String importSuccessEducation(int count);

  /// No description provided for @importSuccessSkills.
  ///
  /// In en, this message translates to:
  /// **'{count} skill(s)'**
  String importSuccessSkills(int count);

  /// No description provided for @importSuccessCertifications.
  ///
  /// In en, this message translates to:
  /// **'{count} certification(s)'**
  String importSuccessCertifications(int count);

  /// No description provided for @importSuccessContinue.
  ///
  /// In en, this message translates to:
  /// **'continue'**
  String get importSuccessContinue;

  /// No description provided for @importSuccessNoNewData.
  ///
  /// In en, this message translates to:
  /// **'all data already exists in your profile.'**
  String get importSuccessNoNewData;

  /// No description provided for @jobExtractionFailed.
  ///
  /// In en, this message translates to:
  /// **'failed to extract job posting'**
  String get jobExtractionFailed;

  /// No description provided for @jobExtractionSuccess.
  ///
  /// In en, this message translates to:
  /// **'job posting extracted successfully!'**
  String get jobExtractionSuccess;

  /// No description provided for @noTextFound.
  ///
  /// In en, this message translates to:
  /// **'no text found in image'**
  String get noTextFound;

  /// No description provided for @noTextFoundInCV.
  ///
  /// In en, this message translates to:
  /// **'no text found in cv'**
  String get noTextFoundInCV;

  /// No description provided for @ocrReadingDocument.
  ///
  /// In en, this message translates to:
  /// **'scanning job posting'**
  String get ocrReadingDocument;

  /// No description provided for @ocrExtractingText.
  ///
  /// In en, this message translates to:
  /// **'extracting vacancy text'**
  String get ocrExtractingText;

  /// No description provided for @ocrReadingVacancy.
  ///
  /// In en, this message translates to:
  /// **'identifying role details'**
  String get ocrReadingVacancy;

  /// No description provided for @ocrOrganizingData.
  ///
  /// In en, this message translates to:
  /// **'auto-filling your form'**
  String get ocrOrganizingData;

  /// No description provided for @scanJobPosting.
  ///
  /// In en, this message translates to:
  /// **'scan job posting'**
  String get scanJobPosting;

  /// No description provided for @searchJob.
  ///
  /// In en, this message translates to:
  /// **'search for jobs...'**
  String get searchJob;

  /// No description provided for @cv.
  ///
  /// In en, this message translates to:
  /// **'cv'**
  String get cv;

  /// No description provided for @aiAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'ai analysis'**
  String get aiAnalysisTitle;

  /// No description provided for @aiTailoringOptions.
  ///
  /// In en, this message translates to:
  /// **'ai tailoring options'**
  String get aiTailoringOptions;

  /// No description provided for @aiTailoringOptionsDesc.
  ///
  /// In en, this message translates to:
  /// **'tune how the ai tailors your cv.'**
  String get aiTailoringOptionsDesc;

  /// No description provided for @aiHelpCreateCV.
  ///
  /// In en, this message translates to:
  /// **'ai will help create a cv perfectly tailored for this goal.'**
  String get aiHelpCreateCV;

  /// AI Tailoring loading screen rotating messages, in pipeline order. Working copy — final wording owned by product.
  ///
  /// In en, this message translates to:
  /// **'studying job requirements'**
  String get aiTailoringReadingRequirements;

  /// No description provided for @aiTailoringResearchingCompany.
  ///
  /// In en, this message translates to:
  /// **'researching the company'**
  String get aiTailoringResearchingCompany;

  /// No description provided for @aiTailoringStudyingJobdesk.
  ///
  /// In en, this message translates to:
  /// **'mapping role responsibilities'**
  String get aiTailoringStudyingJobdesk;

  /// No description provided for @aiTailoringCheckingCareerBank.
  ///
  /// In en, this message translates to:
  /// **'scanning career bank'**
  String get aiTailoringCheckingCareerBank;

  /// No description provided for @aiTailoringPickingRelevantHistory.
  ///
  /// In en, this message translates to:
  /// **'picking relevant experience'**
  String get aiTailoringPickingRelevantHistory;

  /// No description provided for @aiTailoringRewritingDescriptions.
  ///
  /// In en, this message translates to:
  /// **'rewriting impact bullets'**
  String get aiTailoringRewritingDescriptions;

  /// No description provided for @aiAnalysisScoreSentence.
  ///
  /// In en, this message translates to:
  /// **'matches {met} of {total} requirements'**
  String aiAnalysisScoreSentence(int met, int total);

  /// No description provided for @cvDataLabel.
  ///
  /// In en, this message translates to:
  /// **'cv data'**
  String get cvDataLabel;

  /// No description provided for @reviewRowsHint.
  ///
  /// In en, this message translates to:
  /// **'tap a section above to view & adjust its details'**
  String get reviewRowsHint;

  /// No description provided for @reviewForJob.
  ///
  /// In en, this message translates to:
  /// **'for the {jobTitle} role at {company}'**
  String reviewForJob(String jobTitle, String company);

  /// No description provided for @reviewForJobTitleOnly.
  ///
  /// In en, this message translates to:
  /// **'for the {jobTitle} role'**
  String reviewForJobTitleOnly(String jobTitle);

  /// No description provided for @usedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} used'**
  String usedCount(int count);

  /// No description provided for @fromBankCount.
  ///
  /// In en, this message translates to:
  /// **'{count} from career bank'**
  String fromBankCount(int count);

  /// No description provided for @sectionRowEmpty.
  ///
  /// In en, this message translates to:
  /// **'nothing here yet'**
  String get sectionRowEmpty;

  /// No description provided for @summaryRowEmpty.
  ///
  /// In en, this message translates to:
  /// **'no summary yet'**
  String get summaryRowEmpty;

  /// No description provided for @analysisSheetLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'analyzing your fit'**
  String get analysisSheetLoadingTitle;

  /// No description provided for @analysisSheetLoadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'matching your experience, education, and skills against this job\'s requirements'**
  String get analysisSheetLoadingSubtitle;

  /// No description provided for @analysisSheetLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'usually just a few seconds. you can continue to the review without waiting.'**
  String get analysisSheetLoadingHint;

  /// No description provided for @analysisSkip.
  ///
  /// In en, this message translates to:
  /// **'skip analysis'**
  String get analysisSkip;

  /// No description provided for @analysisAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'got it'**
  String get analysisAcknowledge;

  /// No description provided for @analysisCheckYoe.
  ///
  /// In en, this message translates to:
  /// **'experience'**
  String get analysisCheckYoe;

  /// No description provided for @analysisCheckSkills.
  ///
  /// In en, this message translates to:
  /// **'skills'**
  String get analysisCheckSkills;

  /// No description provided for @analysisCheckLocation.
  ///
  /// In en, this message translates to:
  /// **'location'**
  String get analysisCheckLocation;

  /// No description provided for @analysisCheckRelevance.
  ///
  /// In en, this message translates to:
  /// **'relevance'**
  String get analysisCheckRelevance;

  /// No description provided for @analysisCheckLevel.
  ///
  /// In en, this message translates to:
  /// **'level'**
  String get analysisCheckLevel;

  /// No description provided for @sectionSheetHintList.
  ///
  /// In en, this message translates to:
  /// **'tap to view & edit · hold to remove from the list'**
  String get sectionSheetHintList;

  /// No description provided for @contactSheetBankNote.
  ///
  /// In en, this message translates to:
  /// **'changes here are saved straight to your career bank.'**
  String get contactSheetBankNote;

  /// No description provided for @tambahTitle.
  ///
  /// In en, this message translates to:
  /// **'add'**
  String get tambahTitle;

  /// No description provided for @tambahFromBank.
  ///
  /// In en, this message translates to:
  /// **'from career bank'**
  String get tambahFromBank;

  /// No description provided for @tambahFromBankSubtitle.
  ///
  /// In en, this message translates to:
  /// **'pick from data already in your career bank'**
  String get tambahFromBankSubtitle;

  /// No description provided for @tambahCreateNew.
  ///
  /// In en, this message translates to:
  /// **'create new'**
  String get tambahCreateNew;

  /// No description provided for @tambahCreateNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'fill in manually, starting from scratch'**
  String get tambahCreateNewSubtitle;

  /// No description provided for @pickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'choose what to use in this cv'**
  String get pickerSubtitle;

  /// No description provided for @pickerOpenerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unused entry · tap to pick} other{{count} unused entries · tap to pick}}'**
  String pickerOpenerCount(int count);

  /// No description provided for @pickerAllUsed.
  ///
  /// In en, this message translates to:
  /// **'everything in your career bank is already used in this cv.'**
  String get pickerAllUsed;

  /// No description provided for @pickerEmptyBank.
  ///
  /// In en, this message translates to:
  /// **'your career bank has nothing here yet.'**
  String get pickerEmptyBank;

  /// No description provided for @removeFromCvTitle.
  ///
  /// In en, this message translates to:
  /// **'remove from this cv\'s list?'**
  String get removeFromCvTitle;

  /// No description provided for @removeFromCvAction.
  ///
  /// In en, this message translates to:
  /// **'remove'**
  String get removeFromCvAction;

  /// No description provided for @maxSkills.
  ///
  /// In en, this message translates to:
  /// **'max skills'**
  String get maxSkills;

  /// No description provided for @honestAiFeedback.
  ///
  /// In en, this message translates to:
  /// **'honest ai feedback'**
  String get honestAiFeedback;

  /// No description provided for @honestAiFeedbackDesc.
  ///
  /// In en, this message translates to:
  /// **'get strict & critical advice'**
  String get honestAiFeedbackDesc;

  /// No description provided for @conciseFormat.
  ///
  /// In en, this message translates to:
  /// **'concise format'**
  String get conciseFormat;

  /// No description provided for @conciseFormatDesc.
  ///
  /// In en, this message translates to:
  /// **'focus on brevity & impact'**
  String get conciseFormatDesc;

  /// No description provided for @cvOutputLanguage.
  ///
  /// In en, this message translates to:
  /// **'cv output language'**
  String get cvOutputLanguage;

  /// No description provided for @cvOutputLanguageDesc.
  ///
  /// In en, this message translates to:
  /// **'ai will write your cv content in this language'**
  String get cvOutputLanguageDesc;

  /// No description provided for @cvOutputLanguageAuto.
  ///
  /// In en, this message translates to:
  /// **'auto'**
  String get cvOutputLanguageAuto;

  /// No description provided for @atsStandard.
  ///
  /// In en, this message translates to:
  /// **'ats standard'**
  String get atsStandard;

  /// No description provided for @autoFillFromMaster.
  ///
  /// In en, this message translates to:
  /// **'data auto-filled from your master profile'**
  String get autoFillFromMaster;

  /// No description provided for @createCV.
  ///
  /// In en, this message translates to:
  /// **'create cv'**
  String get createCV;

  /// No description provided for @creativeDesign.
  ///
  /// In en, this message translates to:
  /// **'creative design'**
  String get creativeDesign;

  /// No description provided for @cvGeneratedSuccess.
  ///
  /// In en, this message translates to:
  /// **'cv generated successfully'**
  String get cvGeneratedSuccess;

  /// No description provided for @cvReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'your cv for {jobTitle} is ready!'**
  String cvReadyMessage(Object jobTitle);

  /// No description provided for @generateCVFirst.
  ///
  /// In en, this message translates to:
  /// **'generate your first cv to see it here'**
  String get generateCVFirst;

  /// No description provided for @draftsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'start creating a cv — your drafts will show up here.'**
  String get draftsEmptySubtitle;

  /// No description provided for @drafts.
  ///
  /// In en, this message translates to:
  /// **'drafts'**
  String get drafts;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'export pdf'**
  String get exportPdf;

  /// No description provided for @fetchingTemplates.
  ///
  /// In en, this message translates to:
  /// **'curating best templates'**
  String get fetchingTemplates;

  /// No description provided for @folderEmpty.
  ///
  /// In en, this message translates to:
  /// **'folder is empty'**
  String get folderEmpty;

  /// No description provided for @includeProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'include profile photo'**
  String get includeProfilePhoto;

  /// No description provided for @jobListScannerHint.
  ///
  /// In en, this message translates to:
  /// **'found a job here? take a screenshot and use our smart scanner to instantly auto-fill your cv!'**
  String get jobListScannerHint;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get locked;

  /// No description provided for @loadingTemplatesBadge.
  ///
  /// In en, this message translates to:
  /// **'loading templates'**
  String get loadingTemplatesBadge;

  /// No description provided for @myCVs.
  ///
  /// In en, this message translates to:
  /// **'my cvs'**
  String get myCVs;

  /// No description provided for @myDrafts.
  ///
  /// In en, this message translates to:
  /// **'my drafts'**
  String get myDrafts;

  /// No description provided for @navCareerBank.
  ///
  /// In en, this message translates to:
  /// **'career bank'**
  String get navCareerBank;

  /// No description provided for @noDrafts.
  ///
  /// In en, this message translates to:
  /// **'no drafts yet.'**
  String get noDrafts;

  /// No description provided for @noMatchingPdfs.
  ///
  /// In en, this message translates to:
  /// **'no pdfs match your search.'**
  String get noMatchingPdfs;

  /// No description provided for @searchGeneratedCvs.
  ///
  /// In en, this message translates to:
  /// **'search generated cvs...'**
  String get searchGeneratedCvs;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'premium'**
  String get premium;

  /// No description provided for @previewTemplate.
  ///
  /// In en, this message translates to:
  /// **'preview template'**
  String get previewTemplate;

  /// No description provided for @reviewData.
  ///
  /// In en, this message translates to:
  /// **'review data'**
  String get reviewData;

  /// No description provided for @reviewedByAI.
  ///
  /// In en, this message translates to:
  /// **'data & summary tailored by ai'**
  String get reviewedByAI;

  /// No description provided for @selectTemplate.
  ///
  /// In en, this message translates to:
  /// **'select template'**
  String get selectTemplate;

  /// No description provided for @templateLoadError.
  ///
  /// In en, this message translates to:
  /// **'error loading templates: {error}'**
  String templateLoadError(Object error);

  /// No description provided for @usingMasterPhoto.
  ///
  /// In en, this message translates to:
  /// **'using master profile photo'**
  String get usingMasterPhoto;

  /// No description provided for @viewDrafts.
  ///
  /// In en, this message translates to:
  /// **'view drafts'**
  String get viewDrafts;

  /// No description provided for @generateCvFree.
  ///
  /// In en, this message translates to:
  /// **'generate'**
  String get generateCvFree;

  /// No description provided for @cvExport.
  ///
  /// In en, this message translates to:
  /// **'cv export'**
  String get cvExport;

  /// No description provided for @freeExportsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} free exports left'**
  String freeExportsLeft(Object count);

  /// No description provided for @templateRequiresPhoto.
  ///
  /// In en, this message translates to:
  /// **'this template needs a photo'**
  String get templateRequiresPhoto;

  /// No description provided for @templateRequiresPhotoDesc.
  ///
  /// In en, this message translates to:
  /// **'you selected a style with a profile photo, but no photo has been uploaded yet.'**
  String get templateRequiresPhotoDesc;

  /// No description provided for @useStyleWithoutPhoto.
  ///
  /// In en, this message translates to:
  /// **'use style without photo'**
  String get useStyleWithoutPhoto;

  /// No description provided for @accountDeleteError.
  ///
  /// In en, this message translates to:
  /// **'failed to delete account: {error}'**
  String accountDeleteError(Object error);

  /// No description provided for @accountDeletedGoodbye.
  ///
  /// In en, this message translates to:
  /// **'account successfully deleted. goodbye!'**
  String get accountDeletedGoodbye;

  /// No description provided for @cleverUser.
  ///
  /// In en, this message translates to:
  /// **'clever user'**
  String get cleverUser;

  /// No description provided for @bugReport.
  ///
  /// In en, this message translates to:
  /// **'bug report'**
  String get bugReport;

  /// No description provided for @completeProfileFirst.
  ///
  /// In en, this message translates to:
  /// **'complete profile first for best results'**
  String get completeProfileFirst;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'confirm deletion'**
  String get confirmDelete;

  /// No description provided for @folderDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'are you sure you want to delete {count, plural, =1{1 draft} other{{count} drafts}} in \'{title}\'?'**
  String folderDeleteConfirm(int count, String title);

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'contact support'**
  String get contactSupport;

  /// No description provided for @noCompletedCVs.
  ///
  /// In en, this message translates to:
  /// **'no generated cvs yet'**
  String get noCompletedCVs;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'delete account?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'this action is irreversible. all your data, including generated cvs and active subscriptions, will be permanently deleted.'**
  String get deleteAccountWarning;

  /// No description provided for @editExperienceTitle.
  ///
  /// In en, this message translates to:
  /// **'edit experience'**
  String get editExperienceTitle;

  /// No description provided for @faqDataAnswer.
  ///
  /// In en, this message translates to:
  /// **'your data is stored locally (master profile). data sent to ai is processed briefly and not stored.'**
  String get faqDataAnswer;

  /// No description provided for @faqDataQuestion.
  ///
  /// In en, this message translates to:
  /// **'is my data safe?'**
  String get faqDataQuestion;

  /// No description provided for @faqEditAnswer.
  ///
  /// In en, this message translates to:
  /// **'go to the profile menu, edit the section you want, and hit save.'**
  String get faqEditAnswer;

  /// No description provided for @faqEditQuestion.
  ///
  /// In en, this message translates to:
  /// **'how to edit profile?'**
  String get faqEditQuestion;

  /// No description provided for @faqFreeAnswer.
  ///
  /// In en, this message translates to:
  /// **'yes, basic features are free. we might add premium features in the future.'**
  String get faqFreeAnswer;

  /// No description provided for @faqFreeQuestion.
  ///
  /// In en, this message translates to:
  /// **'is cv master free?'**
  String get faqFreeQuestion;

  /// No description provided for @faqPdfAnswer.
  ///
  /// In en, this message translates to:
  /// **'sure! after creating your cv, you can download/print pdf in the preview.'**
  String get faqPdfAnswer;

  /// No description provided for @faqPdfQuestion.
  ///
  /// In en, this message translates to:
  /// **'can i export to pdf?'**
  String get faqPdfQuestion;

  /// No description provided for @featureRequest.
  ///
  /// In en, this message translates to:
  /// **'feature request'**
  String get featureRequest;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'feedback'**
  String get feedback;

  /// No description provided for @feedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'share your experience or report an issue.'**
  String get feedbackSubtitle;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'message'**
  String get message;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'recent transactions'**
  String get recentTransactions;

  /// No description provided for @recentPdfsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'your recent cvs will appear here.'**
  String get recentPdfsEmptySubtitle;

  /// No description provided for @recentPdfsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'no recent cvs yet'**
  String get recentPdfsEmptyTitle;

  /// No description provided for @recentPdfsError.
  ///
  /// In en, this message translates to:
  /// **'couldn\'t load recent cvs.'**
  String get recentPdfsError;

  /// No description provided for @recentPdfsTitle.
  ///
  /// In en, this message translates to:
  /// **'recent pdfs'**
  String get recentPdfsTitle;

  /// No description provided for @relTimeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} days ago}}'**
  String relTimeDaysAgo(int count);

  /// No description provided for @relTimeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} hours ago}}'**
  String relTimeHoursAgo(int count);

  /// No description provided for @relTimeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get relTimeJustNow;

  /// No description provided for @relTimeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} min ago}}'**
  String relTimeMinutesAgo(int count);

  /// No description provided for @relTimeWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} weeks ago}}'**
  String relTimeWeeksAgo(int count);

  /// No description provided for @feedbackThanksMessage.
  ///
  /// In en, this message translates to:
  /// **'your feedback is valuable for cv master development.'**
  String get feedbackThanksMessage;

  /// No description provided for @frequentQuestions.
  ///
  /// In en, this message translates to:
  /// **'common questions'**
  String get frequentQuestions;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'help & support'**
  String get helpSupport;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'home'**
  String get home;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'hello, {userName}'**
  String homeGreeting(String userName);

  /// No description provided for @homeGreetingFallback.
  ///
  /// In en, this message translates to:
  /// **'hello'**
  String get homeGreetingFallback;

  /// No description provided for @howCanWeHelp.
  ///
  /// In en, this message translates to:
  /// **'how can we help you?'**
  String get howCanWeHelp;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'log out'**
  String get logOut;

  /// No description provided for @masterProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'master profile updated successfully'**
  String get masterProfileUpdated;

  /// No description provided for @noMatchingJobs.
  ///
  /// In en, this message translates to:
  /// **'no matching jobs found.'**
  String get noMatchingJobs;

  /// No description provided for @notifChipAll.
  ///
  /// In en, this message translates to:
  /// **'all'**
  String get notifChipAll;

  /// No description provided for @notifChipUnread.
  ///
  /// In en, this message translates to:
  /// **'unread'**
  String get notifChipUnread;

  /// No description provided for @notifEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'your latest notifications will appear here.'**
  String get notifEmptySubtitle;

  /// No description provided for @notifEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'no new notifications'**
  String get notifEmptyTitle;

  /// No description provided for @notifMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'mark all read'**
  String get notifMarkAllRead;

  /// No description provided for @notificationChannelCVDesc.
  ///
  /// In en, this message translates to:
  /// **'notifications for cv generation updates'**
  String get notificationChannelCVDesc;

  /// No description provided for @notificationChannelCVTitle.
  ///
  /// In en, this message translates to:
  /// **'cv generation'**
  String get notificationChannelCVTitle;

  /// No description provided for @notificationChannelGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'general app notifications'**
  String get notificationChannelGeneralDesc;

  /// No description provided for @notificationChannelGeneralTitle.
  ///
  /// In en, this message translates to:
  /// **'general alerts'**
  String get notificationChannelGeneralTitle;

  /// No description provided for @notificationNew.
  ///
  /// In en, this message translates to:
  /// **'new notification'**
  String get notificationNew;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'notifications'**
  String get notifications;

  /// No description provided for @photoSettings.
  ///
  /// In en, this message translates to:
  /// **'photo settings'**
  String get photoSettings;

  /// No description provided for @photoUpdateError.
  ///
  /// In en, this message translates to:
  /// **'error uploading photo: {error}'**
  String photoUpdateError(String error);

  /// No description provided for @photoUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'profile photo updated successfully!'**
  String get photoUpdateSuccess;

  /// No description provided for @profilePhotoExportTooltip.
  ///
  /// In en, this message translates to:
  /// **'this photo will be used for every pdf export that includes a photo.'**
  String get profilePhotoExportTooltip;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'privacy policy'**
  String get privacyPolicy;

  /// No description provided for @proBadge.
  ///
  /// In en, this message translates to:
  /// **'pro'**
  String get proBadge;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'profile'**
  String get profile;

  /// No description provided for @profileEditNameSaved.
  ///
  /// In en, this message translates to:
  /// **'name updated'**
  String get profileEditNameSaved;

  /// No description provided for @profileEditNameTitle.
  ///
  /// In en, this message translates to:
  /// **'edit name'**
  String get profileEditNameTitle;

  /// No description provided for @profileLanguageName.
  ///
  /// In en, this message translates to:
  /// **'english'**
  String get profileLanguageName;

  /// No description provided for @profilePasswordResetSent.
  ///
  /// In en, this message translates to:
  /// **'reset link sent to your email'**
  String get profilePasswordResetSent;

  /// No description provided for @profileRowFeedback.
  ///
  /// In en, this message translates to:
  /// **'feedback'**
  String get profileRowFeedback;

  /// No description provided for @profileRowHelpCenter.
  ///
  /// In en, this message translates to:
  /// **'help center'**
  String get profileRowHelpCenter;

  /// No description provided for @profileRowLanguage.
  ///
  /// In en, this message translates to:
  /// **'language'**
  String get profileRowLanguage;

  /// No description provided for @profileRowPassword.
  ///
  /// In en, this message translates to:
  /// **'password'**
  String get profileRowPassword;

  /// No description provided for @profileRowSubscription.
  ///
  /// In en, this message translates to:
  /// **'subscription'**
  String get profileRowSubscription;

  /// No description provided for @profileRowTermsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'privacy & terms'**
  String get profileRowTermsPrivacy;

  /// No description provided for @profileSectionHelp.
  ///
  /// In en, this message translates to:
  /// **'help'**
  String get profileSectionHelp;

  /// No description provided for @profileSectionOthers.
  ///
  /// In en, this message translates to:
  /// **'others'**
  String get profileSectionOthers;

  /// No description provided for @profileSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'preferences'**
  String get profileSectionPreferences;

  /// No description provided for @profileSectionSubscriptionAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'subscription & security'**
  String get profileSectionSubscriptionAndSecurity;

  /// No description provided for @profileSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'settings'**
  String get profileSettingsTitle;

  /// No description provided for @profileSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'profile saved! will be used for your next cv.'**
  String get profileSavedSuccess;

  /// No description provided for @saveChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Would you like to save them before leaving?'**
  String get saveChangesMessage;

  /// No description provided for @saveChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved Changes'**
  String get saveChangesTitle;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'save profile'**
  String get saveProfile;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'send feedback'**
  String get sendFeedback;

  /// No description provided for @suggestionsBugs.
  ///
  /// In en, this message translates to:
  /// **'suggestions & bugs'**
  String get suggestionsBugs;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'terms of service'**
  String get termsOfService;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'wallet'**
  String get wallet;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'no transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @walletEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'your transactions will show up here once you buy or use credits'**
  String get walletEmptySubtitle;

  /// No description provided for @failedToLoadTransactions.
  ///
  /// In en, this message translates to:
  /// **'failed to load transactions'**
  String get failedToLoadTransactions;

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'transaction history'**
  String get transactionHistory;

  /// No description provided for @reviewPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Loving your new CV?'**
  String get reviewPromptTitle;

  /// No description provided for @reviewPromptContent.
  ///
  /// In en, this message translates to:
  /// **'Your support keeps CleVer running. If you\'re happy, a quick review means the world to us!'**
  String get reviewPromptContent;

  /// No description provided for @reviewPromptPositive.
  ///
  /// In en, this message translates to:
  /// **'I love it!'**
  String get reviewPromptPositive;

  /// No description provided for @reviewPromptNegative.
  ///
  /// In en, this message translates to:
  /// **'Needs improvement'**
  String get reviewPromptNegative;

  /// No description provided for @tutorialJobOcrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Job Postings'**
  String get tutorialJobOcrTitle;

  /// No description provided for @tutorialJobOcrDesc.
  ///
  /// In en, this message translates to:
  /// **'Did you know you can screenshot a job posting? We\'ll extract the details for you instantly!'**
  String get tutorialJobOcrDesc;

  /// No description provided for @tutorialDraftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Drafts'**
  String get tutorialDraftsTitle;

  /// No description provided for @tutorialDraftsDesc.
  ///
  /// In en, this message translates to:
  /// **'You can edit your drafts here and export them with different designs anytime.'**
  String get tutorialDraftsDesc;

  /// No description provided for @tutorialProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Master Profile'**
  String get tutorialProfileTitle;

  /// No description provided for @tutorialProfileDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage your Master Profile here to keep your base CV data up to date.'**
  String get tutorialProfileDesc;

  /// No description provided for @tutorialNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tutorialNext;

  /// No description provided for @tutorialFinish.
  ///
  /// In en, this message translates to:
  /// **'Got it!'**
  String get tutorialFinish;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get active;

  /// No description provided for @activePass.
  ///
  /// In en, this message translates to:
  /// **'active pass'**
  String get activePass;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get free;

  /// No description provided for @membershipStatus.
  ///
  /// In en, this message translates to:
  /// **'membership status'**
  String get membershipStatus;

  /// No description provided for @subscriptionWarning.
  ///
  /// In en, this message translates to:
  /// **'you have an active job hunter pass. deleting your account will terminate your access immediately and cannot be refunded.'**
  String get subscriptionWarning;

  /// No description provided for @jobHunterPass.
  ///
  /// In en, this message translates to:
  /// **'job hunter pass'**
  String get jobHunterPass;

  /// No description provided for @getJobHunterPassNow.
  ///
  /// In en, this message translates to:
  /// **'subscribe'**
  String get getJobHunterPassNow;

  /// No description provided for @paywallHeadline.
  ///
  /// In en, this message translates to:
  /// **'Land Your Dream Job'**
  String get paywallHeadline;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best Value'**
  String get bestValue;

  /// No description provided for @downsellHeadline.
  ///
  /// In en, this message translates to:
  /// **'Just Need It Today?'**
  String get downsellHeadline;

  /// No description provided for @downsellCta.
  ///
  /// In en, this message translates to:
  /// **'Try It for 24 Hours'**
  String get downsellCta;

  /// No description provided for @downsellTrust.
  ///
  /// In en, this message translates to:
  /// **'No auto-renew · One-time pass'**
  String get downsellTrust;

  /// No description provided for @noThanks.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get noThanks;

  /// No description provided for @paywallSimpleBenefit.
  ///
  /// In en, this message translates to:
  /// **'access all features and templates unlimited. no ads'**
  String get paywallSimpleBenefit;

  /// No description provided for @product24hTitle.
  ///
  /// In en, this message translates to:
  /// **'24 Hour Pass'**
  String get product24hTitle;

  /// No description provided for @product24hDesc.
  ///
  /// In en, this message translates to:
  /// **'Full access for 24 hours'**
  String get product24hDesc;

  /// No description provided for @product3dTitle.
  ///
  /// In en, this message translates to:
  /// **'3 Day Pass'**
  String get product3dTitle;

  /// No description provided for @product3dDesc.
  ///
  /// In en, this message translates to:
  /// **'Full access for 3 days'**
  String get product3dDesc;

  /// No description provided for @productWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get productWeeklyTitle;

  /// No description provided for @productWeeklyDesc.
  ///
  /// In en, this message translates to:
  /// **'≈ {price}/day'**
  String productWeeklyDesc(String price);

  /// No description provided for @productMonthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get productMonthlyTitle;

  /// No description provided for @productMonthlyDesc.
  ///
  /// In en, this message translates to:
  /// **'≈ {price}/day'**
  String productMonthlyDesc(String price);

  /// No description provided for @productYearlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get productYearlyTitle;

  /// No description provided for @productYearlyDesc.
  ///
  /// In en, this message translates to:
  /// **'≈ {price}/day'**
  String productYearlyDesc(String price);

  /// No description provided for @productLifetimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Access'**
  String get productLifetimeTitle;

  /// No description provided for @productLifetimeDesc.
  ///
  /// In en, this message translates to:
  /// **'One-time payment · Forever'**
  String get productLifetimeDesc;

  /// No description provided for @passLifetime.
  ///
  /// In en, this message translates to:
  /// **'lifetime'**
  String get passLifetime;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'activate'**
  String get activate;

  /// No description provided for @subscriptionExpiryCount.
  ///
  /// In en, this message translates to:
  /// **'expires in {time}'**
  String subscriptionExpiryCount(String time);

  /// No description provided for @upgradeNow.
  ///
  /// In en, this message translates to:
  /// **'upgrade now'**
  String get upgradeNow;

  /// No description provided for @deviceLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Device limit reached. Free exports are limited to 2 per device.'**
  String get deviceLimitReached;

  /// No description provided for @lifetimeAccessActive.
  ///
  /// In en, this message translates to:
  /// **'You have Lifetime Access!'**
  String get lifetimeAccessActive;

  /// No description provided for @lifetimeAccessActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Enjoy unlimited CV generation and premium templates forever. No further actions needed.'**
  String get lifetimeAccessActiveDesc;

  /// No description provided for @upgradeToLifetime.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Lifetime'**
  String get upgradeToLifetime;

  /// No description provided for @upgradeToLifetimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Get unlimited access forever and stop recurring billing.'**
  String get upgradeToLifetimeDesc;

  /// No description provided for @cancelRecurringWarning.
  ///
  /// In en, this message translates to:
  /// **'You currently have an active subscription. Confirm now to instantly upgrade to Lifetime!'**
  String get cancelRecurringWarning;

  /// No description provided for @almostThere.
  ///
  /// In en, this message translates to:
  /// **'almost there...'**
  String get almostThere;

  /// No description provided for @analyzeProfileError.
  ///
  /// In en, this message translates to:
  /// **'failed to analyze profile: {error}'**
  String analyzeProfileError(Object error);

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'category'**
  String get category;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'created'**
  String get created;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'date:'**
  String get dateLabel;

  /// No description provided for @errorDetailsCopied.
  ///
  /// In en, this message translates to:
  /// **'error details copied to clipboard'**
  String get errorDetailsCopied;

  /// No description provided for @fillDescriptionFirst.
  ///
  /// In en, this message translates to:
  /// **'please fill in the description first to use ai rewrite!'**
  String get fillDescriptionFirst;

  /// No description provided for @fillJobTitle.
  ///
  /// In en, this message translates to:
  /// **'fill job title first!'**
  String get fillJobTitle;

  /// No description provided for @fillNameError.
  ///
  /// In en, this message translates to:
  /// **'please fill in your full name first.'**
  String get fillNameError;

  /// No description provided for @generated.
  ///
  /// In en, this message translates to:
  /// **'generated'**
  String get generated;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'get started'**
  String get getStarted;

  /// No description provided for @jobDetailHint.
  ///
  /// In en, this message translates to:
  /// **'paste job description, requirements, or qualifications here...'**
  String get jobDetailHint;

  /// No description provided for @jobDetailLabel.
  ///
  /// In en, this message translates to:
  /// **'detail / qualification (optional)'**
  String get jobDetailLabel;

  /// No description provided for @messageDetail.
  ///
  /// In en, this message translates to:
  /// **'message / detail'**
  String get messageDetail;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'all'**
  String get allFilter;

  /// No description provided for @question.
  ///
  /// In en, this message translates to:
  /// **'question'**
  String get question;

  /// No description provided for @rewrite.
  ///
  /// In en, this message translates to:
  /// **'rewrite'**
  String get rewrite;

  /// No description provided for @rewriteAI.
  ///
  /// In en, this message translates to:
  /// **'rewrite ai'**
  String get rewriteAI;

  /// No description provided for @rewriteFailed.
  ///
  /// In en, this message translates to:
  /// **'rewrite failed: {error}'**
  String rewriteFailed(String error);

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'sending...'**
  String get sending;

  /// No description provided for @skillHint.
  ///
  /// In en, this message translates to:
  /// **'ex: flutter, leadership'**
  String get skillHint;

  /// No description provided for @technicalDetails.
  ///
  /// In en, this message translates to:
  /// **'technical details'**
  String get technicalDetails;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'thank you!'**
  String get thankYou;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'listening...'**
  String get voiceListening;

  /// No description provided for @voiceProcessing.
  ///
  /// In en, this message translates to:
  /// **'processing...'**
  String get voiceProcessing;

  /// No description provided for @voiceParseError.
  ///
  /// In en, this message translates to:
  /// **'couldn\'t process your voice input. please try again.'**
  String get voiceParseError;

  /// No description provided for @voiceUseSuara.
  ///
  /// In en, this message translates to:
  /// **'Use voice'**
  String get voiceUseSuara;

  /// No description provided for @voiceAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'analyzing...'**
  String get voiceAnalyzing;

  /// No description provided for @voiceAlmostDone.
  ///
  /// In en, this message translates to:
  /// **'almost done...'**
  String get voiceAlmostDone;

  /// No description provided for @voiceSpeechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition unavailable'**
  String get voiceSpeechUnavailable;

  /// No description provided for @legalVersionLine.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0  ·  Effective November 1, 2026'**
  String get legalVersionLine;

  /// No description provided for @legalPrivacyDocName.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyDocName;

  /// No description provided for @legalTermsDocName.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get legalTermsDocName;

  /// No description provided for @legalPrivacy01Label.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get legalPrivacy01Label;

  /// No description provided for @legalPrivacy01Title.
  ///
  /// In en, this message translates to:
  /// **'The 30-second summary'**
  String get legalPrivacy01Title;

  /// No description provided for @legalPrivacy01SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'The 30-second summary'**
  String get legalPrivacy01SlideTitle;

  /// No description provided for @legalPrivacy01Summary.
  ///
  /// In en, this message translates to:
  /// **'CleverCV uses your data to build your CV. We don’t sell it and never send your CV to any recruiter.'**
  String get legalPrivacy01Summary;

  /// No description provided for @legalPrivacy01Body1.
  ///
  /// In en, this message translates to:
  /// **'CleverCV helps you write and tailor your CV with AI. To do that, we need to know who you are, what your experience is, and what kind of CV you want.'**
  String get legalPrivacy01Body1;

  /// No description provided for @legalPrivacy01Body2.
  ///
  /// In en, this message translates to:
  /// **'What we do: use that data to create, store, and export your CV; process payments; keep the service safe; and understand which parts need improvement.'**
  String get legalPrivacy01Body2;

  /// No description provided for @legalPrivacy01Body3.
  ///
  /// In en, this message translates to:
  /// **'What we don’t do: we don’t sell your personal data, don’t use your CV content to train public AI models, and don’t send your CV to any company or recruiter. You decide when and where your CV is sent.'**
  String get legalPrivacy01Body3;

  /// No description provided for @legalPrivacy01Body4.
  ///
  /// In en, this message translates to:
  /// **'We process data under Law No. 27 of 2022 on Personal Data Protection (“UU PDP”), and we are preparing our practices to align with Government Regulation No. 33 of 2026, effective January 16, 2027.'**
  String get legalPrivacy01Body4;

  /// No description provided for @legalPrivacy02Label.
  ///
  /// In en, this message translates to:
  /// **'Data control'**
  String get legalPrivacy02Label;

  /// No description provided for @legalPrivacy02Title.
  ///
  /// In en, this message translates to:
  /// **'Who controls your data'**
  String get legalPrivacy02Title;

  /// No description provided for @legalPrivacy02SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Who holds your data'**
  String get legalPrivacy02SlideTitle;

  /// No description provided for @legalPrivacy02Summary.
  ///
  /// In en, this message translates to:
  /// **'Clever Labs is the Personal Data Controller under the PDP Law. All privacy requests go through cvfast-contact@gmail.com.'**
  String get legalPrivacy02Summary;

  /// No description provided for @legalPrivacy02Body1.
  ///
  /// In en, this message translates to:
  /// **'CleverCV is operated by Clever Labs (“we”). Under the PDP Law we act as the Personal Data Controller: the party that decides the purposes and means of processing.'**
  String get legalPrivacy02Body1;

  /// No description provided for @legalPrivacy02Body2.
  ///
  /// In en, this message translates to:
  /// **'Contact for all privacy matters:\nEmail: cvfast-contact@gmail.com\nSuggested email subject: “CleverCV Privacy — [type of request]”'**
  String get legalPrivacy02Body2;

  /// No description provided for @legalPrivacy02Body3.
  ///
  /// In en, this message translates to:
  /// **'Rights requests, questions, and incident reports are handled by our privacy team through that address. We don’t charge for reasonable requests.'**
  String get legalPrivacy02Body3;

  /// No description provided for @legalPrivacy02Body4.
  ///
  /// In en, this message translates to:
  /// **'A limit you should know: at the time this document was published, Clever Labs had not yet listed its business address and electronic system operator registration number on this page. We flag it as something to complete before production release rather than inventing it here.'**
  String get legalPrivacy02Body4;

  /// No description provided for @legalPrivacy03Label.
  ///
  /// In en, this message translates to:
  /// **'Data we collect'**
  String get legalPrivacy03Label;

  /// No description provided for @legalPrivacy03Title.
  ///
  /// In en, this message translates to:
  /// **'What data we collect'**
  String get legalPrivacy03Title;

  /// No description provided for @legalPrivacy03SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'What data we take'**
  String get legalPrivacy03SlideTitle;

  /// No description provided for @legalPrivacy03Summary.
  ///
  /// In en, this message translates to:
  /// **'Account identity, CV profile, transcripts, CV content, and device data. We don’t take contacts, SMS, or precise GPS location.'**
  String get legalPrivacy03Summary;

  /// No description provided for @legalPrivacy03Head1.
  ///
  /// In en, this message translates to:
  /// **'3.1  Data you give us directly'**
  String get legalPrivacy03Head1;

  /// No description provided for @legalPrivacy03List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Account identity'**
  String get legalPrivacy03List1Item1;

  /// No description provided for @legalPrivacy03List1Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'name, email address, phone number (if you fill it in), and profile photo.'**
  String get legalPrivacy03List1Item1Detail;

  /// No description provided for @legalPrivacy03List1Item2.
  ///
  /// In en, this message translates to:
  /// **'CV profile data'**
  String get legalPrivacy03List1Item2;

  /// No description provided for @legalPrivacy03List1Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'date of birth, gender, address/city, self summary, work experience, education, certifications, skills, languages, and achievements.'**
  String get legalPrivacy03List1Item2Detail;

  /// No description provided for @legalPrivacy03List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Academic data'**
  String get legalPrivacy03List1Item3;

  /// No description provided for @legalPrivacy03List1Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'GPA, course grades, and transcripts or Study Result Cards (KHS) you upload.'**
  String get legalPrivacy03List1Item3Detail;

  /// No description provided for @legalPrivacy03List1Item4.
  ///
  /// In en, this message translates to:
  /// **'CV and job content'**
  String get legalPrivacy03List1Item4;

  /// No description provided for @legalPrivacy03List1Item4Detail.
  ///
  /// In en, this message translates to:
  /// **'the CV text you write or import, the job description you paste, and AI-generated results.'**
  String get legalPrivacy03List1Item4Detail;

  /// No description provided for @legalPrivacy03List1Item5.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get legalPrivacy03List1Item5;

  /// No description provided for @legalPrivacy03List1Item5Detail.
  ///
  /// In en, this message translates to:
  /// **'the type of input, contact address, and message content you send.'**
  String get legalPrivacy03List1Item5Detail;

  /// No description provided for @legalPrivacy03List1Item6.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get legalPrivacy03List1Item6;

  /// No description provided for @legalPrivacy03List1Item6Detail.
  ///
  /// In en, this message translates to:
  /// **'temporary audio while you use the dictate feature. Audio is processed into text and is not stored as a recording.'**
  String get legalPrivacy03List1Item6Detail;

  /// No description provided for @legalPrivacy03Head2.
  ///
  /// In en, this message translates to:
  /// **'3.2  Data created while you use the app'**
  String get legalPrivacy03Head2;

  /// No description provided for @legalPrivacy03List2Item1.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get legalPrivacy03List2Item1;

  /// No description provided for @legalPrivacy03List2Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'the app-generated device identifier (not IMEI or serial number), device model, OS version, and app version.'**
  String get legalPrivacy03List2Item1Detail;

  /// No description provided for @legalPrivacy03List2Item2.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get legalPrivacy03List2Item2;

  /// No description provided for @legalPrivacy03List2Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'screens opened, onboarding steps viewed, interactions with subscription offers, and CV exports.'**
  String get legalPrivacy03List2Item2Detail;

  /// No description provided for @legalPrivacy03List2Item3.
  ///
  /// In en, this message translates to:
  /// **'Approximate location'**
  String get legalPrivacy03List2Item3;

  /// No description provided for @legalPrivacy03List2Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'city and country estimated from your IP address. We don’t request precise (GPS) location permission.'**
  String get legalPrivacy03List2Item3Detail;

  /// No description provided for @legalPrivacy03List2Item4.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get legalPrivacy03List2Item4;

  /// No description provided for @legalPrivacy03List2Item4Detail.
  ///
  /// In en, this message translates to:
  /// **'the device token used to deliver notifications.'**
  String get legalPrivacy03List2Item4Detail;

  /// No description provided for @legalPrivacy03List2Item5.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get legalPrivacy03List2Item5;

  /// No description provided for @legalPrivacy03List2Item5Detail.
  ///
  /// In en, this message translates to:
  /// **'products purchased, subscription status, and transaction history. Card numbers and full payment data never reach us; payments are processed by Google Play or the App Store.'**
  String get legalPrivacy03List2Item5Detail;

  /// No description provided for @legalPrivacy03Head3.
  ///
  /// In en, this message translates to:
  /// **'3.3  Data we receive from others'**
  String get legalPrivacy03Head3;

  /// No description provided for @legalPrivacy03List3Item1.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get legalPrivacy03List3Item1;

  /// No description provided for @legalPrivacy03List3Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'email address, name, profile photo, and account identifier when you sign in with Google.'**
  String get legalPrivacy03List3Item1Detail;

  /// No description provided for @legalPrivacy03List3Item2.
  ///
  /// In en, this message translates to:
  /// **'Google Play / App Store'**
  String get legalPrivacy03List3Item2;

  /// No description provided for @legalPrivacy03List3Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'purchase confirmations and refund status.'**
  String get legalPrivacy03List3Item2Detail;

  /// No description provided for @legalPrivacy03List3Item3.
  ///
  /// In en, this message translates to:
  /// **'RevenueCat'**
  String get legalPrivacy03List3Item3;

  /// No description provided for @legalPrivacy03List3Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'subscription entitlement status synced from the app store.'**
  String get legalPrivacy03List3Item3Detail;

  /// No description provided for @legalPrivacy03Head4.
  ///
  /// In en, this message translates to:
  /// **'3.4  Data we don’t take'**
  String get legalPrivacy03Head4;

  /// No description provided for @legalPrivacy03Body1.
  ///
  /// In en, this message translates to:
  /// **'We don’t access contacts, SMS, calendar, call history, files on your device other than the ones you pick yourself, or precise GPS location. The microphone is only active while you hold the dictate button.'**
  String get legalPrivacy03Body1;

  /// No description provided for @legalPrivacy04Label.
  ///
  /// In en, this message translates to:
  /// **'Legal basis'**
  String get legalPrivacy04Label;

  /// No description provided for @legalPrivacy04Title.
  ///
  /// In en, this message translates to:
  /// **'Why we process your data'**
  String get legalPrivacy04Title;

  /// No description provided for @legalPrivacy04SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Why we process it'**
  String get legalPrivacy04SlideTitle;

  /// No description provided for @legalPrivacy04Summary.
  ///
  /// In en, this message translates to:
  /// **'Every processing has a legal basis: contract, consent, legal obligation, and legitimate interest. Sensitive data needs your consent.'**
  String get legalPrivacy04Summary;

  /// No description provided for @legalPrivacy04Body1.
  ///
  /// In en, this message translates to:
  /// **'Every processing has a legal basis under Article 20 of the PDP Law. In short:'**
  String get legalPrivacy04Body1;

  /// No description provided for @legalPrivacy04List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Creating an account and providing the CV service'**
  String get legalPrivacy04List1Item1;

  /// No description provided for @legalPrivacy04List1Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'Legal basis: contract performance.'**
  String get legalPrivacy04List1Item1Detail;

  /// No description provided for @legalPrivacy04List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Storing drafts and CV history'**
  String get legalPrivacy04List1Item2;

  /// No description provided for @legalPrivacy04List1Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'Legal basis: contract performance.'**
  String get legalPrivacy04List1Item2Detail;

  /// No description provided for @legalPrivacy04List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Generating and editing CVs with AI'**
  String get legalPrivacy04List1Item3;

  /// No description provided for @legalPrivacy04List1Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'Legal basis: contract performance, and consent for specific personal data.'**
  String get legalPrivacy04List1Item3Detail;

  /// No description provided for @legalPrivacy04List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Processing payments and tax obligations'**
  String get legalPrivacy04List1Item4;

  /// No description provided for @legalPrivacy04List1Item4Detail.
  ///
  /// In en, this message translates to:
  /// **'Legal basis: contract performance and legal obligation.'**
  String get legalPrivacy04List1Item4Detail;

  /// No description provided for @legalPrivacy04List1Item5.
  ///
  /// In en, this message translates to:
  /// **'Keeping the service secure, detecting abuse, fixing errors'**
  String get legalPrivacy04List1Item5;

  /// No description provided for @legalPrivacy04List1Item5Detail.
  ///
  /// In en, this message translates to:
  /// **'Legal basis: legitimate interest.'**
  String get legalPrivacy04List1Item5Detail;

  /// No description provided for @legalPrivacy04List1Item6.
  ///
  /// In en, this message translates to:
  /// **'Product analytics to improve the app'**
  String get legalPrivacy04List1Item6;

  /// No description provided for @legalPrivacy04List1Item6Detail.
  ///
  /// In en, this message translates to:
  /// **'Legal basis: legitimate interest, with the right to object.'**
  String get legalPrivacy04List1Item6Detail;

  /// No description provided for @legalPrivacy04List1Item7.
  ///
  /// In en, this message translates to:
  /// **'Reward ads'**
  String get legalPrivacy04List1Item7;

  /// No description provided for @legalPrivacy04List1Item7Detail.
  ///
  /// In en, this message translates to:
  /// **'Legal basis: consent.'**
  String get legalPrivacy04List1Item7Detail;

  /// No description provided for @legalPrivacy04List1Item8.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get legalPrivacy04List1Item8;

  /// No description provided for @legalPrivacy04List1Item8Detail.
  ///
  /// In en, this message translates to:
  /// **'Legal basis: consent, can be turned off anytime.'**
  String get legalPrivacy04List1Item8Detail;

  /// No description provided for @legalPrivacy04List1Item9.
  ///
  /// In en, this message translates to:
  /// **'Responding to lawful requests'**
  String get legalPrivacy04List1Item9;

  /// No description provided for @legalPrivacy04List1Item9Detail.
  ///
  /// In en, this message translates to:
  /// **'Legal basis: legal obligation.'**
  String get legalPrivacy04List1Item9Detail;

  /// No description provided for @legalPrivacy04Body2.
  ///
  /// In en, this message translates to:
  /// **'Specific personal data. Date of birth, gender, photos, academic grades, and career history may qualify as specific personal data under the PDP Law. For such data we rely on the consent you give when filling in forms, and you can withdraw it anytime. Withdrawing consent doesn’t undo processing already carried out, but we will stop processing that data for the purposes you rejected.'**
  String get legalPrivacy04Body2;

  /// No description provided for @legalPrivacy04Body3.
  ///
  /// In en, this message translates to:
  /// **'Rejecting or withdrawing consent. If you refuse processing that is required for the service, some features can’t be used — for example we can’t build a CV without your experience data. We’ll explain the consequences when you ask.'**
  String get legalPrivacy04Body3;

  /// No description provided for @legalPrivacy05Label.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get legalPrivacy05Label;

  /// No description provided for @legalPrivacy05Title.
  ///
  /// In en, this message translates to:
  /// **'AI, and what happens to your writing'**
  String get legalPrivacy05Title;

  /// No description provided for @legalPrivacy05SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Your writing and AI'**
  String get legalPrivacy05SlideTitle;

  /// No description provided for @legalPrivacy05Summary.
  ///
  /// In en, this message translates to:
  /// **'Vertex AI writes and edits your CV. Google Cloud doesn’t use your data to train public models, but AI mistakes are still possible.'**
  String get legalPrivacy05Summary;

  /// No description provided for @legalPrivacy05Body1.
  ///
  /// In en, this message translates to:
  /// **'We use Vertex AI from Google Cloud (Gemini models) to build CVs, tailor CVs to job openings, and extract information from CVs or KHS.'**
  String get legalPrivacy05Body1;

  /// No description provided for @legalPrivacy05List1Item1.
  ///
  /// In en, this message translates to:
  /// **'What is sent to the model'**
  String get legalPrivacy05List1Item1;

  /// No description provided for @legalPrivacy05List1Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'the profile data relevant to the request, including name, email address, phone number, date of birth, gender, profile photo link, education and work history, CV text, and the job description.'**
  String get legalPrivacy05List1Item1Detail;

  /// No description provided for @legalPrivacy05List1Item2.
  ///
  /// In en, this message translates to:
  /// **'The consequence'**
  String get legalPrivacy05List1Item2;

  /// No description provided for @legalPrivacy05List1Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'specific personal data can be included. We don’t yet automatically split out name and contact details before sending a request to the model. We state this openly because you have the right to know, not because we consider it ideal.'**
  String get legalPrivacy05List1Item2Detail;

  /// No description provided for @legalPrivacy05List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Model training'**
  String get legalPrivacy05List1Item3;

  /// No description provided for @legalPrivacy05List1Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'under Google Cloud’s Vertex AI terms, the content we send isn’t used to train public AI models.'**
  String get legalPrivacy05List1Item3Detail;

  /// No description provided for @legalPrivacy05List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Google Search'**
  String get legalPrivacy05List1Item4;

  /// No description provided for @legalPrivacy05List1Item4Detail.
  ///
  /// In en, this message translates to:
  /// **'some requests use Google Search to fetch job context. Queries derived from your request may be sent to Google Search and logged for up to 3 days. We can’t turn this off per request.'**
  String get legalPrivacy05List1Item4Detail;

  /// No description provided for @legalPrivacy05List1Item5.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get legalPrivacy05List1Item5;

  /// No description provided for @legalPrivacy05List1Item5Detail.
  ///
  /// In en, this message translates to:
  /// **'AI results are stored temporarily for at most 24 hours so repeated requests aren’t reprocessed from scratch.'**
  String get legalPrivacy05List1Item5Detail;

  /// No description provided for @legalPrivacy05List1Item6.
  ///
  /// In en, this message translates to:
  /// **'Automated decisions'**
  String get legalPrivacy05List1Item6;

  /// No description provided for @legalPrivacy05List1Item6Detail.
  ///
  /// In en, this message translates to:
  /// **'we don’t use AI results to make automated decisions with legal or significant impact on you, such as rejecting job applications. All AI output is advice you must review.'**
  String get legalPrivacy05List1Item6Detail;

  /// No description provided for @legalPrivacy05List1Item7.
  ///
  /// In en, this message translates to:
  /// **'AI errors'**
  String get legalPrivacy05List1Item7;

  /// No description provided for @legalPrivacy05List1Item7Detail.
  ///
  /// In en, this message translates to:
  /// **'language models can produce incorrect information, including invented experience or numbers. You are responsible for checking your CV before sending it to recruiters.'**
  String get legalPrivacy05List1Item7Detail;

  /// No description provided for @legalPrivacy06Label.
  ///
  /// In en, this message translates to:
  /// **'Third parties'**
  String get legalPrivacy06Label;

  /// No description provided for @legalPrivacy06Title.
  ///
  /// In en, this message translates to:
  /// **'Who else processes your data'**
  String get legalPrivacy06Title;

  /// No description provided for @legalPrivacy06SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Who else processes it'**
  String get legalPrivacy06SlideTitle;

  /// No description provided for @legalPrivacy06Summary.
  ///
  /// In en, this message translates to:
  /// **'Firebase, Vertex AI, PostHog, RevenueCat, AdMob, and ipapi.co process data on our instructions, not for their own purposes.'**
  String get legalPrivacy06Summary;

  /// No description provided for @legalPrivacy06Body1.
  ///
  /// In en, this message translates to:
  /// **'We use service providers that process data on our behalf (processors). They may only process data per our instructions and may not use it for their own purposes.'**
  String get legalPrivacy06Body1;

  /// No description provided for @legalPrivacy06List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Google Firebase (Authentication, Firestore, Cloud Storage, Cloud Messaging)'**
  String get legalPrivacy06List1Item1;

  /// No description provided for @legalPrivacy06List1Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: accounts, database, CV files, notifications.\nMain data: identity, profile, CV, device token.'**
  String get legalPrivacy06List1Item1Detail;

  /// No description provided for @legalPrivacy06List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Google Cloud Vertex AI'**
  String get legalPrivacy06List1Item2;

  /// No description provided for @legalPrivacy06List1Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: CV creation and editing.\nMain data: profile, CV text, job description.'**
  String get legalPrivacy06List1Item2Detail;

  /// No description provided for @legalPrivacy06List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Google Cloud Storage'**
  String get legalPrivacy06List1Item3;

  /// No description provided for @legalPrivacy06List1Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: storing profile photos and CV files.\nMain data: photos, PDF files.'**
  String get legalPrivacy06List1Item3Detail;

  /// No description provided for @legalPrivacy06List1Item4.
  ///
  /// In en, this message translates to:
  /// **'PostHog'**
  String get legalPrivacy06List1Item4;

  /// No description provided for @legalPrivacy06List1Item4Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: usage analytics.\nMain data: screen events, device, job titles searched.'**
  String get legalPrivacy06List1Item4Detail;

  /// No description provided for @legalPrivacy06List1Item5.
  ///
  /// In en, this message translates to:
  /// **'RevenueCat'**
  String get legalPrivacy06List1Item5;

  /// No description provided for @legalPrivacy06List1Item5Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: managing subscription status.\nMain data: user identifier, product, purchase status.'**
  String get legalPrivacy06List1Item5Detail;

  /// No description provided for @legalPrivacy06List1Item6.
  ///
  /// In en, this message translates to:
  /// **'Google AdMob'**
  String get legalPrivacy06List1Item6;

  /// No description provided for @legalPrivacy06List1Item6Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: rewarded ads in the free version.\nMain data: advertising ID, ad interactions.'**
  String get legalPrivacy06List1Item6Detail;

  /// No description provided for @legalPrivacy06List1Item7.
  ///
  /// In en, this message translates to:
  /// **'Google ML Kit'**
  String get legalPrivacy06List1Item7;

  /// No description provided for @legalPrivacy06List1Item7Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: reading text from CV/KHS images.\nMain data: images processed on-device, not sent to Google.'**
  String get legalPrivacy06List1Item7Detail;

  /// No description provided for @legalPrivacy06List1Item8.
  ///
  /// In en, this message translates to:
  /// **'ipapi.co (Kloudend, Inc.)'**
  String get legalPrivacy06List1Item8;

  /// No description provided for @legalPrivacy06List1Item8Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: estimating city/country from IP.\nMain data: IP address.'**
  String get legalPrivacy06List1Item8Detail;

  /// No description provided for @legalPrivacy06List1Item9.
  ///
  /// In en, this message translates to:
  /// **'Google Sheets'**
  String get legalPrivacy06List1Item9;

  /// No description provided for @legalPrivacy06List1Item9Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: receiving feedback you send.\nMain data: input type, contact, message content.'**
  String get legalPrivacy06List1Item9Detail;

  /// No description provided for @legalPrivacy06List1Item10.
  ///
  /// In en, this message translates to:
  /// **'System speech recognition (Google/Apple)'**
  String get legalPrivacy06List1Item10;

  /// No description provided for @legalPrivacy06List1Item10Detail.
  ///
  /// In en, this message translates to:
  /// **'Purpose: turning speech into text.\nMain data: temporary audio.'**
  String get legalPrivacy06List1Item10Detail;

  /// No description provided for @legalPrivacy06Body2.
  ///
  /// In en, this message translates to:
  /// **'What we don’t do: we don’t sell personal data, don’t share CV content with recruiter networks, and don’t let ad providers read your CV content.'**
  String get legalPrivacy06Body2;

  /// No description provided for @legalPrivacy06Body3.
  ///
  /// In en, this message translates to:
  /// **'Third-party links. The app may open links to other sites, such as job boards or app store policies. Those sites have their own privacy policies that we don’t control.'**
  String get legalPrivacy06Body3;

  /// No description provided for @legalPrivacy07Label.
  ///
  /// In en, this message translates to:
  /// **'International transfers'**
  String get legalPrivacy07Label;

  /// No description provided for @legalPrivacy07Title.
  ///
  /// In en, this message translates to:
  /// **'Data leaving Indonesia'**
  String get legalPrivacy07Title;

  /// No description provided for @legalPrivacy07SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Data leaving Indonesia'**
  String get legalPrivacy07SlideTitle;

  /// No description provided for @legalPrivacy07Summary.
  ///
  /// In en, this message translates to:
  /// **'Data is stored in the United States and other regions. Transfers follow Article 56 of the PDP Law, with standard contractual clauses for the EEA and UK.'**
  String get legalPrivacy07Summary;

  /// No description provided for @legalPrivacy07Body1.
  ///
  /// In en, this message translates to:
  /// **'Most data is stored and processed in the United States and other regions where Google Cloud, PostHog, RevenueCat, and AdMob operate.'**
  String get legalPrivacy07Body1;

  /// No description provided for @legalPrivacy07Body2.
  ///
  /// In en, this message translates to:
  /// **'The transfer basis follows Article 56 of the PDP Law: we ensure recipients are bound by data processing agreements providing an equivalent level of protection, including EU Standard Contractual Clauses (SCC) for users in the EEA and UK.'**
  String get legalPrivacy07Body2;

  /// No description provided for @legalPrivacy07Body3.
  ///
  /// In en, this message translates to:
  /// **'The honest risk: other countries’ laws can demand access to data. We pick providers that reject requests without a lawful basis and publish transparency reports, but we can’t promise such requests will never happen.'**
  String get legalPrivacy07Body3;

  /// No description provided for @legalPrivacy07Body4.
  ///
  /// In en, this message translates to:
  /// **'You can ask for more information about transfer safeguards through the privacy contact.'**
  String get legalPrivacy07Body4;

  /// No description provided for @legalPrivacy08Label.
  ///
  /// In en, this message translates to:
  /// **'Retention'**
  String get legalPrivacy08Label;

  /// No description provided for @legalPrivacy08Title.
  ///
  /// In en, this message translates to:
  /// **'How long we keep it'**
  String get legalPrivacy08Title;

  /// No description provided for @legalPrivacy08SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'How long we keep it'**
  String get legalPrivacy08SlideTitle;

  /// No description provided for @legalPrivacy08Summary.
  ///
  /// In en, this message translates to:
  /// **'AI cache at most 24 hours, server logs 30 days, analytics 12 months. After that data is deleted or destroyed.'**
  String get legalPrivacy08Summary;

  /// No description provided for @legalPrivacy08List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Account and profile'**
  String get legalPrivacy08List1Item1;

  /// No description provided for @legalPrivacy08List1Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'While the account is active, deleted when the account is deleted.'**
  String get legalPrivacy08List1Item1Detail;

  /// No description provided for @legalPrivacy08List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Saved CVs and server drafts'**
  String get legalPrivacy08List1Item2;

  /// No description provided for @legalPrivacy08List1Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'Until you delete them yourself or the account is deleted.'**
  String get legalPrivacy08List1Item2Detail;

  /// No description provided for @legalPrivacy08List1Item3.
  ///
  /// In en, this message translates to:
  /// **'CV files and photos in object storage'**
  String get legalPrivacy08List1Item3;

  /// No description provided for @legalPrivacy08List1Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'Until you delete them yourself or the account is deleted.'**
  String get legalPrivacy08List1Item3Detail;

  /// No description provided for @legalPrivacy08List1Item4.
  ///
  /// In en, this message translates to:
  /// **'AI result cache'**
  String get legalPrivacy08List1Item4;

  /// No description provided for @legalPrivacy08List1Item4Detail.
  ///
  /// In en, this message translates to:
  /// **'At most 24 hours.'**
  String get legalPrivacy08List1Item4Detail;

  /// No description provided for @legalPrivacy08List1Item5.
  ///
  /// In en, this message translates to:
  /// **'Processing status notes'**
  String get legalPrivacy08List1Item5;

  /// No description provided for @legalPrivacy08List1Item5Detail.
  ///
  /// In en, this message translates to:
  /// **'At most 30 days.'**
  String get legalPrivacy08List1Item5Detail;

  /// No description provided for @legalPrivacy08List1Item6.
  ///
  /// In en, this message translates to:
  /// **'Server logs'**
  String get legalPrivacy08List1Item6;

  /// No description provided for @legalPrivacy08List1Item6Detail.
  ///
  /// In en, this message translates to:
  /// **'At most 30 days.'**
  String get legalPrivacy08List1Item6Detail;

  /// No description provided for @legalPrivacy08List1Item7.
  ///
  /// In en, this message translates to:
  /// **'Analytics data'**
  String get legalPrivacy08List1Item7;

  /// No description provided for @legalPrivacy08List1Item7Detail.
  ///
  /// In en, this message translates to:
  /// **'At most 12 months.'**
  String get legalPrivacy08List1Item7Detail;

  /// No description provided for @legalPrivacy08List1Item8.
  ///
  /// In en, this message translates to:
  /// **'Feedback you send'**
  String get legalPrivacy08List1Item8;

  /// No description provided for @legalPrivacy08List1Item8Detail.
  ///
  /// In en, this message translates to:
  /// **'At most 24 months.'**
  String get legalPrivacy08List1Item8Detail;

  /// No description provided for @legalPrivacy08List1Item9.
  ///
  /// In en, this message translates to:
  /// **'Transaction and tax data'**
  String get legalPrivacy08List1Item9;

  /// No description provided for @legalPrivacy08List1Item9Detail.
  ///
  /// In en, this message translates to:
  /// **'10 years, per legal obligation.'**
  String get legalPrivacy08List1Item9Detail;

  /// No description provided for @legalPrivacy08List1Item10.
  ///
  /// In en, this message translates to:
  /// **'Ad and subscription data on the provider side'**
  String get legalPrivacy08List1Item10;

  /// No description provided for @legalPrivacy08List1Item10Detail.
  ///
  /// In en, this message translates to:
  /// **'Following each provider’s own policy.'**
  String get legalPrivacy08List1Item10Detail;

  /// No description provided for @legalPrivacy08Body1.
  ///
  /// In en, this message translates to:
  /// **'When the retention period ends, we delete or destroy the data and notify you as required by Article 45 of the PDP Law.'**
  String get legalPrivacy08Body1;

  /// No description provided for @legalPrivacy08CalloutTitle.
  ///
  /// In en, this message translates to:
  /// **'Still needs fixing'**
  String get legalPrivacy08CalloutTitle;

  /// No description provided for @legalPrivacy08CalloutBody.
  ///
  /// In en, this message translates to:
  /// **'Drafts stored on the server and device usage notes aren’t always deleted when an account is deleted. We list this in our internal compliance matrix as work that must be done before release, and we don’t claim otherwise here.'**
  String get legalPrivacy08CalloutBody;

  /// No description provided for @legalPrivacy09Label.
  ///
  /// In en, this message translates to:
  /// **'User rights'**
  String get legalPrivacy09Label;

  /// No description provided for @legalPrivacy09Title.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get legalPrivacy09Title;

  /// No description provided for @legalPrivacy09SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Your rights over your data'**
  String get legalPrivacy09SlideTitle;

  /// No description provided for @legalPrivacy09Summary.
  ///
  /// In en, this message translates to:
  /// **'You can access, correct, delete, withdraw consent, and complain to Komdigi. We respond within 3×24 hours.'**
  String get legalPrivacy09Summary;

  /// No description provided for @legalPrivacy09Body1.
  ///
  /// In en, this message translates to:
  /// **'As a Personal Data Subject, you are entitled to:'**
  String get legalPrivacy09Body1;

  /// No description provided for @legalPrivacy09List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Information about our identity, processing purposes, and the parties receiving data.'**
  String get legalPrivacy09List1Item1;

  /// No description provided for @legalPrivacy09List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Accessing and getting a copy of your personal data.'**
  String get legalPrivacy09List1Item2;

  /// No description provided for @legalPrivacy09List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Correcting inaccurate data — we follow up within 3 × 24 hours of receiving the request.'**
  String get legalPrivacy09List1Item3;

  /// No description provided for @legalPrivacy09List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Deleting data and stopping processing.'**
  String get legalPrivacy09List1Item4;

  /// No description provided for @legalPrivacy09List1Item5.
  ///
  /// In en, this message translates to:
  /// **'Withdrawing consent anytime.'**
  String get legalPrivacy09List1Item5;

  /// No description provided for @legalPrivacy09List1Item6.
  ///
  /// In en, this message translates to:
  /// **'Restricting or objecting to certain processing.'**
  String get legalPrivacy09List1Item6;

  /// No description provided for @legalPrivacy09List1Item7.
  ///
  /// In en, this message translates to:
  /// **'Porting data you provided in a machine-readable format.'**
  String get legalPrivacy09List1Item7;

  /// No description provided for @legalPrivacy09List1Item8.
  ///
  /// In en, this message translates to:
  /// **'Objecting to processing based on legitimate interest.'**
  String get legalPrivacy09List1Item8;

  /// No description provided for @legalPrivacy09List1Item9.
  ///
  /// In en, this message translates to:
  /// **'Complaining to Indonesia’s personal data protection authority, currently the Ministry of Communication and Digital Affairs (Komdigi).'**
  String get legalPrivacy09List1Item9;

  /// No description provided for @legalPrivacy09Body2.
  ///
  /// In en, this message translates to:
  /// **'How to request: email cvfast-contact@gmail.com with the subject “CleverCV Privacy — [type of request]”. We’ll ask for enough identity proof to make sure data isn’t given to the wrong person.'**
  String get legalPrivacy09Body2;

  /// No description provided for @legalPrivacy09Body3.
  ///
  /// In en, this message translates to:
  /// **'Response time: 3 × 24 hours for data correction, and at most 14 working days for other requests. If we need more time, we’ll tell you why.'**
  String get legalPrivacy09Body3;

  /// No description provided for @legalPrivacy09Body4.
  ///
  /// In en, this message translates to:
  /// **'Users in the EEA and UK. You also have rights under the GDPR and UK GDPR to access, correct, delete, restrict, port data, object to processing, and complain to the data protection authority where you live. We respond to GDPR requests within 1 month. We don’t make automated decisions with significant impact on you.'**
  String get legalPrivacy09Body4;

  /// No description provided for @legalPrivacy10Label.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get legalPrivacy10Label;

  /// No description provided for @legalPrivacy10Title.
  ///
  /// In en, this message translates to:
  /// **'How we keep it secure'**
  String get legalPrivacy10Title;

  /// No description provided for @legalPrivacy10SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'How we protect it'**
  String get legalPrivacy10SlideTitle;

  /// No description provided for @legalPrivacy10Summary.
  ///
  /// In en, this message translates to:
  /// **'Encryption in transit, restricted access, and logs. If a breach happens, we tell you within 3×24 hours.'**
  String get legalPrivacy10Summary;

  /// No description provided for @legalPrivacy10List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Data moves over encrypted connections (TLS).'**
  String get legalPrivacy10List1Item1;

  /// No description provided for @legalPrivacy10List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Data is stored on services that encrypt storage at rest.'**
  String get legalPrivacy10List1Item2;

  /// No description provided for @legalPrivacy10List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Database access is restricted through Firebase security rules and server authentication.'**
  String get legalPrivacy10List1Item3;

  /// No description provided for @legalPrivacy10List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Only personnel who need access can open production data.'**
  String get legalPrivacy10List1Item4;

  /// No description provided for @legalPrivacy10List1Item5.
  ///
  /// In en, this message translates to:
  /// **'We log system activity to detect abuse.'**
  String get legalPrivacy10List1Item5;

  /// No description provided for @legalPrivacy10Body1.
  ///
  /// In en, this message translates to:
  /// **'If a data protection failure happens, we notify you and the supervisory authority in writing within 3 × 24 hours of becoming aware, per Article 46 of the PDP Law, explaining what data was affected and what steps you can take.'**
  String get legalPrivacy10Body1;

  /// No description provided for @legalPrivacy10Body2.
  ///
  /// In en, this message translates to:
  /// **'Your role: keep your password secret, enable your device’s screen lock, and don’t share private CV links. If you suspect your account was taken over, contact us immediately.'**
  String get legalPrivacy10Body2;

  /// No description provided for @legalPrivacy11Label.
  ///
  /// In en, this message translates to:
  /// **'Minimum age'**
  String get legalPrivacy11Label;

  /// No description provided for @legalPrivacy11Title.
  ///
  /// In en, this message translates to:
  /// **'Users under 18'**
  String get legalPrivacy11Title;

  /// No description provided for @legalPrivacy11SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'If you’re under 18'**
  String get legalPrivacy11SlideTitle;

  /// No description provided for @legalPrivacy11Summary.
  ///
  /// In en, this message translates to:
  /// **'Minimum age 13. Under 18 requires parental or guardian consent, and parents share responsibility.'**
  String get legalPrivacy11Summary;

  /// No description provided for @legalPrivacy11List1Item1.
  ///
  /// In en, this message translates to:
  /// **'CleverCV is intended for users aged 13 and up.'**
  String get legalPrivacy11List1Item1;

  /// No description provided for @legalPrivacy11List1Item2.
  ///
  /// In en, this message translates to:
  /// **'If you are under 18, you may only use CleverCV with parental or guardian consent, per Article 25 of the PDP Law. That consent covers processing of specific personal data such as date of birth, photos, and academic grades.'**
  String get legalPrivacy11List1Item2;

  /// No description provided for @legalPrivacy11List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Children under 13 may not use this service.'**
  String get legalPrivacy11List1Item3;

  /// No description provided for @legalPrivacy11List1Item4.
  ///
  /// In en, this message translates to:
  /// **'In the EU, the digital consent age is 16, unless an EU member state sets it lower, no less than 13.'**
  String get legalPrivacy11List1Item4;

  /// No description provided for @legalPrivacy11List1Item5.
  ///
  /// In en, this message translates to:
  /// **'If we learn that a child under 13’s data was collected without a lawful basis, we will delete it.'**
  String get legalPrivacy11List1Item5;

  /// No description provided for @legalPrivacy11CalloutTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs fixing'**
  String get legalPrivacy11CalloutTitle;

  /// No description provided for @legalPrivacy11CalloutBody.
  ///
  /// In en, this message translates to:
  /// **'The app doesn’t have an age-verification gate yet. We list it as a release blocker, not as a control that’s already running.'**
  String get legalPrivacy11CalloutBody;

  /// No description provided for @legalPrivacy12Label.
  ///
  /// In en, this message translates to:
  /// **'Document versions'**
  String get legalPrivacy12Label;

  /// No description provided for @legalPrivacy12Title.
  ///
  /// In en, this message translates to:
  /// **'Changes, versions, and contact'**
  String get legalPrivacy12Title;

  /// No description provided for @legalPrivacy12SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Version and changes'**
  String get legalPrivacy12SlideTitle;

  /// No description provided for @legalPrivacy12Summary.
  ///
  /// In en, this message translates to:
  /// **'Material changes are announced before taking effect. The version and effective date always show in the app.'**
  String get legalPrivacy12Summary;

  /// No description provided for @legalPrivacy12List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Every version has a number and effective date. Current version: 1.0, effective November 1, 2026.'**
  String get legalPrivacy12List1Item1;

  /// No description provided for @legalPrivacy12List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Material changes will be announced in the app at most 14 days before taking effect, except changes required by law.'**
  String get legalPrivacy12List1Item2;

  /// No description provided for @legalPrivacy12List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Old versions can be requested via the privacy contact.'**
  String get legalPrivacy12List1Item3;

  /// No description provided for @legalPrivacy12List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Continuing to use the service after the effective date means you accept the newest version. If you disagree, you can stop using the service and delete your account.'**
  String get legalPrivacy12List1Item4;

  /// No description provided for @legalPrivacy12Body1.
  ///
  /// In en, this message translates to:
  /// **'Contact: cvfast-contact@gmail.com'**
  String get legalPrivacy12Body1;

  /// No description provided for @legalPrivacy12Head1.
  ///
  /// In en, this message translates to:
  /// **'Legal references'**
  String get legalPrivacy12Head1;

  /// No description provided for @legalPrivacy12List2Item1.
  ///
  /// In en, this message translates to:
  /// **'Law No. 27 of 2022 on Personal Data Protection — peraturan.bpk.go.id/Details/229798/uu-no-27-tahun-2022'**
  String get legalPrivacy12List2Item1;

  /// No description provided for @legalPrivacy12List2Item2.
  ///
  /// In en, this message translates to:
  /// **'Government Regulation No. 33 of 2026 on the PDP Law Implementing Regulation — effective January 16, 2027'**
  String get legalPrivacy12List2Item2;

  /// No description provided for @legalPrivacy12List2Item3.
  ///
  /// In en, this message translates to:
  /// **'Law No. 1 of 2024 on the Second Amendment to the ITE Law — peraturan.bpk.go.id/Details/274494'**
  String get legalPrivacy12List2Item3;

  /// No description provided for @legalPrivacy12List2Item4.
  ///
  /// In en, this message translates to:
  /// **'Law No. 8 of 1999 on Consumer Protection, Article 18'**
  String get legalPrivacy12List2Item4;

  /// No description provided for @legalTerms01Label.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get legalTerms01Label;

  /// No description provided for @legalTerms01Title.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get legalTerms01Title;

  /// No description provided for @legalTerms01SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get legalTerms01SlideTitle;

  /// No description provided for @legalTerms01Summary.
  ///
  /// In en, this message translates to:
  /// **'CleverCV is a CV writing tool, not a recruitment agency. We don’t promise jobs, and AI can be wrong.'**
  String get legalTerms01Summary;

  /// No description provided for @legalTerms01List1Item1.
  ///
  /// In en, this message translates to:
  /// **'CleverCV is a tool for writing and tailoring CVs with AI. We are not a recruitment agency, not a job placement company, and we don’t promise employment.'**
  String get legalTerms01List1Item1;

  /// No description provided for @legalTerms01List1Item2.
  ///
  /// In en, this message translates to:
  /// **'You own your CV content. We only process it to run the service.'**
  String get legalTerms01List1Item2;

  /// No description provided for @legalTerms01List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Some features are paid. Prices and purchase terms are shown on Google Play or the App Store before you pay.'**
  String get legalTerms01List1Item3;

  /// No description provided for @legalTerms01List1Item4.
  ///
  /// In en, this message translates to:
  /// **'AI can be wrong. Check every CV before sending it to recruiters.'**
  String get legalTerms01List1Item4;

  /// No description provided for @legalTerms01List1Item5.
  ///
  /// In en, this message translates to:
  /// **'You can delete your account anytime from within the app.'**
  String get legalTerms01List1Item5;

  /// No description provided for @legalTerms02Label.
  ///
  /// In en, this message translates to:
  /// **'Definitions'**
  String get legalTerms02Label;

  /// No description provided for @legalTerms02Title.
  ///
  /// In en, this message translates to:
  /// **'Definitions'**
  String get legalTerms02Title;

  /// No description provided for @legalTerms02SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms we use'**
  String get legalTerms02SlideTitle;

  /// No description provided for @legalTerms02Summary.
  ///
  /// In en, this message translates to:
  /// **'Service, Account, Your Content, AI Output, Job Hunter Pass, and App Store have specific meanings in this document.'**
  String get legalTerms02Summary;

  /// No description provided for @legalTerms02List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get legalTerms02List1Item1;

  /// No description provided for @legalTerms02List1Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'the CleverCV app, website, and features we provide.'**
  String get legalTerms02List1Item1Detail;

  /// No description provided for @legalTerms02List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get legalTerms02List1Item2;

  /// No description provided for @legalTerms02List1Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'the access you create with email, a password, or a Google account.'**
  String get legalTerms02List1Item2Detail;

  /// No description provided for @legalTerms02List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Your Content'**
  String get legalTerms02List1Item3;

  /// No description provided for @legalTerms02List1Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'the text, data, photos, and files you enter, including CV content, work history, and job descriptions.'**
  String get legalTerms02List1Item3Detail;

  /// No description provided for @legalTerms02List1Item4.
  ///
  /// In en, this message translates to:
  /// **'AI Output'**
  String get legalTerms02List1Item4;

  /// No description provided for @legalTerms02List1Item4Detail.
  ///
  /// In en, this message translates to:
  /// **'text generated by the language model based on your request.'**
  String get legalTerms02List1Item4Detail;

  /// No description provided for @legalTerms02List1Item5.
  ///
  /// In en, this message translates to:
  /// **'Job Hunter Pass'**
  String get legalTerms02List1Item5;

  /// No description provided for @legalTerms02List1Item5Detail.
  ///
  /// In en, this message translates to:
  /// **'a paid access package with a specific duration.'**
  String get legalTerms02List1Item5Detail;

  /// No description provided for @legalTerms02List1Item6.
  ///
  /// In en, this message translates to:
  /// **'App Store'**
  String get legalTerms02List1Item6;

  /// No description provided for @legalTerms02List1Item6Detail.
  ///
  /// In en, this message translates to:
  /// **'Google Play Store or Apple App Store.'**
  String get legalTerms02List1Item6Detail;

  /// No description provided for @legalTerms03Label.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get legalTerms03Label;

  /// No description provided for @legalTerms03Title.
  ///
  /// In en, this message translates to:
  /// **'Account and eligibility'**
  String get legalTerms03Title;

  /// No description provided for @legalTerms03SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Account and eligibility'**
  String get legalTerms03SlideTitle;

  /// No description provided for @legalTerms03Summary.
  ///
  /// In en, this message translates to:
  /// **'Minimum age 13, data must be accurate, and you keep your account credentials secret.'**
  String get legalTerms03Summary;

  /// No description provided for @legalTerms03List1Item1.
  ///
  /// In en, this message translates to:
  /// **'You must be at least 13 years old. If you are under 18, you may only use the Service with parental or guardian consent, and that parent or guardian is also responsible for your use.'**
  String get legalTerms03List1Item1;

  /// No description provided for @legalTerms03List1Item2.
  ///
  /// In en, this message translates to:
  /// **'You must provide accurate information and keep it correct. A CV built from false data is your responsibility.'**
  String get legalTerms03List1Item2;

  /// No description provided for @legalTerms03List1Item3.
  ///
  /// In en, this message translates to:
  /// **'One person should use one account. You are responsible for keeping your password and device secret.'**
  String get legalTerms03List1Item3;

  /// No description provided for @legalTerms03List1Item4.
  ///
  /// In en, this message translates to:
  /// **'You are responsible for all activity that happens through your Account. Tell us immediately if you suspect unauthorized access.'**
  String get legalTerms03List1Item4;

  /// No description provided for @legalTerms03List1Item5.
  ///
  /// In en, this message translates to:
  /// **'We may request additional verification if there are indications of abuse, fraud, or violation of these terms.'**
  String get legalTerms03List1Item5;

  /// No description provided for @legalTerms04Label.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get legalTerms04Label;

  /// No description provided for @legalTerms04Title.
  ///
  /// In en, this message translates to:
  /// **'The service we provide'**
  String get legalTerms04Title;

  /// No description provided for @legalTerms04SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'The service we provide'**
  String get legalTerms04SlideTitle;

  /// No description provided for @legalTerms04Summary.
  ///
  /// In en, this message translates to:
  /// **'Build, tailor, and export CVs — without promising uninterrupted availability or hiring outcomes.'**
  String get legalTerms04Summary;

  /// No description provided for @legalTerms04Body1.
  ///
  /// In en, this message translates to:
  /// **'CleverCV helps you:'**
  String get legalTerms04Body1;

  /// No description provided for @legalTerms04List1Item1.
  ///
  /// In en, this message translates to:
  /// **'build a CV from profile data, importing an old CV, or uploading transcripts;'**
  String get legalTerms04List1Item1;

  /// No description provided for @legalTerms04List1Item2.
  ///
  /// In en, this message translates to:
  /// **'tailor a CV to a specific job description;'**
  String get legalTerms04List1Item2;

  /// No description provided for @legalTerms04List1Item3.
  ///
  /// In en, this message translates to:
  /// **'choose a template and export the CV to PDF;'**
  String get legalTerms04List1Item3;

  /// No description provided for @legalTerms04List1Item4.
  ///
  /// In en, this message translates to:
  /// **'store drafts and CV history;'**
  String get legalTerms04List1Item4;

  /// No description provided for @legalTerms04List1Item5.
  ///
  /// In en, this message translates to:
  /// **'buy extra access through the Job Hunter Pass.'**
  String get legalTerms04List1Item5;

  /// No description provided for @legalTerms04Head1.
  ///
  /// In en, this message translates to:
  /// **'What we don’t promise:'**
  String get legalTerms04Head1;

  /// No description provided for @legalTerms04List2Item1.
  ///
  /// In en, this message translates to:
  /// **'uninterrupted availability. We may do maintenance, and features can change or stop;'**
  String get legalTerms04List2Item1;

  /// No description provided for @legalTerms04List2Item2.
  ///
  /// In en, this message translates to:
  /// **'any hiring outcome of any kind;'**
  String get legalTerms04List2Item2;

  /// No description provided for @legalTerms04List2Item3.
  ///
  /// In en, this message translates to:
  /// **'that AI Output is error-free or fits a particular position;'**
  String get legalTerms04List2Item3;

  /// No description provided for @legalTerms04List2Item4.
  ///
  /// In en, this message translates to:
  /// **'that specific templates will be available forever.'**
  String get legalTerms04List2Item4;

  /// No description provided for @legalTerms04Body2.
  ///
  /// In en, this message translates to:
  /// **'Beta features. Some features may be marked beta. Beta features can change or stop without long notice, and we’ll try to warn before shutting them down permanently.'**
  String get legalTerms04Body2;

  /// No description provided for @legalTerms05Label.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get legalTerms05Label;

  /// No description provided for @legalTerms05Title.
  ///
  /// In en, this message translates to:
  /// **'AI and AI Output'**
  String get legalTerms05Title;

  /// No description provided for @legalTerms05SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'AI and AI Output'**
  String get legalTerms05SlideTitle;

  /// No description provided for @legalTerms05Summary.
  ///
  /// In en, this message translates to:
  /// **'AI output can be wrong and isn’t professional advice. Check every result before use.'**
  String get legalTerms05Summary;

  /// No description provided for @legalTerms05List1Item1.
  ///
  /// In en, this message translates to:
  /// **'AI Output is generated automatically and can be wrong, including invented experience, numbers, or certifications. You must check and edit it before use.'**
  String get legalTerms05List1Item1;

  /// No description provided for @legalTerms05List1Item2.
  ///
  /// In en, this message translates to:
  /// **'AI Output isn’t legal, tax, immigration, or professional career advice. For important decisions, consult a competent human.'**
  String get legalTerms05List1Item2;

  /// No description provided for @legalTerms05List1Item3.
  ///
  /// In en, this message translates to:
  /// **'We don’t use AI results to make automated decisions with legal impact on you, such as denying access or setting employability scores.'**
  String get legalTerms05List1Item3;

  /// No description provided for @legalTerms05List1Item4.
  ///
  /// In en, this message translates to:
  /// **'You must not rely on CleverCV as the single source of truth about your life history. The data you enter must be provable if a recruiter asks.'**
  String get legalTerms05List1Item4;

  /// No description provided for @legalTerms05List1Item5.
  ///
  /// In en, this message translates to:
  /// **'We may limit the number of AI requests per account to keep the service stable and prevent abuse.'**
  String get legalTerms05List1Item5;

  /// No description provided for @legalTerms06Label.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get legalTerms06Label;

  /// No description provided for @legalTerms06Title.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions, payments, and refunds'**
  String get legalTerms06Title;

  /// No description provided for @legalTerms06SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions and refunds'**
  String get legalTerms06SlideTitle;

  /// No description provided for @legalTerms06Summary.
  ///
  /// In en, this message translates to:
  /// **'Prices shown on Google Play or the App Store. Cancellation through the store. Your rights under Indonesian law still apply.'**
  String get legalTerms06Summary;

  /// No description provided for @legalTerms06List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get legalTerms06List1Item1;

  /// No description provided for @legalTerms06List1Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'Job Hunter Pass prices are shown on the App Store before purchase, in the currency of your account. We don’t set or charge payments directly.'**
  String get legalTerms06List1Item1Detail;

  /// No description provided for @legalTerms06List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get legalTerms06List1Item2;

  /// No description provided for @legalTerms06List1Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'Payments are processed by Google Play or the Apple App Store under their terms. Recurring subscriptions auto-renew until you cancel through the App Store, by the store’s deadline (usually 24 hours before the next period).'**
  String get legalTerms06List1Item2Detail;

  /// No description provided for @legalTerms06List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Cancellation'**
  String get legalTerms06List1Item3;

  /// No description provided for @legalTerms06List1Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'You can cancel anytime through the subscription settings on the App Store. Cancellation stops the next renewal; access continues until the end of the paid period.'**
  String get legalTerms06List1Item3Detail;

  /// No description provided for @legalTerms06List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get legalTerms06List1Item4;

  /// No description provided for @legalTerms06List1Item4Detail.
  ///
  /// In en, this message translates to:
  /// **'Refund requests go through the App Store under their policy. Your rights under Indonesian law still apply and aren’t reduced by these terms, including the right to goods or services that don’t match what was promised.'**
  String get legalTerms06List1Item4Detail;

  /// No description provided for @legalTerms06List1Item5.
  ///
  /// In en, this message translates to:
  /// **'Price changes'**
  String get legalTerms06List1Item5;

  /// No description provided for @legalTerms06List1Item5Detail.
  ///
  /// In en, this message translates to:
  /// **'We may change prices for the next period. Changes don’t apply retroactively and will be shown on the App Store before you pay.'**
  String get legalTerms06List1Item5Detail;

  /// No description provided for @legalTerms06List1Item6.
  ///
  /// In en, this message translates to:
  /// **'Deleting an account with an active subscription'**
  String get legalTerms06List1Item6;

  /// No description provided for @legalTerms06List1Item6Detail.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account removes access to the remainder of the paid period. The app will warn you before continuing. Refunds follow App Store policy and applicable law.'**
  String get legalTerms06List1Item6Detail;

  /// No description provided for @legalTerms07Label.
  ///
  /// In en, this message translates to:
  /// **'Your Content'**
  String get legalTerms07Label;

  /// No description provided for @legalTerms07Title.
  ///
  /// In en, this message translates to:
  /// **'Your Content'**
  String get legalTerms07Title;

  /// No description provided for @legalTerms07SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Content'**
  String get legalTerms07SlideTitle;

  /// No description provided for @legalTerms07Summary.
  ///
  /// In en, this message translates to:
  /// **'You still own your CV content. We only process it to run the service.'**
  String get legalTerms07Summary;

  /// No description provided for @legalTerms07Body1.
  ///
  /// In en, this message translates to:
  /// **'You keep ownership of Your Content. We don’t claim ownership of CV content, work history, or files you upload.'**
  String get legalTerms07Body1;

  /// No description provided for @legalTerms07List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Limited license'**
  String get legalTerms07List1Item1;

  /// No description provided for @legalTerms07List1Item1Detail.
  ///
  /// In en, this message translates to:
  /// **'You grant us a non-exclusive license to store, copy, transmit to processing providers, and display Your Content solely to run the Service. The license ends when you delete the content or your account, except copies we must keep by law.'**
  String get legalTerms07List1Item1Detail;

  /// No description provided for @legalTerms07List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Rights warranty'**
  String get legalTerms07List1Item2;

  /// No description provided for @legalTerms07List1Item2Detail.
  ///
  /// In en, this message translates to:
  /// **'You declare that you have the rights to Your Content and that entering it doesn’t violate others’ rights. Don’t upload CVs, transcripts, or other people’s personal data without their permission.'**
  String get legalTerms07List1Item2Detail;

  /// No description provided for @legalTerms07List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Usage limits'**
  String get legalTerms07List1Item3;

  /// No description provided for @legalTerms07List1Item3Detail.
  ///
  /// In en, this message translates to:
  /// **'We don’t use your CV content to train public AI models and we don’t sell it.'**
  String get legalTerms07List1Item3Detail;

  /// No description provided for @legalTerms07List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get legalTerms07List1Item4;

  /// No description provided for @legalTerms07List1Item4Detail.
  ///
  /// In en, this message translates to:
  /// **'You’re responsible for keeping copies of important CVs. We’re not a backup service and don’t guarantee recovery of data you’ve deleted.'**
  String get legalTerms07List1Item4Detail;

  /// No description provided for @legalTerms08Label.
  ///
  /// In en, this message translates to:
  /// **'Prohibited use'**
  String get legalTerms08Label;

  /// No description provided for @legalTerms08Title.
  ///
  /// In en, this message translates to:
  /// **'Prohibited use'**
  String get legalTerms08Title;

  /// No description provided for @legalTerms08SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Prohibited use'**
  String get legalTerms08SlideTitle;

  /// No description provided for @legalTerms08Summary.
  ///
  /// In en, this message translates to:
  /// **'Fake data, reverse engineering, scraping, and other abuse can lead to account suspension.'**
  String get legalTerms08Summary;

  /// No description provided for @legalTerms08Body1.
  ///
  /// In en, this message translates to:
  /// **'You must not:'**
  String get legalTerms08Body1;

  /// No description provided for @legalTerms08List1Item1.
  ///
  /// In en, this message translates to:
  /// **'break the law, including the ITE Law and the PDP Law;'**
  String get legalTerms08List1Item1;

  /// No description provided for @legalTerms08List1Item2.
  ///
  /// In en, this message translates to:
  /// **'create CVs or documents with fake data, fake diplomas, or someone else’s identity;'**
  String get legalTerms08List1Item2;

  /// No description provided for @legalTerms08List1Item3.
  ///
  /// In en, this message translates to:
  /// **'upload other people’s personal data without their consent;'**
  String get legalTerms08List1Item3;

  /// No description provided for @legalTerms08List1Item4.
  ///
  /// In en, this message translates to:
  /// **'copy, sell, or resublicense the Service or our templates;'**
  String get legalTerms08List1Item4;

  /// No description provided for @legalTerms08List1Item5.
  ///
  /// In en, this message translates to:
  /// **'reverse engineer, access source code, or try to bypass paid restrictions;'**
  String get legalTerms08List1Item5;

  /// No description provided for @legalTerms08List1Item6.
  ///
  /// In en, this message translates to:
  /// **'automate excessive access, scrape data in bulk, or overload the servers;'**
  String get legalTerms08List1Item6;

  /// No description provided for @legalTerms08List1Item7.
  ///
  /// In en, this message translates to:
  /// **'upload malware or malicious code;'**
  String get legalTerms08List1Item7;

  /// No description provided for @legalTerms08List1Item8.
  ///
  /// In en, this message translates to:
  /// **'use the Service for spam, fraud, or impersonation;'**
  String get legalTerms08List1Item8;

  /// No description provided for @legalTerms08List1Item9.
  ///
  /// In en, this message translates to:
  /// **'disrupt the security or integrity of the Service.'**
  String get legalTerms08List1Item9;

  /// No description provided for @legalTerms08Body2.
  ///
  /// In en, this message translates to:
  /// **'Violations can lead to account suspension or termination per section 10.'**
  String get legalTerms08Body2;

  /// No description provided for @legalTerms09Label.
  ///
  /// In en, this message translates to:
  /// **'Intellectual property'**
  String get legalTerms09Label;

  /// No description provided for @legalTerms09Title.
  ///
  /// In en, this message translates to:
  /// **'Intellectual property'**
  String get legalTerms09Title;

  /// No description provided for @legalTerms09SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Intellectual property'**
  String get legalTerms09SlideTitle;

  /// No description provided for @legalTerms09Summary.
  ///
  /// In en, this message translates to:
  /// **'The app, templates, and mascot belong to Clever Labs. Feedback you send is used to improve the service.'**
  String get legalTerms09Summary;

  /// No description provided for @legalTerms09List1Item1.
  ///
  /// In en, this message translates to:
  /// **'The app, code, interface design, mascot, illustrations, and CV templates belong to Clever Labs and are protected by law.'**
  String get legalTerms09List1Item1;

  /// No description provided for @legalTerms09List1Item2.
  ///
  /// In en, this message translates to:
  /// **'We grant you a limited, non-transferable, non-exclusive license to use the Service under these terms. The license ends when your account is closed.'**
  String get legalTerms09List1Item2;

  /// No description provided for @legalTerms09List1Item3.
  ///
  /// In en, this message translates to:
  /// **'You must not use our brand or logo without written permission.'**
  String get legalTerms09List1Item3;

  /// No description provided for @legalTerms09List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Feedback. If you send suggestions or reports, you allow us to use them to improve the Service without payment. We won’t publish your identity without permission.'**
  String get legalTerms09List1Item4;

  /// No description provided for @legalTerms10Label.
  ///
  /// In en, this message translates to:
  /// **'Account suspension'**
  String get legalTerms10Label;

  /// No description provided for @legalTerms10Title.
  ///
  /// In en, this message translates to:
  /// **'Suspension, termination, and account deletion'**
  String get legalTerms10Title;

  /// No description provided for @legalTerms10SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspension and deletion'**
  String get legalTerms10SlideTitle;

  /// No description provided for @legalTerms10Summary.
  ///
  /// In en, this message translates to:
  /// **'You can delete your account anytime; suspensions come with a reason and a chance to object.'**
  String get legalTerms10Summary;

  /// No description provided for @legalTerms10List1Item1.
  ///
  /// In en, this message translates to:
  /// **'You can stop anytime. Delete your account through the profile menu in the app, or request it through the contact below. Deletion follows the Privacy Policy.'**
  String get legalTerms10List1Item1;

  /// No description provided for @legalTerms10List1Item2.
  ///
  /// In en, this message translates to:
  /// **'We may suspend an Account if there are indications of serious violations, fraud, security threats, or legal obligations. Unless urgent or legally required, we will: tell you the reason for suspension; give you a reasonable chance to fix it; explain how to object.'**
  String get legalTerms10List1Item2;

  /// No description provided for @legalTerms10List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Service termination. If we shut down the Service entirely, we’ll notify you at most 30 days in advance and, where possible, help you export your CV. Rights to remaining paid periods are settled under applicable law.'**
  String get legalTerms10List1Item3;

  /// No description provided for @legalTerms10List1Item4.
  ///
  /// In en, this message translates to:
  /// **'We don’t delete an Account just because you filed a complaint or asked for your privacy rights.'**
  String get legalTerms10List1Item4;

  /// No description provided for @legalTerms11Label.
  ///
  /// In en, this message translates to:
  /// **'Limitation of liability'**
  String get legalTerms11Label;

  /// No description provided for @legalTerms11Title.
  ///
  /// In en, this message translates to:
  /// **'Limitation of liability'**
  String get legalTerms11Title;

  /// No description provided for @legalTerms11SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'If there’s a problem'**
  String get legalTerms11SlideTitle;

  /// No description provided for @legalTerms11Summary.
  ///
  /// In en, this message translates to:
  /// **'The service is provided as is, but we don’t limit liability for gross negligence or consumer rights.'**
  String get legalTerms11Summary;

  /// No description provided for @legalTerms11List1Item1.
  ///
  /// In en, this message translates to:
  /// **'The Service is provided as is. To the extent allowed by law, we don’t guarantee that the Service will always be available, error-free, or fit particular needs.'**
  String get legalTerms11List1Item1;

  /// No description provided for @legalTerms11List1Item2.
  ///
  /// In en, this message translates to:
  /// **'We aren’t responsible for recruiters’ decisions, selection outcomes, or losses arising from CV content you created or approved.'**
  String get legalTerms11List1Item2;

  /// No description provided for @legalTerms11List1Item3.
  ///
  /// In en, this message translates to:
  /// **'What we don’t limit. Nothing in these terms limits our liability for: losses arising from our intent or gross negligence; death or bodily injury; fraud; consumer rights that can’t be excluded under Law No. 8 of 1999.'**
  String get legalTerms11List1Item3;

  /// No description provided for @legalTerms11List1Item4.
  ///
  /// In en, this message translates to:
  /// **'If we fail to run the Service as agreed, we’re liable for direct losses that are reasonable and provable, to the extent allowed by law.'**
  String get legalTerms11List1Item4;

  /// No description provided for @legalTerms11List1Item5.
  ///
  /// In en, this message translates to:
  /// **'You’re responsible for losses arising from data you provided that violates others’ rights or from unlawful use of the Service.'**
  String get legalTerms11List1Item5;

  /// No description provided for @legalTerms12Label.
  ///
  /// In en, this message translates to:
  /// **'Governing law'**
  String get legalTerms12Label;

  /// No description provided for @legalTerms12Title.
  ///
  /// In en, this message translates to:
  /// **'Governing law and dispute resolution'**
  String get legalTerms12Title;

  /// No description provided for @legalTerms12SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Law and disputes'**
  String get legalTerms12SlideTitle;

  /// No description provided for @legalTerms12Summary.
  ///
  /// In en, this message translates to:
  /// **'Governed by Indonesian law — 30 days of deliberation first, then BPSK or the courts.'**
  String get legalTerms12Summary;

  /// No description provided for @legalTerms12List1Item1.
  ///
  /// In en, this message translates to:
  /// **'These terms are governed by the law of the Republic of Indonesia.'**
  String get legalTerms12List1Item1;

  /// No description provided for @legalTerms12List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Before going to court, we ask you to contact us first at cvfast-contact@gmail.com so the dispute can be settled by deliberation within 30 days.'**
  String get legalTerms12List1Item2;

  /// No description provided for @legalTerms12List1Item3.
  ///
  /// In en, this message translates to:
  /// **'If no agreement is reached, you can use consumer dispute resolution mechanisms, including the Consumer Dispute Resolution Body (BPSK) or the competent courts in Indonesia, per your rights as a consumer.'**
  String get legalTerms12List1Item3;

  /// No description provided for @legalTerms12List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Language. The Indonesian version is the binding version. Translations, if available, are for convenience only.'**
  String get legalTerms12List1Item4;

  /// No description provided for @legalTerms12List1Item5.
  ///
  /// In en, this message translates to:
  /// **'Severability. If one provision is held invalid, the others remain in force.'**
  String get legalTerms12List1Item5;

  /// No description provided for @legalTerms12List1Item6.
  ///
  /// In en, this message translates to:
  /// **'Changes to terms. We may update these terms. Material changes are announced at most 14 days before taking effect. Continuing to use means you accept the new version; if you disagree, you can stop and delete your account.'**
  String get legalTerms12List1Item6;

  /// No description provided for @legalTerms13Label.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get legalTerms13Label;

  /// No description provided for @legalTerms13Title.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get legalTerms13Title;

  /// No description provided for @legalTerms13SlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get legalTerms13SlideTitle;

  /// No description provided for @legalTerms13Summary.
  ///
  /// In en, this message translates to:
  /// **'Clever Labs — cvfast-contact@gmail.com. Use a clear email subject so it reaches the right person.'**
  String get legalTerms13Summary;

  /// No description provided for @legalTerms13Body1.
  ///
  /// In en, this message translates to:
  /// **'Clever Labs — the operator of CleverCV'**
  String get legalTerms13Body1;

  /// No description provided for @legalTerms13Body2.
  ///
  /// In en, this message translates to:
  /// **'Email: cvfast-contact@gmail.com'**
  String get legalTerms13Body2;

  /// No description provided for @legalTerms13Body3.
  ///
  /// In en, this message translates to:
  /// **'For legal questions, privacy, or objections to account suspension, use a clear email subject so your request quickly reaches the right person.'**
  String get legalTerms13Body3;

  /// No description provided for @legalTerms13Head1.
  ///
  /// In en, this message translates to:
  /// **'Legal references'**
  String get legalTerms13Head1;

  /// No description provided for @legalTerms13List1Item1.
  ///
  /// In en, this message translates to:
  /// **'Law No. 8 of 1999 on Consumer Protection, especially Article 18 on standard clauses'**
  String get legalTerms13List1Item1;

  /// No description provided for @legalTerms13List1Item2.
  ///
  /// In en, this message translates to:
  /// **'Law No. 27 of 2022 on Personal Data Protection'**
  String get legalTerms13List1Item2;

  /// No description provided for @legalTerms13List1Item3.
  ///
  /// In en, this message translates to:
  /// **'Law No. 1 of 2024 on the Second Amendment to the ITE Law'**
  String get legalTerms13List1Item3;

  /// No description provided for @legalTerms13List1Item4.
  ///
  /// In en, this message translates to:
  /// **'Indonesian Civil Code, Articles 1320 and 1338 on contract validity and binding force'**
  String get legalTerms13List1Item4;

  /// No description provided for @paywallHeadlineDefault.
  ///
  /// In en, this message translates to:
  /// **'your cv is ready.\none last step.'**
  String get paywallHeadlineDefault;

  /// No description provided for @paywallSubtitleDefault.
  ///
  /// In en, this message translates to:
  /// **'unlock full access to send unlimited tailored applications.'**
  String get paywallSubtitleDefault;

  /// No description provided for @paywallHeadlineWallet.
  ///
  /// In en, this message translates to:
  /// **'one pass,\nevery application.'**
  String get paywallHeadlineWallet;

  /// No description provided for @paywallSubtitleWallet.
  ///
  /// In en, this message translates to:
  /// **'full access for all your job applications, no limits.'**
  String get paywallSubtitleWallet;

  /// No description provided for @paywallFeatureUnlimitedDownloads.
  ///
  /// In en, this message translates to:
  /// **'unlimited pdf cv downloads'**
  String get paywallFeatureUnlimitedDownloads;

  /// No description provided for @paywallFeatureAllTemplates.
  ///
  /// In en, this message translates to:
  /// **'all 9 professional templates'**
  String get paywallFeatureAllTemplates;

  /// No description provided for @paywallFeatureAiTailoring.
  ///
  /// In en, this message translates to:
  /// **'ai tailoring for every role'**
  String get paywallFeatureAiTailoring;

  /// No description provided for @paywallFeatureAdFree.
  ///
  /// In en, this message translates to:
  /// **'clean, ad-free experience'**
  String get paywallFeatureAdFree;

  /// No description provided for @paywallAnnualToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'annual plan'**
  String get paywallAnnualToggleLabel;

  /// No description provided for @paywallSavePercent.
  ///
  /// In en, this message translates to:
  /// **'save {percent}%'**
  String paywallSavePercent(int percent);

  /// No description provided for @paywallPerYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get paywallPerYear;

  /// No description provided for @paywallPerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get paywallPerMonth;

  /// No description provided for @paywallPerWeekShort.
  ///
  /// In en, this message translates to:
  /// **'/week'**
  String get paywallPerWeekShort;

  /// No description provided for @paywallPer24hShort.
  ///
  /// In en, this message translates to:
  /// **'/24 hours'**
  String get paywallPer24hShort;

  /// No description provided for @paywallEquivalentMonthly.
  ///
  /// In en, this message translates to:
  /// **'only {price}/month'**
  String paywallEquivalentMonthly(String price);

  /// No description provided for @paywallPerDayFlexible.
  ///
  /// In en, this message translates to:
  /// **'{price}/day · flexible'**
  String paywallPerDayFlexible(String price);

  /// No description provided for @paywallPerDayPill.
  ///
  /// In en, this message translates to:
  /// **'{price}/day'**
  String paywallPerDayPill(String price);

  /// No description provided for @paywallOneTimePill.
  ///
  /// In en, this message translates to:
  /// **'one-time'**
  String get paywallOneTimePill;

  /// No description provided for @paywallAnnualSavingsSubline.
  ///
  /// In en, this message translates to:
  /// **'save {savings} vs monthly · ≈ {perApp} per application'**
  String paywallAnnualSavingsSubline(String savings, String perApp);

  /// No description provided for @paywallAnnualSavingsSimple.
  ///
  /// In en, this message translates to:
  /// **'save {savings} vs monthly'**
  String paywallAnnualSavingsSimple(String savings);

  /// No description provided for @paywallMonthlyNudge.
  ///
  /// In en, this message translates to:
  /// **'switch to annual above to save {savings}/year'**
  String paywallMonthlyNudge(String savings);

  /// No description provided for @paywallCtaAnnual.
  ///
  /// In en, this message translates to:
  /// **'continue · {price}/year'**
  String paywallCtaAnnual(String price);

  /// No description provided for @paywallCtaMonthly.
  ///
  /// In en, this message translates to:
  /// **'continue · {price}/month'**
  String paywallCtaMonthly(String price);

  /// No description provided for @paywallFooterPrepaid.
  ///
  /// In en, this message translates to:
  /// **'billed via Google Play · no auto-renewal'**
  String get paywallFooterPrepaid;

  /// No description provided for @paywallFooterAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'billed via Google Play · auto-renews · cancel anytime'**
  String get paywallFooterAutoRenew;

  /// No description provided for @paywallRestore.
  ///
  /// In en, this message translates to:
  /// **'restore purchases'**
  String get paywallRestore;

  /// No description provided for @paywallTerms.
  ///
  /// In en, this message translates to:
  /// **'terms'**
  String get paywallTerms;

  /// No description provided for @paywallPrivacy.
  ///
  /// In en, this message translates to:
  /// **'privacy'**
  String get paywallPrivacy;

  /// No description provided for @paywallDownsellPill.
  ///
  /// In en, this message translates to:
  /// **'start small'**
  String get paywallDownsellPill;

  /// No description provided for @paywallDownsellHeadline.
  ///
  /// In en, this message translates to:
  /// **'not ready for a year?\nstart with what you need.'**
  String get paywallDownsellHeadline;

  /// No description provided for @paywallTabWeekly.
  ///
  /// In en, this message translates to:
  /// **'weekly'**
  String get paywallTabWeekly;

  /// No description provided for @paywallTab24h.
  ///
  /// In en, this message translates to:
  /// **'24-hour pass'**
  String get paywallTab24h;

  /// No description provided for @paywallWeeklyCaptionAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'auto-renews weekly · cancel anytime'**
  String get paywallWeeklyCaptionAutoRenew;

  /// No description provided for @paywallWeeklyCaptionPrepaid.
  ///
  /// In en, this message translates to:
  /// **'full 7-day access · no auto-renewal'**
  String get paywallWeeklyCaptionPrepaid;

  /// No description provided for @paywall24hCaption.
  ///
  /// In en, this message translates to:
  /// **'full 24-hour access · no auto-renewal'**
  String get paywall24hCaption;

  /// No description provided for @paywallHintTry24h.
  ///
  /// In en, this message translates to:
  /// **'only need it today? pick 24-hour pass · {price} one-time'**
  String paywallHintTry24h(String price);

  /// No description provided for @paywallHintTryWeekly.
  ///
  /// In en, this message translates to:
  /// **'applying all week? pick weekly · {price}'**
  String paywallHintTryWeekly(String price);

  /// No description provided for @paywallCtaWeekly.
  ///
  /// In en, this message translates to:
  /// **'get weekly · {price}'**
  String paywallCtaWeekly(String price);

  /// No description provided for @paywallCta24h.
  ///
  /// In en, this message translates to:
  /// **'get 24-hour pass · {price}'**
  String paywallCta24h(String price);

  /// No description provided for @paywallBackToAnnual.
  ///
  /// In en, this message translates to:
  /// **'back to annual'**
  String get paywallBackToAnnual;

  /// No description provided for @paywallNoThanks.
  ///
  /// In en, this message translates to:
  /// **'no, thanks'**
  String get paywallNoThanks;

  /// No description provided for @paywallSuccessPill.
  ///
  /// In en, this message translates to:
  /// **'✓ pass active'**
  String get paywallSuccessPill;

  /// No description provided for @paywallSuccessHeadline.
  ///
  /// In en, this message translates to:
  /// **'welcome to Pro.'**
  String get paywallSuccessHeadline;

  /// No description provided for @paywallSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'all 9 templates & unlimited cv downloads are now unlocked.'**
  String get paywallSuccessSubtitle;

  /// No description provided for @paywallPlanLabelAnnual.
  ///
  /// In en, this message translates to:
  /// **'Pro · annual'**
  String get paywallPlanLabelAnnual;

  /// No description provided for @paywallPlanLabelMonthly.
  ///
  /// In en, this message translates to:
  /// **'Pro · monthly'**
  String get paywallPlanLabelMonthly;

  /// No description provided for @paywallPlanLabelWeekly.
  ///
  /// In en, this message translates to:
  /// **'Pro · weekly'**
  String get paywallPlanLabelWeekly;

  /// No description provided for @paywallPlanLabel24h.
  ///
  /// In en, this message translates to:
  /// **'Pro · 24-hour pass'**
  String get paywallPlanLabel24h;

  /// No description provided for @paywallSavingsChip.
  ///
  /// In en, this message translates to:
  /// **'save {amount}'**
  String paywallSavingsChip(String amount);

  /// No description provided for @paywallActiveUntil.
  ///
  /// In en, this message translates to:
  /// **'active until {date} · {price}'**
  String paywallActiveUntil(String date, String price);

  /// No description provided for @paywallSuccessCtaDownload.
  ///
  /// In en, this message translates to:
  /// **'download my cv now'**
  String get paywallSuccessCtaDownload;

  /// No description provided for @paywallSuccessCtaStart.
  ///
  /// In en, this message translates to:
  /// **'start creating cv'**
  String get paywallSuccessCtaStart;

  /// No description provided for @paywallSuccessViewWallet.
  ///
  /// In en, this message translates to:
  /// **'view transaction history'**
  String get paywallSuccessViewWallet;

  /// No description provided for @paywallPendingPill.
  ///
  /// In en, this message translates to:
  /// **'payment pending'**
  String get paywallPendingPill;

  /// No description provided for @paywallPendingHeadline.
  ///
  /// In en, this message translates to:
  /// **'your payment is processing.'**
  String get paywallPendingHeadline;

  /// No description provided for @paywallPendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'complete payment via Google Play. your Pro pass will unlock automatically once confirmed.'**
  String get paywallPendingSubtitle;

  /// No description provided for @paywallPendingCta.
  ///
  /// In en, this message translates to:
  /// **'got it'**
  String get paywallPendingCta;

  /// No description provided for @paywallErrorNoProducts.
  ///
  /// In en, this message translates to:
  /// **'plans are unavailable right now. please try again shortly.'**
  String get paywallErrorNoProducts;

  /// No description provided for @paywallErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'couldn\'t complete purchase. please try again.'**
  String get paywallErrorGeneric;

  /// No description provided for @paywallRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'purchases restored!'**
  String get paywallRestoreSuccess;

  /// No description provided for @paywallRestoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'no active subscription found.'**
  String get paywallRestoreEmpty;

  /// No description provided for @templateQuotaRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} free'**
  String templateQuotaRemaining(int count);

  /// No description provided for @templateUnlockProBadge.
  ///
  /// In en, this message translates to:
  /// **'get Pro'**
  String get templateUnlockProBadge;

  /// No description provided for @templateLockedBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'free exports used up'**
  String get templateLockedBannerTitle;

  /// No description provided for @templateLockedBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'go Pro to unlock all 9 templates with unlimited exports'**
  String get templateLockedBannerSubtitle;

  /// No description provided for @templateUnlockAllCta.
  ///
  /// In en, this message translates to:
  /// **'unlock all templates · Pro'**
  String get templateUnlockAllCta;

  /// No description provided for @aiTailoringAnalyzingMatch.
  ///
  /// In en, this message translates to:
  /// **'analyzing profile match'**
  String get aiTailoringAnalyzingMatch;

  /// No description provided for @aiTailoringMatchingKeywords.
  ///
  /// In en, this message translates to:
  /// **'matching ATS keywords'**
  String get aiTailoringMatchingKeywords;

  /// No description provided for @aiTailoringCheckingRecruiter.
  ///
  /// In en, this message translates to:
  /// **'checking recruiter standards'**
  String get aiTailoringCheckingRecruiter;

  /// No description provided for @ocrFilteringRequirements.
  ///
  /// In en, this message translates to:
  /// **'filtering key requirements'**
  String get ocrFilteringRequirements;

  /// No description provided for @pdfVerifyingAts.
  ///
  /// In en, this message translates to:
  /// **'verifying ATS structure'**
  String get pdfVerifyingAts;

  /// No description provided for @importCvReading.
  ///
  /// In en, this message translates to:
  /// **'reading existing CV'**
  String get importCvReading;

  /// No description provided for @importCvExtractingHistory.
  ///
  /// In en, this message translates to:
  /// **'extracting work history'**
  String get importCvExtractingHistory;

  /// No description provided for @importCvDetectingSkills.
  ///
  /// In en, this message translates to:
  /// **'detecting education & skills'**
  String get importCvDetectingSkills;

  /// No description provided for @importCvFillingBank.
  ///
  /// In en, this message translates to:
  /// **'auto-filling career bank'**
  String get importCvFillingBank;

  /// No description provided for @importKhsScanning.
  ///
  /// In en, this message translates to:
  /// **'scanning academic transcript'**
  String get importKhsScanning;

  /// No description provided for @importKhsReadingCourses.
  ///
  /// In en, this message translates to:
  /// **'reading course list'**
  String get importKhsReadingCourses;

  /// No description provided for @importKhsExtractingGrades.
  ///
  /// In en, this message translates to:
  /// **'extracting grades & credits'**
  String get importKhsExtractingGrades;

  /// No description provided for @importKhsOrganizing.
  ///
  /// In en, this message translates to:
  /// **'organizing academic records'**
  String get importKhsOrganizing;

  /// No description provided for @authLoadingVerifying.
  ///
  /// In en, this message translates to:
  /// **'verifying your account'**
  String get authLoadingVerifying;

  /// No description provided for @authLoadingSyncingBank.
  ///
  /// In en, this message translates to:
  /// **'loading career bank'**
  String get authLoadingSyncingBank;

  /// No description provided for @authLoadingPreparing.
  ///
  /// In en, this message translates to:
  /// **'preparing your workspace'**
  String get authLoadingPreparing;

  /// No description provided for @profileSectionSubscription.
  ///
  /// In en, this message translates to:
  /// **'subscription'**
  String get profileSectionSubscription;

  /// No description provided for @profileSectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'security'**
  String get profileSectionSecurity;

  /// No description provided for @subscriptionPlanFree.
  ///
  /// In en, this message translates to:
  /// **'free plan'**
  String get subscriptionPlanFree;

  /// No description provided for @subscriptionFreeQuotaUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} of {max} free exports used'**
  String subscriptionFreeQuotaUsed(int used, int max);

  /// No description provided for @subscriptionFreeUpgradeDesc.
  ///
  /// In en, this message translates to:
  /// **'go Pro to unlock all 9 templates & unlimited pdf exports.'**
  String get subscriptionFreeUpgradeDesc;

  /// No description provided for @subscriptionUpgradeCta.
  ///
  /// In en, this message translates to:
  /// **'upgrade to Pro'**
  String get subscriptionUpgradeCta;

  /// No description provided for @subscriptionManagePlan.
  ///
  /// In en, this message translates to:
  /// **'manage plan'**
  String get subscriptionManagePlan;

  /// No description provided for @subscriptionActiveUntilDate.
  ///
  /// In en, this message translates to:
  /// **'active until {date}'**
  String subscriptionActiveUntilDate(String date);

  /// No description provided for @subscriptionActiveLifetime.
  ///
  /// In en, this message translates to:
  /// **'active forever'**
  String get subscriptionActiveLifetime;

  /// No description provided for @subscriptionProPerksSummary.
  ///
  /// In en, this message translates to:
  /// **'{remaining} left · 9 templates & unlimited pdf exports'**
  String subscriptionProPerksSummary(String remaining);

  /// No description provided for @subscriptionProPerksOnly.
  ///
  /// In en, this message translates to:
  /// **'9 templates & unlimited pdf exports'**
  String get subscriptionProPerksOnly;

  /// No description provided for @subscriptionTierAnnual.
  ///
  /// In en, this message translates to:
  /// **'annual'**
  String get subscriptionTierAnnual;

  /// No description provided for @subscriptionTierMonthly.
  ///
  /// In en, this message translates to:
  /// **'monthly'**
  String get subscriptionTierMonthly;

  /// No description provided for @subscriptionTierWeekly.
  ///
  /// In en, this message translates to:
  /// **'weekly'**
  String get subscriptionTierWeekly;

  /// No description provided for @subscriptionTier3d.
  ///
  /// In en, this message translates to:
  /// **'3 days'**
  String get subscriptionTier3d;

  /// No description provided for @subscriptionTier24h.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get subscriptionTier24h;

  /// No description provided for @subscriptionTierLifetime.
  ///
  /// In en, this message translates to:
  /// **'lifetime'**
  String get subscriptionTierLifetime;

  /// No description provided for @subscriptionPass24hTitle.
  ///
  /// In en, this message translates to:
  /// **'24h Pass'**
  String get subscriptionPass24hTitle;

  /// No description provided for @subscriptionPass3dTitle.
  ///
  /// In en, this message translates to:
  /// **'3-Day Pass'**
  String get subscriptionPass3dTitle;

  /// No description provided for @txEventPurchase.
  ///
  /// In en, this message translates to:
  /// **'new purchase'**
  String get txEventPurchase;

  /// No description provided for @txEventRenewal.
  ///
  /// In en, this message translates to:
  /// **'renewal'**
  String get txEventRenewal;

  /// No description provided for @txEventCanceled.
  ///
  /// In en, this message translates to:
  /// **'canceled'**
  String get txEventCanceled;

  /// No description provided for @txEventExpired.
  ///
  /// In en, this message translates to:
  /// **'expired'**
  String get txEventExpired;

  /// No description provided for @txEventPlanChanged.
  ///
  /// In en, this message translates to:
  /// **'plan changed'**
  String get txEventPlanChanged;

  /// No description provided for @txEventActivated.
  ///
  /// In en, this message translates to:
  /// **'pass activated'**
  String get txEventActivated;

  /// No description provided for @txStatusActive.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get txStatusActive;

  /// No description provided for @txStatusLifetime.
  ///
  /// In en, this message translates to:
  /// **'lifetime'**
  String get txStatusLifetime;

  /// No description provided for @txStatusCanceled.
  ///
  /// In en, this message translates to:
  /// **'canceled'**
  String get txStatusCanceled;

  /// No description provided for @txStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'expired'**
  String get txStatusExpired;

  /// No description provided for @txFooterProcessedByStore.
  ///
  /// In en, this message translates to:
  /// **'payments processed via Google Play'**
  String get txFooterProcessedByStore;

  /// No description provided for @txEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'no transactions yet'**
  String get txEmptyTitle;

  /// No description provided for @txEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'your Pro purchases and renewal history will show up here.'**
  String get txEmptySubtitle;

  /// No description provided for @txEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'explore Pro plans'**
  String get txEmptyCta;

  /// No description provided for @previewWithPhoto.
  ///
  /// In en, this message translates to:
  /// **'with photo'**
  String get previewWithPhoto;

  /// No description provided for @previewWithoutPhoto.
  ///
  /// In en, this message translates to:
  /// **'no photo'**
  String get previewWithoutPhoto;

  /// No description provided for @previewEditPhotoShort.
  ///
  /// In en, this message translates to:
  /// **'edit'**
  String get previewEditPhotoShort;

  /// No description provided for @slideToExport.
  ///
  /// In en, this message translates to:
  /// **'slide to export'**
  String get slideToExport;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @copyLabel.
  ///
  /// In en, this message translates to:
  /// **'copy'**
  String get copyLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
