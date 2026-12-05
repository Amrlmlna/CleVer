// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tahun',
    );
    return '$_temp0';
  }

  @override
  String months(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulan',
    );
    return '$_temp0';
  }

  @override
  String weeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minggu',
    );
    return '$_temp0';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jam',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menit',
    );
    return '$_temp0';
  }

  @override
  String get add => 'tambah';

  @override
  String get added => 'ditambahkan';

  @override
  String get and => ' dan ';

  @override
  String get applyingDesign => 'mengatur margin & spasi';

  @override
  String get back => 'kembali';

  @override
  String get bold => 'tebal';

  @override
  String get camera => 'kamera';

  @override
  String get cancel => 'batal';

  @override
  String get checkingSystem => 'mengecek sistem...';

  @override
  String get clearLocalData => 'hapus juga data lokal (reset total)';

  @override
  String get close => 'tutup';

  @override
  String get complete => 'selesai';

  @override
  String get continueChooseTemplate => 'lanjut: pilih template';

  @override
  String get continueToReview => 'lanjut: review data';

  @override
  String get creatingPages => 'merapikan tata letak';

  @override
  String get download => 'unduh';

  @override
  String get downloadPDF => 'unduh pdf';

  @override
  String get downloadPDFDescription =>
      'pdf ini tersimpan di cloud. apakah anda ingin mengunduhnya sekarang?';

  @override
  String get downloadComplete => 'unduhan selesai';

  @override
  String downloadFailed(String error) {
    return 'unduhan gagal: $error';
  }

  @override
  String get untitled => 'tanpa judul';

  @override
  String get openPDF => 'buka pdf';

  @override
  String get delete => 'hapus';

  @override
  String get exitWithoutSaving => 'Abaikan';

  @override
  String get failed => 'gagal';

  @override
  String get gender => 'jenis kelamin';

  @override
  String get viewAll => 'lihat semua';

  @override
  String get finalizingPdf => 'merender PDF siap kirim';

  @override
  String get gallery => 'galeri';

  @override
  String get generatingPdfBadge => 'membuat pdf';

  @override
  String get goHome => 'ke beranda';

  @override
  String get improving => 'memperbaiki...';

  @override
  String get keepLocalData => 'simpan data lokal saya (master profile)';

  @override
  String get loadingPreview => 'menyiapkan preview CV';

  @override
  String get next => 'lanjut';

  @override
  String get or => 'atau';

  @override
  String get other => 'lainnya';

  @override
  String get pdfFile => 'file pdf';

  @override
  String get polishing => 'memoles...';

  @override
  String get preparingGallery => 'menyesuaikan gaya ATS';

  @override
  String get present => 'sekarang';

  @override
  String get previewCV => 'pratinjau cv';

  @override
  String get processingData => 'menyusun hierarki CV';

  @override
  String get rephrasing => 'menyusun ulang...';

  @override
  String get requiredField => 'wajib diisi';

  @override
  String get requiredFieldFriendly => 'wajib diisi ya';

  @override
  String get offlineTitle => 'kamu lagi offline';

  @override
  String get offlineMessage =>
      'cek koneksi internet kamu — clever bakal lanjut tepat di posisi terakhir.';

  @override
  String get errorGeneric => 'ada yang salah';

  @override
  String get errorRetryHint => 'cek koneksi kamu, lalu coba lagi.';

  @override
  String get retry => 'coba lagi';

  @override
  String get save => 'simpan';

  @override
  String get selectDate => 'pilih tanggal';

  @override
  String get skipIntro => 'lewati';

  @override
  String get startNow => 'mulai sekarang';

  @override
  String get stayHere => 'Batal';

  @override
  String get syncAnywhere => 'akses dari device manapun, sync otomatis';

  @override
  String get syncData => 'sinkronisasi data';

  @override
  String get typeHere => 'ketik di sini...';

  @override
  String get unknownError => 'kesalahan tidak diketahui';

  @override
  String get unknownErrorDesc =>
      'terjadi kesalahan, tapi kami tidak yakin apa penyebabnya.';

  @override
  String get update => 'perbarui';

  @override
  String get untilNow => 'sampai sekarang';

  @override
  String get uploadInstruction =>
      'ketuk untuk mengunggah foto profesional anda';

  @override
  String get uploadingPhoto => 'mengunggah foto...';

  @override
  String get validatingLink => 'memvalidasi link...';

  @override
  String get writeSomething => 'tulis sesuatu dong';

  @override
  String get year => 'tahun';

  @override
  String get uploadPhoto => 'unggah foto';

  @override
  String get cleverYes => 'iya';

  @override
  String get cleverNo => 'tidak';

  @override
  String get total => 'total';

  @override
  String get searchResult => 'hasil pencarian';

  @override
  String get alreadyHaveAccount => 'sudah punya akun?';

  @override
  String get authWallBuyCredits => 'masuk untuk dapat pass';

  @override
  String get authWallBuyCreditsDesc =>
      'kamu perlu masuk untuk mengaktifkan job hunter pass';

  @override
  String get authWallCreateCV => 'masuk untuk membuat cv';

  @override
  String get authWallCreateCVDesc =>
      'masuk biar kamu bisa akses master profile dan draft kamu dimana aja.';

  @override
  String get authWallSelectTemplate => 'masuk untuk pilih template';

  @override
  String get authWallSelectTemplateDesc =>
      'kamu perlu masuk untuk bisa memilih template';

  @override
  String get cantOpenEmail => 'tidak bisa membuka aplikasi email.';

  @override
  String get checkSpamFolder =>
      'tidak ketemu? coba cek folder spam atau junk kamu.';

  @override
  String get continueWithGoogle => 'lanjutkan dengan google';

  @override
  String get createAccount => 'buat akun';

  @override
  String get dontHaveAccount => 'belum punya akun?';

  @override
  String get email => 'email';

  @override
  String get emailNotVerifiedYet =>
      'email belum diverifikasi. silakan cek kotak masuk anda.';

  @override
  String get emailVerifiedSuccess => 'email berhasil diverifikasi!';

  @override
  String get forgotPassword => 'lupa kata sandi';

  @override
  String get forgotPasswordResetMessage =>
      'masukkan alamat email anda dan kami akan mengirimkan tautan untuk mengatur ulang kata sandi anda.';

  @override
  String get iHaveVerified => 'saya sudah verifikasi';

  @override
  String get logIn => 'masuk';

  @override
  String get login => 'masuk';

  @override
  String get loginToSave => 'login untuk akses semua fitur';

  @override
  String get password => 'kata sandi';

  @override
  String get passwordMinLength => 'kata sandi minimal 6 karakter';

  @override
  String get pleaseEnterEmail => 'mohon masukkan email anda';

  @override
  String get resendEmail => 'kirim ulang email verifikasi';

  @override
  String get sendResetLink => 'kirim tautan reset';

  @override
  String get signUp => 'daftar';

  @override
  String get unlockFeatures => 'aktifkan job hunter pass';

  @override
  String get userNotLoggedIn => 'pengguna tidak masuk';

  @override
  String get verificationEmailSent => 'email verifikasi terkirim!';

  @override
  String verificationSentTo(String email) {
    return 'link verifikasi telah dikirim ke $email. silakan cek kotak masuk dan folder spam anda.';
  }

  @override
  String get verifyYourEmail => 'verifikasi email anda';

  @override
  String get cleverGetStartedTitle => 'Kenalan dulu, Yuk!';

  @override
  String get cleverGetStartedSubtitle1 =>
      'lebih percaya diri dengan tailored cv.';

  @override
  String get cleverGetStartedSubtitle2 => 'tanpa perlu ngedit manual lagi.';

  @override
  String get cleverSignInGreeting => 'selamat datang kembali!';

  @override
  String get cleverGoogleSignUp => 'Daftar dengan Google';

  @override
  String get cleverGoogleSignIn => 'Masuk dengan Google';

  @override
  String get cleverEmailInvalid => 'masukkan email yang valid';

  @override
  String get cleverConsentLine =>
      'Saya sudah membaca Kebijakan Privasi dan S&K';

  @override
  String get addCertification => 'tambah sertifikasi';

  @override
  String get addEducation => 'tambah pendidikan';

  @override
  String get addExperience => 'tambah pengalaman';

  @override
  String get addSubject => 'tambah mata kuliah';

  @override
  String get addSkill => 'tambah skill';

  @override
  String get birthDate => 'tanggal lahir';

  @override
  String get certificationName => 'nama sertifikasi';

  @override
  String get certificationTitle => 'sertifikasi & lisensi';

  @override
  String get certifications => 'sertifikasi';

  @override
  String get certificationsLicenses => 'sertifikasi & lisensi';

  @override
  String get company => 'perusahaan';

  @override
  String get companyHint => 'nama perusahaan (opsional)';

  @override
  String get contactHint => 'biar kami bisa bales...';

  @override
  String get contactOptional => 'email / whatsapp (opsional)';

  @override
  String get degree => 'gelar / jurusan';

  @override
  String get descriptionHint =>
      'jelaskan tanggung jawab utama dan pencapaianmu...';

  @override
  String get education => 'pendidikan';

  @override
  String get educationHistory => 'riwayat pendidikan';

  @override
  String get educationTitle => 'riwayat pendidikan';

  @override
  String get endDate => 'lulus';

  @override
  String get experience => 'pengalaman';

  @override
  String get experienceTitle => 'pengalaman kerja';

  @override
  String get fullName => 'nama lengkap';

  @override
  String get header => 'judul';

  @override
  String get issuer => 'penerbit (issuer)';

  @override
  String get jobTitle => 'posisi / jabatan';

  @override
  String get locationHint => 'cth: palu -> sulawesi tengah, kota palu';

  @override
  String get noCertifications => 'belum ada sertifikasi.';

  @override
  String get noEducation => 'belum ada riwayat pendidikan.';

  @override
  String get noExperience => 'belum ada pengalaman kerja.';

  @override
  String get noSkills => 'belum ada skill.';

  @override
  String get personalInfo => 'informasi kontak';

  @override
  String get phoneNumber => 'nomor hp';

  @override
  String get positionHint => 'posisi (misal: ui designer)';

  @override
  String get professionalSummary => 'ringkasan profesional';

  @override
  String get scanKHSTitle => 'Scan Kartu Hasil Studi (KHS)';

  @override
  String get scanKHSMessage =>
      'Pilih sumber untuk mengambil IPK dan mata kuliah';

  @override
  String get academicSubjects => 'mata kuliah akademik';

  @override
  String get subjectName => 'nama mata kuliah';

  @override
  String get gradeOptional => 'nilai (opsional)';

  @override
  String get whatDidYouLearn => 'apa yang kamu pelajari? (opsional)';

  @override
  String get gpaLabel => 'GPA / IPK';

  @override
  String get educationDescriptionLabel => 'deskripsi / penghargaan';

  @override
  String get educationDescriptionHint =>
      'cth: Summa Cum Laude, Jurusan Ilmu Komputer';

  @override
  String get schoolHint => 'cth: universitas indonesia';

  @override
  String get schoolLabel => 'sekolah / universitas';

  @override
  String get schoolName => 'nama sekolah';

  @override
  String get shortDescription => 'deskripsi singkat';

  @override
  String get skills => 'keahlian';

  @override
  String get skillsSubtitle =>
      'tulis semua keahlianmu. ai akan menonjolkan skill yang paling sesuai dengan kebutuhan posisi yang kamu tuju.';

  @override
  String get skillsTitle => 'skill kamu apa aja?';

  @override
  String get startDate => 'masuk';

  @override
  String get summaryEmpty => 'ringkasan tidak boleh kosong';

  @override
  String get summaryHint =>
      'tulis ringkasan profesional anda secara singkat...';

  @override
  String get targetPosition => 'target posisi';

  @override
  String get whatJobApply => 'mau lamar kerja apa?';

  @override
  String get workExperience => 'pengalaman kerja';

  @override
  String get cleverWelcomePersonaTitle => 'Kamu tim yang mana?';

  @override
  String get cleverPersonaStudent => 'pelajar';

  @override
  String get cleverPersonaJobSeeker => 'pencari kerja aktif';

  @override
  String get cleverPersonaCareerSwitcher => 'berpindah karir';

  @override
  String get cleverWelcomeBudgetTitle =>
      'Berapa budget yang pernah kamu keluarin untuk jasa satu CV?';

  @override
  String get cleverWelcomeSingleCvTitle =>
      'apakah kamu hanya punya 1 CV untuk semua lowongan?';

  @override
  String get cleverWelcomeAppsTitle =>
      'berapa lowongan yang kamu apply dalam sehari?';

  @override
  String get cleverWelcomeReasonTitle =>
      'apa alasan kamu mager bikin CV tailored?';

  @override
  String get cleverReasonCompanyResearch => 'riset perusahaan';

  @override
  String get cleverReasonRepromptAi => 're-prompt chatGPT';

  @override
  String get cleverReasonManualTemplate => 'edit template manual';

  @override
  String get cleverReasonRepeatedForms => 'isi form berulang';

  @override
  String get cleverWelcomeThanksTitle => 'Terimakasih telah mempercayai kami.';

  @override
  String get cleverWelcomePrivacyNote =>
      'Privasi dan Keamanan pribadi anda merupakan prioritas utama kami.';

  @override
  String get cleverReadMore => 'baca selengkapnya';

  @override
  String get legalReadFull => 'Baca dokumen lengkap';

  @override
  String get legalSwitchToTerms => 'Baca Syarat dan Ketentuan';

  @override
  String get legalSwitchToPrivacy => 'Baca Kebijakan Privasi';

  @override
  String get legalSectionWord => 'Bagian';

  @override
  String get cleverWelcomeSocialProofTitle =>
      'Apply ke 100 lowongan menjadi efektif dengan CV tailored!';

  @override
  String get cleverIntroTagline => 'Pengalamanmu, selalu dalam jangkauan.';

  @override
  String get cleverIntroSupport =>
      'bangun rekam jejak profesional yang bisa kamu manfaatkan setiap kali peluang datang.';

  @override
  String get cleverIntroCta => 'mulai sekarang';

  @override
  String get cleverPanelHeaderTitle => 'header';

  @override
  String get cleverPanelHeaderSubtitle =>
      'informasi akan ditampilkan pada header CV kamu sebagai detail kontak.';

  @override
  String get cleverPhoneField => 'nomor telepon';

  @override
  String get cleverTooltipBirthDate =>
      'beberapa lowongan punya persyaratan usia — AI tailoring memakai ini untuk mencocokkan kamu.';

  @override
  String get cleverTooltipGender =>
      'beberapa lowongan menyasar gender tertentu — AI tailoring memakai ini untuk mencocokkan kamu.';

  @override
  String cleverYearsOld(Object age) {
    return '$age tahun';
  }

  @override
  String get cleverGenderMale => 'pria';

  @override
  String get cleverGenderFemale => 'wanita';

  @override
  String get cleverGenderNone => 'none';

  @override
  String get cleverConfirmTitle => 'simpan perubahan?';

  @override
  String get cleverConfirmMessage =>
      'ada progres yang belum kamu simpan di profil kamu.';

  @override
  String get cleverConfirmSave => 'simpan draft';

  @override
  String get cleverConfirmDiscard => 'buang';

  @override
  String get cleverMethodTitle => 'pilih metode kamu';

  @override
  String get cleverMethodSubtitle =>
      'Pilih cara yang paling nyaman buat mengisi career Bank kamu.';

  @override
  String get cleverMethodScan => 'scan';

  @override
  String get cleverMethodScanDesc =>
      'import riwayat profesional dari draft cv lama kamu.';

  @override
  String get cleverMethodCerita => 'cerita';

  @override
  String get cleverMethodCeritaDesc =>
      'belum punya CV? ceritain semua riwayat profesional kamu';

  @override
  String get cleverScanSheetSubtitle =>
      'semua riwayat profesional akan diekstrak secara otomatis oleh AI.';

  @override
  String get cleverUploadPhoto => 'unggah foto';

  @override
  String get cleverUploadPhotoHint => 'gunakan kamera atau pilih dari galeri.';

  @override
  String get cleverUploadFile => 'unggah file';

  @override
  String get cleverUploadFileHint => 'pilih dokumen dari perangkat ini.';

  @override
  String get cleverExperienceSubtitle =>
      'masukkan semua pengalaman yang kamu miliki.';

  @override
  String get cleverListLabel => 'daftar';

  @override
  String get cleverEmptyTitle => 'masih kosong nih';

  @override
  String get cleverEmptyExperiencePrompt =>
      'yuk mulai tambahkan pengalaman kerja!';

  @override
  String get cleverSkip => 'lewati';

  @override
  String get cleverDeleteExperienceTitle => 'hapus pengalaman ini?';

  @override
  String get cleverConfirmDelete => 'hapus';

  @override
  String get cleverToggleType => 'ketik';

  @override
  String get cleverToggleDictate => 'dikte';

  @override
  String get cleverEducationSubtitle =>
      'tambahkan dan kelola riwayat pendidikan kamu di sini.';

  @override
  String get cleverEmptyEducationPrompt =>
      'yuk mulai tambahkan pendidikan kamu!';

  @override
  String get cleverDeleteEducationTitle => 'hapus pendidikan ini?';

  @override
  String get cleverCertificationSubtitle =>
      'tambahkan dan kelola sertifikasi kamu disini. mulai dari SIM hingga sertifikat profesional.';

  @override
  String get cleverEmptyCertificationPrompt =>
      'yuk mulai tambahkan sertifikasi kamu!';

  @override
  String get cleverDeleteCertificationTitle => 'hapus sertifikasi ini?';

  @override
  String get cleverEmptySkillsPrompt => 'yuk mulai tambahkan keahlian kamu!';

  @override
  String get cleverCompleteTitle => 'semua siap!';

  @override
  String get cleverCompleteSubtitle =>
      'profil kamu sudah lengkap.\nsekarang tinggal bikin CV pertamamu.';

  @override
  String get cleverCompleteSummary => 'ringkasan profil';

  @override
  String cleverCompleteProgress(int completed) {
    return '$completed dari 5';
  }

  @override
  String cleverCompleteCount(int count) {
    return '$count entri';
  }

  @override
  String get cleverCompleteRowHeader => 'header — nama, kontak, tanggal lahir';

  @override
  String get cleverCompleteFootnote =>
      'semua data bisa kamu ubah kapan saja di profil.';

  @override
  String get cleverImportingTitle => 'sedang mengimpor';

  @override
  String get cvDataExists => 'data cv sudah ada di profilmu.';

  @override
  String get cvImportedSuccess =>
      'cv berhasil diimport! mari lengkapi profilmu.';

  @override
  String get importCV => 'import cv';

  @override
  String get importCVMessage => 'pilih cara import cv kamu:';

  @override
  String get importCVTitle => 'import cv';

  @override
  String get importFailedMessage => 'gagal mengimport cv. coba lagi ya!';

  @override
  String get importFromCV => 'import dari cv';

  @override
  String importSuccessMessage(
    Object eduCount,
    Object expCount,
    Object skillsCount,
  ) {
    return 'cv berhasil diimport!\nditambahkan: $expCount pengalaman, $eduCount pendidikan, $skillsCount skill';
  }

  @override
  String get importSuccessTitle => 'import berhasil!';

  @override
  String get importSuccessSubtitle =>
      'berikut data yang kami temukan dari cv-mu:';

  @override
  String get importSuccessPersonalInfo => 'info personal terdeteksi';

  @override
  String importSuccessExperience(int count) {
    return '$count pengalaman';
  }

  @override
  String importSuccessEducation(int count) {
    return '$count pendidikan';
  }

  @override
  String importSuccessSkills(int count) {
    return '$count keahlian';
  }

  @override
  String importSuccessCertifications(int count) {
    return '$count sertifikasi';
  }

  @override
  String get importSuccessContinue => 'lanjutkan';

  @override
  String get importSuccessNoNewData => 'semua data sudah ada di profilmu.';

  @override
  String get jobExtractionFailed => 'gagal mengekstrak lowongan kerja';

  @override
  String get jobExtractionSuccess => 'lowongan kerja berhasil diekstrak!';

  @override
  String get noTextFound => 'tidak ada teks ditemukan dalam gambar';

  @override
  String get noTextFoundInCV => 'tidak ada teks yang ditemukan di cv';

  @override
  String get ocrReadingDocument => 'memindai gambar lowongan';

  @override
  String get ocrExtractingText => 'mengekstrak teks lowongan';

  @override
  String get ocrReadingVacancy => 'memilah posisi & perusahaan';

  @override
  String get ocrOrganizingData => 'mengisi form otomatis';

  @override
  String get scanJobPosting => 'pindai lowongan kerja';

  @override
  String get searchJob => 'cari folder...';

  @override
  String get cv => 'cv';

  @override
  String get aiAnalysisTitle => 'analisis ai';

  @override
  String get aiTailoringOptions => 'opsi penyesuaian ai';

  @override
  String get aiTailoringOptionsDesc => 'atur cara ai menyesuaikan cv kamu.';

  @override
  String get aiHelpCreateCV =>
      'ai bakal bantuin bikin cv yang pas banget buat tujuan ini.';

  @override
  String get aiTailoringReadingRequirements => 'meriset syarat lowongan';

  @override
  String get aiTailoringResearchingCompany => 'sedang meriset perusahaan';

  @override
  String get aiTailoringStudyingJobdesk => 'memetakan tanggung jawab';

  @override
  String get aiTailoringCheckingCareerBank => 'sedang melihat career bank';

  @override
  String get aiTailoringPickingRelevantHistory => 'memilih pengalaman relevan';

  @override
  String get aiTailoringRewritingDescriptions => 'menulis ulang deskripsi';

  @override
  String aiAnalysisScoreSentence(int met, int total) {
    return 'cocok dengan $met dari $total syarat';
  }

  @override
  String get cvDataLabel => 'data cv';

  @override
  String get reviewRowsHint =>
      'klik bagian di atas untuk lihat & atur detailnya';

  @override
  String reviewForJob(String jobTitle, String company) {
    return 'untuk lowongan $jobTitle di $company';
  }

  @override
  String reviewForJobTitleOnly(String jobTitle) {
    return 'untuk lowongan $jobTitle';
  }

  @override
  String usedCount(int count) {
    return '$count dipakai';
  }

  @override
  String fromBankCount(int count) {
    return '$count dari career bank';
  }

  @override
  String get sectionRowEmpty => 'belum ada data';

  @override
  String get summaryRowEmpty => 'belum ada ringkasan';

  @override
  String get analysisSheetLoadingTitle => 'sedang menganalisis';

  @override
  String get analysisSheetLoadingSubtitle =>
      'mencocokkan pengalaman, pendidikan, dan keahlian kamu dengan syarat lowongan ini';

  @override
  String get analysisSheetLoadingHint =>
      'biasanya cuma beberapa detik. kamu boleh lanjut ke review data tanpa menunggu.';

  @override
  String get analysisSkip => 'lewati analisis';

  @override
  String get analysisAcknowledge => 'mengerti';

  @override
  String get analysisCheckYoe => 'pengalaman';

  @override
  String get analysisCheckSkills => 'skill';

  @override
  String get analysisCheckLocation => 'lokasi';

  @override
  String get analysisCheckRelevance => 'relevansi';

  @override
  String get analysisCheckLevel => 'level';

  @override
  String get sectionSheetHintList =>
      'ketuk untuk lihat & edit · tahan untuk keluarkan dari daftar';

  @override
  String get contactSheetBankNote =>
      'perubahan di sini langsung disimpan ke career bank.';

  @override
  String get tambahTitle => 'tambah';

  @override
  String get tambahFromBank => 'dari career bank';

  @override
  String get tambahFromBankSubtitle =>
      'pilih dari data yang sudah ada di career bank kamu';

  @override
  String get tambahCreateNew => 'buat baru';

  @override
  String get tambahCreateNewSubtitle => 'isi manual, mulai dari data kosong';

  @override
  String get pickerSubtitle => 'pilih yang mau dipakai di cv ini';

  @override
  String pickerOpenerCount(int count) {
    return '$count entry belum dipakai · ketuk untuk pilih';
  }

  @override
  String get pickerAllUsed =>
      'semua data di career bank sudah dipakai di cv ini.';

  @override
  String get pickerEmptyBank =>
      'career bank kamu masih kosong untuk bagian ini.';

  @override
  String get removeFromCvTitle => 'keluarkan dari daftar cv?';

  @override
  String get removeFromCvAction => 'keluarkan';

  @override
  String get maxSkills => 'maksimal skill';

  @override
  String get honestAiFeedback => 'feedback ai jujur';

  @override
  String get honestAiFeedbackDesc => 'dapatkan saran yang tegas & kritis';

  @override
  String get conciseFormat => 'format ringkas';

  @override
  String get conciseFormatDesc => 'fokus pada singkat & dampak';

  @override
  String get cvOutputLanguage => 'bahasa output cv';

  @override
  String get cvOutputLanguageDesc =>
      'ai akan menulis konten cv kamu dalam bahasa ini';

  @override
  String get cvOutputLanguageAuto => 'otomatis';

  @override
  String get atsStandard => 'ats standard';

  @override
  String get autoFillFromMaster =>
      'data otomatis diisi dari master profile kamu';

  @override
  String get createCV => 'buat cv';

  @override
  String get creativeDesign => 'creative design';

  @override
  String get cvGeneratedSuccess => 'cv berhasil dibuat';

  @override
  String cvReadyMessage(Object jobTitle) {
    return 'cv $jobTitle anda sudah siap!';
  }

  @override
  String get generateCVFirst => 'buat cv pertama anda untuk melihatnya di sini';

  @override
  String get draftsEmptySubtitle =>
      'mulai bikin cv — draftnya bakal muncul di sini.';

  @override
  String get drafts => 'draf';

  @override
  String get exportPdf => 'eksport pdf';

  @override
  String get fetchingTemplates => 'memilih template terbaik';

  @override
  String get folderEmpty => 'folder kosong';

  @override
  String get includeProfilePhoto => 'sertakan foto profil';

  @override
  String get jobListScannerHint =>
      'nemu lowongan di sini? screenshot terus pake smart scanner kita buat rapihin data seketika!';

  @override
  String get locked => 'terkunci';

  @override
  String get loadingTemplatesBadge => 'memuat template';

  @override
  String get myCVs => 'cv saya';

  @override
  String get myDrafts => 'draft saya';

  @override
  String get navCareerBank => 'career bank';

  @override
  String get noDrafts => 'belum ada draft.';

  @override
  String get noMatchingPdfs => 'ga ada pdf yang cocok.';

  @override
  String get searchGeneratedCvs => 'cari cv yang dihasilkan...';

  @override
  String get premium => 'premium';

  @override
  String get previewTemplate => 'pratinjau template';

  @override
  String get reviewData => 'tinjau data';

  @override
  String get reviewedByAI => 'data & summary telah disesuaikan oleh ai';

  @override
  String get selectTemplate => 'pilih template';

  @override
  String templateLoadError(Object error) {
    return 'gagal memuat template: $error';
  }

  @override
  String get usingMasterPhoto => 'menggunakan foto master profile';

  @override
  String get viewDrafts => 'lihat draft';

  @override
  String get generateCvFree => 'buat cv';

  @override
  String get cvExport => 'ekspor cv';

  @override
  String freeExportsLeft(Object count) {
    return 'sisa $count ekspor gratis';
  }

  @override
  String get templateRequiresPhoto => 'template ini membutuhkan gambar';

  @override
  String get templateRequiresPhotoDesc =>
      'kamu memilih versi template dengan foto profil, tapi belum ada foto yang diunggah.';

  @override
  String get useStyleWithoutPhoto => 'gunakan versi template tanpa foto';

  @override
  String accountDeleteError(Object error) {
    return 'gagal menghapus akun: $error';
  }

  @override
  String get accountDeletedGoodbye => 'akun berhasil dihapus. sampai jumpa!';

  @override
  String get cleverUser => 'pengguna clever';

  @override
  String get bugReport => 'lapor bug';

  @override
  String get completeProfileFirst => 'lengkapi profil dulu untuk hasil terbaik';

  @override
  String get confirmDelete => 'konfirmasi penghapusan';

  @override
  String folderDeleteConfirm(int count, String title) {
    return 'yakin ingin menghapus $count draft di folder \'$title\'?';
  }

  @override
  String get contactSupport => 'hubungi support';

  @override
  String get noCompletedCVs => 'belum ada cv yang dihasilkan';

  @override
  String get deleteAccount => 'hapus akun';

  @override
  String get deleteAccountQuestion => 'hapus akun?';

  @override
  String get deleteAccountWarning =>
      'tindakan ini tidak dapat dibatalkan. semua data anda, termasuk cv yang dihasilkan dan langganan aktif, akan dihapus secara permanen.';

  @override
  String get editExperienceTitle => 'edit pengalaman';

  @override
  String get faqDataAnswer =>
      'data disimpan lokal. data ke ai hanya diproses sesaat dan tidak disimpan pihak ketiga.';

  @override
  String get faqDataQuestion => 'apakah data saya aman?';

  @override
  String get faqEditAnswer =>
      'pergi ke menu profile, edit bagian yang diinginkan, lalu simpan.';

  @override
  String get faqEditQuestion => 'bagaimana cara mengubah profil?';

  @override
  String get faqFreeAnswer =>
      'ya, fitur dasar gratis. kami mungkin menambahkan fitur premium nanti.';

  @override
  String get faqFreeQuestion => 'apakah cv master gratis?';

  @override
  String get faqPdfAnswer =>
      'tentu! setelah selesai, tekan tombol download/print pdf di preview.';

  @override
  String get faqPdfQuestion => 'bisa export ke pdf?';

  @override
  String get featureRequest => 'saran fitur';

  @override
  String get feedback => 'masukan';

  @override
  String get feedbackSubtitle =>
      'ceritakan pengalamanmu atau laporkan masalah.';

  @override
  String get message => 'pesan';

  @override
  String get recentTransactions => 'transaksi terakhir';

  @override
  String get recentPdfsEmptySubtitle => 'cv terbaru kamu akan muncul di sini.';

  @override
  String get recentPdfsEmptyTitle => 'belum ada cv terbaru';

  @override
  String get recentPdfsError => 'gagal memuat cv terbaru.';

  @override
  String get recentPdfsTitle => 'pdf terbaru';

  @override
  String relTimeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari lalu',
    );
    return '$_temp0';
  }

  @override
  String relTimeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jam lalu',
    );
    return '$_temp0';
  }

  @override
  String get relTimeJustNow => 'baru saja';

  @override
  String relTimeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menit lalu',
    );
    return '$_temp0';
  }

  @override
  String relTimeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minggu lalu',
    );
    return '$_temp0';
  }

  @override
  String get feedbackThanksMessage =>
      'masukan anda sangat berharga buat pengembangan clever.';

  @override
  String get frequentQuestions => 'pertanyaan umum';

  @override
  String get helpSupport => 'bantuan & dukungan';

  @override
  String get home => 'beranda';

  @override
  String homeGreeting(String userName) {
    return 'halo, $userName';
  }

  @override
  String get homeGreetingFallback => 'halo';

  @override
  String get howCanWeHelp => 'apa yang bisa kami bantu?';

  @override
  String get logOut => 'keluar';

  @override
  String get masterProfileUpdated => 'master profile berhasil diperbarui';

  @override
  String get noMatchingJobs => 'ga ada lowongan yang cocok.';

  @override
  String get notifChipAll => 'semua';

  @override
  String get notifChipUnread => 'belum dibaca';

  @override
  String get notifEmptySubtitle =>
      'notifikasi terbaru kamu akan muncul di sini.';

  @override
  String get notifEmptyTitle => 'belum ada notif terbaru';

  @override
  String get notifMarkAllRead => 'baca semua';

  @override
  String get notificationChannelCVDesc =>
      'notifikasi untuk update pembuatan cv';

  @override
  String get notificationChannelCVTitle => 'pembuatan cv';

  @override
  String get notificationChannelGeneralDesc => 'notifikasi aplikasi umum';

  @override
  String get notificationChannelGeneralTitle => 'peringatan umum';

  @override
  String get notificationNew => 'notifikasi baru';

  @override
  String get notifications => 'notifikasi';

  @override
  String get photoSettings => 'pengaturan foto';

  @override
  String photoUpdateError(String error) {
    return 'gagal mengunggah foto: $error';
  }

  @override
  String get photoUpdateSuccess => 'foto profil berhasil diperbarui!';

  @override
  String get profilePhotoExportTooltip =>
      'foto ini akan digunakan untuk setiap ekspor pdf yang menyertakan foto.';

  @override
  String get privacyPolicy => 'kebijakan privasi';

  @override
  String get proBadge => 'pro';

  @override
  String get profile => 'profil';

  @override
  String get profileEditNameSaved => 'nama diperbarui';

  @override
  String get profileEditNameTitle => 'edit nama';

  @override
  String get profileLanguageName => 'indonesia';

  @override
  String get profilePasswordResetSent => 'tautan reset dikirim ke email kamu';

  @override
  String get profileRowFeedback => 'umpan balik';

  @override
  String get profileRowHelpCenter => 'pusat bantuan';

  @override
  String get profileRowLanguage => 'bahasa';

  @override
  String get profileRowPassword => 'password';

  @override
  String get profileRowSubscription => 'langganan';

  @override
  String get profileRowTermsPrivacy => 'privasi dan ketentuan';

  @override
  String get profileSectionHelp => 'bantuan';

  @override
  String get profileSectionOthers => 'lainnya';

  @override
  String get profileSectionPreferences => 'preferensi';

  @override
  String get profileSectionSubscriptionAndSecurity => 'langganan dan keamanan';

  @override
  String get profileSettingsTitle => 'pengaturan';

  @override
  String get profileSavedSuccess =>
      'profil disimpan! bakal dipake buat cv-mu selanjutnya.';

  @override
  String get saveChangesMessage =>
      'Ada perubahan yang belum disimpan. Ingin simpan dulu sebelum keluar?';

  @override
  String get saveChangesTitle => 'Perubahan Belum Tersimpan';

  @override
  String get saveProfile => 'simpan profil';

  @override
  String get sendFeedback => 'kirim masukan';

  @override
  String get suggestionsBugs => 'saran & bug';

  @override
  String get termsOfService => 'syarat & ketentuan';

  @override
  String get wallet => 'premium';

  @override
  String get noTransactionsYet => 'belum ada transaksi';

  @override
  String get walletEmptySubtitle =>
      'transaksimu akan muncul di sini setelah kamu membeli atau menggunakan kredit';

  @override
  String get failedToLoadTransactions => 'gagal memuat transaksi';

  @override
  String get transactionHistory => 'riwayat transaksi';

  @override
  String get reviewPromptTitle => 'suka dengan CV barumu?';

  @override
  String get reviewPromptContent =>
      'dukunganmu bikin Clever tetap hidup. kalau kamu senang, ulasan singkat darimu sangat berarti buat kami!';

  @override
  String get reviewPromptPositive => 'ya, saya suka!';

  @override
  String get reviewPromptNegative => 'perlu diperbaiki';

  @override
  String get tutorialJobOcrTitle => 'scan lowongan kerja';

  @override
  String get tutorialJobOcrDesc =>
      'tau gak? ada fitur scan screenshot lowongan kerja buat kamu yang mager ngetik';

  @override
  String get tutorialDraftsTitle => 'draft kamu';

  @override
  String get tutorialDraftsDesc =>
      'kamu bisa edit draft kamu di sini dan export dengan desain lain kapan saja.';

  @override
  String get tutorialProfileTitle => 'profil master';

  @override
  String get tutorialProfileDesc =>
      'rutin update dan kelola master profile kamu disini biar bikin cv makin low effort!.';

  @override
  String get tutorialNext => 'lanjut';

  @override
  String get tutorialFinish => 'siap!';

  @override
  String get active => 'aktif';

  @override
  String get activePass => 'pass aktif';

  @override
  String get free => 'gratis';

  @override
  String get membershipStatus => 'status keanggotaan';

  @override
  String get subscriptionWarning =>
      'anda memiliki job hunter pass yang aktif. menghapus akun akan menghentikan akses anda segera dan tidak dapat dikembalikan.';

  @override
  String get jobHunterPass => 'job hunter pass';

  @override
  String get getJobHunterPassNow => 'berlangganan';

  @override
  String get paywallHeadline => 'Raih Pekerjaan Impianmu';

  @override
  String get bestValue => 'Nilai Terbaik';

  @override
  String get downsellHeadline => 'Butuh Buat Hari Ini Aja?';

  @override
  String get downsellCta => 'Coba Selama 24 Jam';

  @override
  String get downsellTrust => 'Tanpa perpanjangan otomatis · Sekali beli';

  @override
  String get noThanks => 'Tidak, terima kasih';

  @override
  String get paywallSimpleBenefit =>
      'akses semua fitur dan template secara unlimited. tanpa iklan';

  @override
  String get product24hTitle => 'Pass 24 Jam';

  @override
  String get product24hDesc => 'Akses penuh selama 24 jam';

  @override
  String get product3dTitle => 'Pass 3 Hari';

  @override
  String get product3dDesc => 'Akses penuh selama 3 hari';

  @override
  String get productWeeklyTitle => 'Mingguan';

  @override
  String productWeeklyDesc(String price) {
    return 'setara $price/hari';
  }

  @override
  String get productMonthlyTitle => 'Bulanan';

  @override
  String productMonthlyDesc(String price) {
    return 'setara $price/hari';
  }

  @override
  String get productYearlyTitle => 'Tahunan';

  @override
  String productYearlyDesc(String price) {
    return 'setara $price/hari';
  }

  @override
  String get productLifetimeTitle => 'Akses Selamanya';

  @override
  String get productLifetimeDesc => 'Sekali bayar · Selamanya';

  @override
  String get passLifetime => 'selamanya';

  @override
  String get activate => 'aktifkan';

  @override
  String subscriptionExpiryCount(String time) {
    return 'berakhir dalam $time';
  }

  @override
  String get upgradeNow => 'upgrade';

  @override
  String get deviceLimitReached =>
      'Batas perangkat tercapai. Ekspor gratis dibatasi 2 per perangkat.';

  @override
  String get lifetimeAccessActive => 'Akses Selamanya Aktif!';

  @override
  String get lifetimeAccessActiveDesc =>
      'Nikmati pembuatan CV tanpa batas dan template premium selamanya. Tidak perlu tindakan lebih lanjut.';

  @override
  String get upgradeToLifetime => 'Upgrade ke Akses Selamanya';

  @override
  String get upgradeToLifetimeDesc =>
      'Dapatkan akses tanpa batas selamanya dan hentikan tagihan berulang.';

  @override
  String get cancelRecurringWarning =>
      'Kamu masih memiliki langganan aktif. Konfirmasi sekarang untuk langsung beralih ke Akses Selamanya!';

  @override
  String get almostThere => 'sesaat lagi...';

  @override
  String analyzeProfileError(Object error) {
    return 'gagal menganalisis profil: $error';
  }

  @override
  String get category => 'kategori';

  @override
  String get created => 'dibuat';

  @override
  String get dateLabel => 'tanggal:';

  @override
  String get errorDetailsCopied => 'detail kesalahan disalin ke papan klip';

  @override
  String get fillDescriptionFirst =>
      'isi deskripsi dulu baru bisa di-rewrite ai!';

  @override
  String get fillJobTitle => 'isi judul pekerjaan dulu!';

  @override
  String get fillNameError => 'tolong isi nama lengkap dulu ya.';

  @override
  String get generated => 'pdf';

  @override
  String get getStarted => 'bangun master profile';

  @override
  String get jobDetailHint =>
      'paste deskripsi posisi, persyaratan, atau kualifikasi di sini...';

  @override
  String get jobDetailLabel => 'detail / kualifikasi (opsional)';

  @override
  String get messageDetail => 'pesan / detail';

  @override
  String get allFilter => 'semua';

  @override
  String get question => 'pertanyaan';

  @override
  String get rewrite => 'tulis ulang';

  @override
  String get rewriteAI => 'rewrite ai';

  @override
  String rewriteFailed(String error) {
    return 'gagal menulis ulang: $error';
  }

  @override
  String get sending => 'mengirim...';

  @override
  String get skillHint => 'contoh: flutter, leadership';

  @override
  String get technicalDetails => 'detail teknis';

  @override
  String get thankYou => 'terima kasih!';

  @override
  String get voiceListening => 'mendengarkan...';

  @override
  String get voiceProcessing => 'memproses...';

  @override
  String get voiceParseError => 'gagal memproses suara kamu. coba lagi ya.';

  @override
  String get voiceUseSuara => 'dikte AI';

  @override
  String get voiceAnalyzing => 'menganalisa...';

  @override
  String get voiceAlmostDone => 'hampir selesai...';

  @override
  String get voiceSpeechUnavailable =>
      'Layanan pengenalan suara tidak tersedia';

  @override
  String get legalVersionLine => 'Versi 1.0  ·  Berlaku 1 November 2026';

  @override
  String get legalPrivacyDocName => 'Kebijakan Privasi';

  @override
  String get legalTermsDocName => 'Syarat & Ketentuan';

  @override
  String get legalPrivacy01Label => 'Ringkasan';

  @override
  String get legalPrivacy01Title => 'Ringkasan dalam 30 detik';

  @override
  String get legalPrivacy01SlideTitle => 'Ringkasan dalam 30 detik';

  @override
  String get legalPrivacy01Summary =>
      'CleverCV memakai datamu untuk menyusun CV. Kami tidak menjualnya dan tidak mengirim CV-mu ke perekrut mana pun.';

  @override
  String get legalPrivacy01Body1 =>
      'CleverCV membantu kamu menyusun dan menyesuaikan CV dengan bantuan AI. Agar bisa bekerja, kami perlu tahu siapa kamu, apa pengalamanmu, dan CV seperti apa yang kamu inginkan.';

  @override
  String get legalPrivacy01Body2 =>
      'Yang kami lakukan: memakai data itu untuk membuat, menyimpan, dan mengekspor CV-mu; memproses pembayaran; menjaga layanan tetap aman; dan memahami bagian mana yang perlu diperbaiki.';

  @override
  String get legalPrivacy01Body3 =>
      'Yang tidak kami lakukan: kami tidak menjual data pribadimu, tidak memakai isi CV-mu untuk melatih model AI publik, dan tidak mengirim CV-mu ke perusahaan atau perekrut mana pun. Kamu yang memutuskan kapan dan ke mana CV dikirim.';

  @override
  String get legalPrivacy01Body4 =>
      'Kami memproses data berdasarkan UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi (“UU PDP”), dan menyiapkan praktik kami agar selaras dengan Peraturan Pemerintah No. 33 Tahun 2026 yang mulai berlaku 16 Januari 2027.';

  @override
  String get legalPrivacy02Label => 'Kendali data';

  @override
  String get legalPrivacy02Title => 'Siapa yang mengendalikan data kamu';

  @override
  String get legalPrivacy02SlideTitle => 'Siapa yang memegang datamu';

  @override
  String get legalPrivacy02Summary =>
      'Clever Labs adalah Pengendali Data Pribadi menurut UU PDP. Semua permintaan privasi lewat cvfast-contact@gmail.com.';

  @override
  String get legalPrivacy02Body1 =>
      'CleverCV dioperasikan oleh Clever Labs (“kami”). Dalam UU PDP, kami berperan sebagai Pengendali Data Pribadi: pihak yang menentukan tujuan dan cara pemrosesan data.';

  @override
  String get legalPrivacy02Body2 =>
      'Kontak untuk semua urusan privasi:\nEmail: cvfast-contact@gmail.com\nSubjek email yang disarankan: “Privasi CleverCV — [jenis permintaan]”';

  @override
  String get legalPrivacy02Body3 =>
      'Permintaan hak, pertanyaan, dan laporan insiden ditangani oleh tim privasi kami melalui alamat tersebut. Kami tidak memungut biaya untuk permintaan yang wajar.';

  @override
  String get legalPrivacy02Body4 =>
      'Batas yang perlu kamu tahu: saat dokumen ini diterbitkan, Clever Labs belum mencantumkan alamat badan usaha dan nomor registrasi penyelenggara sistem elektronik di halaman ini. Kami menandainya sebagai hal yang harus dilengkapi sebelum publikasi produksi dan tidak mengarangnya di sini.';

  @override
  String get legalPrivacy03Label => 'Data yang dikumpulkan';

  @override
  String get legalPrivacy03Title => 'Data apa yang kami kumpulkan';

  @override
  String get legalPrivacy03SlideTitle => 'Data apa yang kami ambil';

  @override
  String get legalPrivacy03Summary =>
      'Identitas akun, profil CV, transkrip, isi CV, dan data perangkat. Kami tidak mengambil kontak, SMS, atau lokasi GPS presisi.';

  @override
  String get legalPrivacy03Head1 => '3.1  Data yang kamu berikan langsung';

  @override
  String get legalPrivacy03List1Item1 => 'Identitas akun';

  @override
  String get legalPrivacy03List1Item1Detail =>
      'nama, alamat email, nomor telepon (jika kamu mengisi), dan foto profil.';

  @override
  String get legalPrivacy03List1Item2 => 'Data profil CV';

  @override
  String get legalPrivacy03List1Item2Detail =>
      'tanggal lahir, jenis kelamin, alamat/kota, ringkasan diri, pengalaman kerja, pendidikan, sertifikasi, keterampilan, bahasa, dan prestasi.';

  @override
  String get legalPrivacy03List1Item3 => 'Data akademik';

  @override
  String get legalPrivacy03List1Item3Detail =>
      'IPK, nilai mata kuliah, dan transkrip atau Kartu Hasil Studi (KHS) yang kamu unggah.';

  @override
  String get legalPrivacy03List1Item4 => 'Isi CV dan lowongan';

  @override
  String get legalPrivacy03List1Item4Detail =>
      'teks CV yang kamu tulis atau impor, deskripsi lowongan yang kamu tempel, dan hasil yang dihasilkan AI.';

  @override
  String get legalPrivacy03List1Item5 => 'Umpan balik';

  @override
  String get legalPrivacy03List1Item5Detail =>
      'jenis masukan, alamat kontak, dan isi pesan yang kamu kirim.';

  @override
  String get legalPrivacy03List1Item6 => 'Suara';

  @override
  String get legalPrivacy03List1Item6Detail =>
      'audio sementara saat kamu memakai fitur dikte. Audio diproses untuk diubah menjadi teks dan tidak kami simpan sebagai rekaman.';

  @override
  String get legalPrivacy03Head2 =>
      '3.2  Data yang terbentuk saat kamu memakai aplikasi';

  @override
  String get legalPrivacy03List2Item1 => 'Perangkat';

  @override
  String get legalPrivacy03List2Item1Detail =>
      'pengenal perangkat yang dibuat aplikasi (bukan IMEI atau nomor seri), model perangkat, versi sistem operasi, dan versi aplikasi.';

  @override
  String get legalPrivacy03List2Item2 => 'Aktivitas';

  @override
  String get legalPrivacy03List2Item2Detail =>
      'layar yang dibuka, langkah onboarding yang dilihat, interaksi dengan penawaran langganan, dan ekspor CV.';

  @override
  String get legalPrivacy03List2Item3 => 'Perkiraan lokasi';

  @override
  String get legalPrivacy03List2Item3Detail =>
      'kota dan negara yang diperkirakan dari alamat IP. Kami tidak meminta izin lokasi presisi (GPS).';

  @override
  String get legalPrivacy03List2Item4 => 'Notifikasi';

  @override
  String get legalPrivacy03List2Item4Detail =>
      'token perangkat untuk mengirim pemberitahuan.';

  @override
  String get legalPrivacy03List2Item5 => 'Pembelian';

  @override
  String get legalPrivacy03List2Item5Detail =>
      'produk yang dibeli, status langganan, dan riwayat transaksi. Nomor kartu dan data pembayaran penuh tidak pernah sampai ke kami; pembayaran diproses oleh Google Play atau App Store.';

  @override
  String get legalPrivacy03Head3 =>
      '3.3  Data yang kami terima dari pihak lain';

  @override
  String get legalPrivacy03List3Item1 => 'Google';

  @override
  String get legalPrivacy03List3Item1Detail =>
      'alamat email, nama, foto profil, dan pengenal akun saat kamu masuk dengan Google.';

  @override
  String get legalPrivacy03List3Item2 => 'Google Play / App Store';

  @override
  String get legalPrivacy03List3Item2Detail =>
      'konfirmasi pembelian dan status pengembalian dana.';

  @override
  String get legalPrivacy03List3Item3 => 'RevenueCat';

  @override
  String get legalPrivacy03List3Item3Detail =>
      'status hak akses langganan yang tersinkron dari toko aplikasi.';

  @override
  String get legalPrivacy03Head4 => '3.4  Data yang tidak kami ambil';

  @override
  String get legalPrivacy03Body1 =>
      'Kami tidak mengakses kontak, SMS, kalender, riwayat panggilan, file di perangkat selain yang kamu pilih sendiri, atau lokasi GPS presisi. Mikrofon hanya aktif selama kamu menekan tombol dikte.';

  @override
  String get legalPrivacy04Label => 'Dasar hukum';

  @override
  String get legalPrivacy04Title => 'Mengapa kami memproses data kamu';

  @override
  String get legalPrivacy04SlideTitle => 'Kenapa kami memprosesnya';

  @override
  String get legalPrivacy04Summary =>
      'Setiap pemrosesan punya dasar hukum: perjanjian, persetujuan, kewajiban hukum, dan kepentingan sah. Untuk data sensitif kami minta persetujuan.';

  @override
  String get legalPrivacy04Body1 =>
      'Setiap pemrosesan punya dasar hukum menurut Pasal 20 UU PDP. Ringkasnya:';

  @override
  String get legalPrivacy04List1Item1 =>
      'Membuat akun dan menyediakan layanan CV';

  @override
  String get legalPrivacy04List1Item1Detail =>
      'Dasar hukum: pelaksanaan perjanjian.';

  @override
  String get legalPrivacy04List1Item2 => 'Menyimpan draf dan riwayat CV';

  @override
  String get legalPrivacy04List1Item2Detail =>
      'Dasar hukum: pelaksanaan perjanjian.';

  @override
  String get legalPrivacy04List1Item3 =>
      'Menghasilkan dan menyunting CV dengan AI';

  @override
  String get legalPrivacy04List1Item3Detail =>
      'Dasar hukum: pelaksanaan perjanjian, dan persetujuan untuk data pribadi spesifik.';

  @override
  String get legalPrivacy04List1Item4 =>
      'Memproses pembayaran dan kewajiban pajak';

  @override
  String get legalPrivacy04List1Item4Detail =>
      'Dasar hukum: pelaksanaan perjanjian dan kewajiban hukum.';

  @override
  String get legalPrivacy04List1Item5 =>
      'Menjaga keamanan, mendeteksi penyalahgunaan, memperbaiki kesalahan';

  @override
  String get legalPrivacy04List1Item5Detail => 'Dasar hukum: kepentingan sah.';

  @override
  String get legalPrivacy04List1Item6 =>
      'Analitik produk untuk memperbaiki aplikasi';

  @override
  String get legalPrivacy04List1Item6Detail =>
      'Dasar hukum: kepentingan sah, dengan hak menolak.';

  @override
  String get legalPrivacy04List1Item7 => 'Iklan berhadiah';

  @override
  String get legalPrivacy04List1Item7Detail => 'Dasar hukum: persetujuan.';

  @override
  String get legalPrivacy04List1Item8 => 'Notifikasi push';

  @override
  String get legalPrivacy04List1Item8Detail =>
      'Dasar hukum: persetujuan, dapat dimatikan kapan saja.';

  @override
  String get legalPrivacy04List1Item9 => 'Menanggapi permintaan hukum yang sah';

  @override
  String get legalPrivacy04List1Item9Detail => 'Dasar hukum: kewajiban hukum.';

  @override
  String get legalPrivacy04Body2 =>
      'Data pribadi spesifik. Tanggal lahir, jenis kelamin, foto, nilai akademik, dan riwayat karier dapat tergolong data pribadi yang bersifat spesifik menurut UU PDP. Untuk data seperti ini kami mengandalkan persetujuanmu yang diberikan saat kamu mengisi formulir, dan kamu dapat menariknya kapan saja. Menarik persetujuan tidak membatalkan pemrosesan yang sudah dilakukan, tetapi kami akan berhenti memproses data tersebut untuk tujuan yang kamu tolak.';

  @override
  String get legalPrivacy04Body3 =>
      'Menolak atau menarik persetujuan. Kalau kamu menolak pemrosesan yang menjadi syarat layanan, sebagian fitur tidak bisa dipakai — misalnya kami tidak bisa membuat CV tanpa data pengalamanmu. Kami akan menjelaskan konsekuensinya saat kamu meminta.';

  @override
  String get legalPrivacy05Label => 'AI';

  @override
  String get legalPrivacy05Title => 'AI, dan apa yang terjadi pada tulisanmu';

  @override
  String get legalPrivacy05SlideTitle => 'Tulisanmu dan AI';

  @override
  String get legalPrivacy05Summary =>
      'Vertex AI menyusun dan menyunting CV. Google Cloud tidak memakai datamu untuk melatih model publik, tapi kesalahan AI tetap mungkin.';

  @override
  String get legalPrivacy05Body1 =>
      'Kami memakai Vertex AI dari Google Cloud (model Gemini) untuk menyusun CV, menyesuaikan CV dengan lowongan, dan mengekstrak informasi dari CV atau KHS.';

  @override
  String get legalPrivacy05List1Item1 => 'Yang dikirim ke model';

  @override
  String get legalPrivacy05List1Item1Detail =>
      'data profil yang relevan dengan permintaan, termasuk nama, alamat email, nomor telepon, tanggal lahir, jenis kelamin, tautan foto profil, riwayat pendidikan dan pekerjaan, teks CV, serta deskripsi lowongan.';

  @override
  String get legalPrivacy05List1Item2 => 'Konsekuensinya';

  @override
  String get legalPrivacy05List1Item2Detail =>
      'data pribadi spesifik bisa ikut terkirim. Saat ini kami belum memisahkan nama dan kontak secara otomatis sebelum mengirim permintaan ke model. Kami mencantumkan ini secara terbuka karena kamu berhak tahu, bukan karena kami menganggapnya ideal.';

  @override
  String get legalPrivacy05List1Item3 => 'Pelatihan model';

  @override
  String get legalPrivacy05List1Item3Detail =>
      'berdasarkan ketentuan Google Cloud untuk Vertex AI, konten yang kami kirim tidak dipakai untuk melatih model AI publik.';

  @override
  String get legalPrivacy05List1Item4 => 'Pencarian Google';

  @override
  String get legalPrivacy05List1Item4Detail =>
      'sebagian permintaan memakai fitur Google Search untuk mengambil konteks lowongan. Kueri turunan dari permintaanmu dapat dikirim ke Google Search dan dicatat dalam log hingga 3 hari. Fitur ini tidak dapat kami matikan per permintaan.';

  @override
  String get legalPrivacy05List1Item5 => 'Cache';

  @override
  String get legalPrivacy05List1Item5Detail =>
      'hasil AI disimpan sementara paling lama 24 jam agar permintaan berulang tidak diproses ulang dari awal.';

  @override
  String get legalPrivacy05List1Item6 => 'Keputusan otomatis';

  @override
  String get legalPrivacy05List1Item6Detail =>
      'kami tidak memakai hasil AI untuk mengambil keputusan otomatis yang berdampak hukum atau signifikan terhadapmu, seperti menolak lamaran kerja. Semua hasil AI adalah saran yang harus kamu periksa.';

  @override
  String get legalPrivacy05List1Item7 => 'Kesalahan AI';

  @override
  String get legalPrivacy05List1Item7Detail =>
      'model bahasa bisa menghasilkan informasi yang keliru, termasuk mengarang pengalaman atau angka. Kamu bertanggung jawab memeriksa CV sebelum mengirimkannya ke perekrut.';

  @override
  String get legalPrivacy06Label => 'Pihak ketiga';

  @override
  String get legalPrivacy06Title => 'Siapa lagi yang memproses data kamu';

  @override
  String get legalPrivacy06SlideTitle => 'Siapa lagi yang ikut memproses';

  @override
  String get legalPrivacy06Summary =>
      'Firebase, Vertex AI, PostHog, RevenueCat, AdMob, dan ipapi.co memproses data atas instruksi kami, bukan untuk tujuan mereka sendiri.';

  @override
  String get legalPrivacy06Body1 =>
      'Kami memakai penyedia layanan yang memproses data atas nama kami (prosesor). Mereka hanya boleh memproses data sesuai instruksi kami dan tidak boleh memakainya untuk tujuan sendiri.';

  @override
  String get legalPrivacy06List1Item1 =>
      'Google Firebase (Authentication, Firestore, Cloud Storage, Cloud Messaging)';

  @override
  String get legalPrivacy06List1Item1Detail =>
      'Untuk apa: akun, basis data, berkas CV, notifikasi.\nData utama: identitas, profil, CV, token perangkat.';

  @override
  String get legalPrivacy06List1Item2 => 'Google Cloud Vertex AI';

  @override
  String get legalPrivacy06List1Item2Detail =>
      'Untuk apa: pembuatan dan penyuntingan CV.\nData utama: profil, teks CV, deskripsi lowongan.';

  @override
  String get legalPrivacy06List1Item3 => 'Google Cloud Storage';

  @override
  String get legalPrivacy06List1Item3Detail =>
      'Untuk apa: menyimpan foto profil dan berkas CV.\nData utama: foto, berkas PDF.';

  @override
  String get legalPrivacy06List1Item4 => 'PostHog';

  @override
  String get legalPrivacy06List1Item4Detail =>
      'Untuk apa: analitik penggunaan.\nData utama: peristiwa layar, perangkat, judul lowongan yang dicari.';

  @override
  String get legalPrivacy06List1Item5 => 'RevenueCat';

  @override
  String get legalPrivacy06List1Item5Detail =>
      'Untuk apa: mengelola status langganan.\nData utama: pengenal pengguna, produk, status pembelian.';

  @override
  String get legalPrivacy06List1Item6 => 'Google AdMob';

  @override
  String get legalPrivacy06List1Item6Detail =>
      'Untuk apa: iklan berhadiah di versi gratis.\nData utama: pengenal iklan, interaksi iklan.';

  @override
  String get legalPrivacy06List1Item7 => 'Google ML Kit';

  @override
  String get legalPrivacy06List1Item7Detail =>
      'Untuk apa: membaca teks dari gambar CV/KHS.\nData utama: gambar diproses di perangkat, tidak dikirim ke Google.';

  @override
  String get legalPrivacy06List1Item8 => 'ipapi.co (Kloudend, Inc.)';

  @override
  String get legalPrivacy06List1Item8Detail =>
      'Untuk apa: memperkirakan kota/negara dari IP.\nData utama: alamat IP.';

  @override
  String get legalPrivacy06List1Item9 => 'Google Sheets';

  @override
  String get legalPrivacy06List1Item9Detail =>
      'Untuk apa: menerima umpan balik yang kamu kirim.\nData utama: jenis masukan, kontak, isi pesan.';

  @override
  String get legalPrivacy06List1Item10 =>
      'Pengenal suara sistem (Google/Apple)';

  @override
  String get legalPrivacy06List1Item10Detail =>
      'Untuk apa: mengubah ucapan menjadi teks.\nData utama: audio sementara.';

  @override
  String get legalPrivacy06Body2 =>
      'Yang tidak kami lakukan: kami tidak menjual data pribadi, tidak membagikan isi CV ke jaringan perekrut, dan tidak mengizinkan penyedia iklan membaca isi CV-mu.';

  @override
  String get legalPrivacy06Body3 =>
      'Tautan pihak ketiga. Aplikasi dapat membuka tautan ke situs lain, misalnya situs lowongan atau kebijakan toko aplikasi. Situs tersebut punya kebijakan privasi sendiri yang tidak kami kendalikan.';

  @override
  String get legalPrivacy07Label => 'Transfer internasional';

  @override
  String get legalPrivacy07Title => 'Data yang keluar dari Indonesia';

  @override
  String get legalPrivacy07SlideTitle => 'Data yang keluar dari Indonesia';

  @override
  String get legalPrivacy07Summary =>
      'Data disimpan di Amerika Serikat dan wilayah lain. Transfer mengikuti Pasal 56 UU PDP, dengan klausul kontraktual standar untuk EEA dan UK.';

  @override
  String get legalPrivacy07Body1 =>
      'Sebagian besar data disimpan dan diproses di Amerika Serikat dan wilayah lain tempat Google Cloud, PostHog, RevenueCat, dan AdMob beroperasi.';

  @override
  String get legalPrivacy07Body2 =>
      'Dasar transfer mengikuti Pasal 56 UU PDP: kami memastikan penerima terikat perjanjian pemrosesan data yang memberi tingkat pelindungan setara, termasuk klausul kontraktual standar Uni Eropa (SCC) untuk pengguna di EEA dan UK.';

  @override
  String get legalPrivacy07Body3 =>
      'Risiko yang jujur: hukum negara lain dapat meminta akses data. Kami memilih penyedia yang menolak permintaan tanpa dasar hukum yang sah dan mempublikasikan laporan transparansi, tetapi kami tidak bisa menjanjikan bahwa permintaan tersebut tidak akan pernah terjadi.';

  @override
  String get legalPrivacy07Body4 =>
      'Kamu dapat meminta informasi lebih lanjut tentang pengamanan transfer melalui kontak privasi.';

  @override
  String get legalPrivacy08Label => 'Retensi';

  @override
  String get legalPrivacy08Title => 'Berapa lama kami menyimpannya';

  @override
  String get legalPrivacy08SlideTitle => 'Berapa lama kami menyimpannya';

  @override
  String get legalPrivacy08Summary =>
      'Cache AI maksimal 24 jam, log server 30 hari, analitik 12 bulan. Setelah itu data dihapus atau dimusnahkan.';

  @override
  String get legalPrivacy08List1Item1 => 'Akun dan profil';

  @override
  String get legalPrivacy08List1Item1Detail =>
      'Selama akun aktif, dihapus saat akun dihapus.';

  @override
  String get legalPrivacy08List1Item2 => 'CV tersimpan dan draf di server';

  @override
  String get legalPrivacy08List1Item2Detail =>
      'Sampai kamu hapus sendiri atau akun dihapus.';

  @override
  String get legalPrivacy08List1Item3 =>
      'Berkas CV dan foto di penyimpanan objek';

  @override
  String get legalPrivacy08List1Item3Detail =>
      'Sampai kamu hapus sendiri atau akun dihapus.';

  @override
  String get legalPrivacy08List1Item4 => 'Cache hasil AI';

  @override
  String get legalPrivacy08List1Item4Detail => 'Maksimal 24 jam.';

  @override
  String get legalPrivacy08List1Item5 => 'Catatan status pemrosesan';

  @override
  String get legalPrivacy08List1Item5Detail => 'Maksimal 30 hari.';

  @override
  String get legalPrivacy08List1Item6 => 'Log server';

  @override
  String get legalPrivacy08List1Item6Detail => 'Maksimal 30 hari.';

  @override
  String get legalPrivacy08List1Item7 => 'Data analitik';

  @override
  String get legalPrivacy08List1Item7Detail => 'Maksimal 12 bulan.';

  @override
  String get legalPrivacy08List1Item8 => 'Umpan balik yang kamu kirim';

  @override
  String get legalPrivacy08List1Item8Detail => 'Maksimal 24 bulan.';

  @override
  String get legalPrivacy08List1Item9 => 'Data transaksi dan pajak';

  @override
  String get legalPrivacy08List1Item9Detail =>
      '10 tahun, sesuai kewajiban hukum.';

  @override
  String get legalPrivacy08List1Item10 =>
      'Data iklan dan langganan di sisi penyedia';

  @override
  String get legalPrivacy08List1Item10Detail =>
      'Mengikuti kebijakan penyedia masing-masing.';

  @override
  String get legalPrivacy08Body1 =>
      'Setelah masa simpan berakhir, kami menghapus atau memusnahkan data dan memberitahukannya kepadamu sesuai Pasal 45 UU PDP.';

  @override
  String get legalPrivacy08CalloutTitle => 'Yang masih perlu diperbaiki';

  @override
  String get legalPrivacy08CalloutBody =>
      'Draf yang tersimpan di server dan catatan penggunaan perangkat belum selalu ikut terhapus saat akun dihapus. Kami mencantumkan ini di matriks kepatuhan internal sebagai pekerjaan yang harus selesai sebelum rilis, dan tidak mengklaim sebaliknya di sini.';

  @override
  String get legalPrivacy09Label => 'Hak pengguna';

  @override
  String get legalPrivacy09Title => 'Hak kamu';

  @override
  String get legalPrivacy09SlideTitle => 'Hak kamu atas datamu';

  @override
  String get legalPrivacy09Summary =>
      'Kamu berhak mengakses, memperbaiki, menghapus, menarik persetujuan, dan mengadu ke Komdigi. Kami menjawab dalam 3×24 jam.';

  @override
  String get legalPrivacy09Body1 => 'Sebagai Subjek Data Pribadi, kamu berhak:';

  @override
  String get legalPrivacy09List1Item1 =>
      'Mendapat informasi tentang identitas kami, tujuan pemrosesan, dan pihak yang menerima data.';

  @override
  String get legalPrivacy09List1Item2 =>
      'Mengakses dan mendapat salinan data pribadimu.';

  @override
  String get legalPrivacy09List1Item3 =>
      'Memperbaiki data yang tidak akurat — kami tindak lanjuti paling lambat 3 × 24 jam sejak permintaan diterima.';

  @override
  String get legalPrivacy09List1Item4 =>
      'Menghapus data dan berhenti berlangganan pemrosesan.';

  @override
  String get legalPrivacy09List1Item5 => 'Menarik persetujuan kapan saja.';

  @override
  String get legalPrivacy09List1Item6 =>
      'Membatasi atau menolak pemrosesan tertentu.';

  @override
  String get legalPrivacy09List1Item7 =>
      'Memindahkan data yang kamu berikan dalam format yang dapat dibaca mesin.';

  @override
  String get legalPrivacy09List1Item8 =>
      'Mengajukan keberatan atas pemrosesan berbasis kepentingan sah.';

  @override
  String get legalPrivacy09List1Item9 =>
      'Mengadu ke lembaga pengawas pelindungan data pribadi di Indonesia, saat ini Kementerian Komunikasi dan Digital (Komdigi).';

  @override
  String get legalPrivacy09Body2 =>
      'Cara meminta: kirim email ke cvfast-contact@gmail.com dengan subjek “Privasi CleverCV — [jenis permintaan]”. Kami akan meminta bukti identitas secukupnya untuk memastikan data tidak diberikan kepada orang yang salah.';

  @override
  String get legalPrivacy09Body3 =>
      'Waktu tanggapan: 3 × 24 jam untuk perbaikan data, dan paling lambat 14 hari kerja untuk permintaan lain. Kalau kami butuh waktu lebih, kami akan memberi tahu alasannya.';

  @override
  String get legalPrivacy09Body4 =>
      'Pengguna di EEA dan UK. Kamu juga berhak berdasarkan GDPR dan UK GDPR untuk mengakses, memperbaiki, menghapus, membatasi, memindahkan data, menolak pemrosesan, dan mengajukan keluhan ke otoritas pelindungan data di negara tempatmu tinggal. Kami menanggapi permintaan GDPR dalam 1 bulan. Kami tidak melakukan pengambilan keputusan otomatis yang berdampak signifikan terhadapmu.';

  @override
  String get legalPrivacy10Label => 'Keamanan';

  @override
  String get legalPrivacy10Title => 'Bagaimana kami menjaga keamanan';

  @override
  String get legalPrivacy10SlideTitle => 'Cara kami menjaganya';

  @override
  String get legalPrivacy10Summary =>
      'Enkripsi saat transit, akses terbatas, dan log. Kalau terjadi kebocoran, kami memberi tahu kamu paling lambat 3×24 jam.';

  @override
  String get legalPrivacy10List1Item1 =>
      'Data berpindah melalui koneksi terenkripsi (TLS).';

  @override
  String get legalPrivacy10List1Item2 =>
      'Data disimpan pada layanan yang mengenkripsi penyimpanan saat istirahat (encryption at rest).';

  @override
  String get legalPrivacy10List1Item3 =>
      'Akses ke basis data dibatasi melalui aturan keamanan Firebase dan otentikasi server.';

  @override
  String get legalPrivacy10List1Item4 =>
      'Hanya personel yang membutuhkan akses yang dapat membuka data produksi.';

  @override
  String get legalPrivacy10List1Item5 =>
      'Kami mencatat aktivitas sistem untuk mendeteksi penyalahgunaan.';

  @override
  String get legalPrivacy10Body1 =>
      'Kalau terjadi kegagalan pelindungan data, kami akan memberi tahu kamu dan lembaga pengawas secara tertulis paling lambat 3 × 24 jam sejak diketahui, sesuai Pasal 46 UU PDP, dan menjelaskan data apa yang terdampak serta langkah yang bisa kamu ambil.';

  @override
  String get legalPrivacy10Body2 =>
      'Peranmu: jaga kerahasiaan kata sandi, aktifkan kunci layar perangkat, dan jangan membagikan tautan CV yang bersifat pribadi. Kalau kamu menduga akunmu diambil alih, hubungi kami segera.';

  @override
  String get legalPrivacy11Label => 'Usia minimum';

  @override
  String get legalPrivacy11Title => 'Pengguna di bawah 18 tahun';

  @override
  String get legalPrivacy11SlideTitle => 'Kalau kamu di bawah 18';

  @override
  String get legalPrivacy11Summary =>
      'Minimal 13 tahun. Di bawah 18 tahun butuh izin orang tua atau wali, dan orang tua ikut bertanggung jawab.';

  @override
  String get legalPrivacy11List1Item1 =>
      'CleverCV ditujukan untuk pengguna berusia 13 tahun ke atas.';

  @override
  String get legalPrivacy11List1Item2 =>
      'Jika kamu berusia di bawah 18 tahun, kamu hanya boleh memakai CleverCV dengan persetujuan orang tua atau wali, sesuai Pasal 25 UU PDP. Persetujuan itu mencakup pemrosesan data pribadi spesifik seperti tanggal lahir, foto, dan nilai akademik.';

  @override
  String get legalPrivacy11List1Item3 =>
      'Anak di bawah 13 tahun tidak boleh memakai layanan ini.';

  @override
  String get legalPrivacy11List1Item4 =>
      'Di Uni Eropa, batas usia persetujuan digital adalah 16 tahun, kecuali hukum negara anggota menetapkannya lebih rendah, tidak kurang dari 13 tahun.';

  @override
  String get legalPrivacy11List1Item5 =>
      'Jika kami mengetahui bahwa data anak di bawah 13 tahun dikumpulkan tanpa dasar yang sah, kami akan menghapusnya.';

  @override
  String get legalPrivacy11CalloutTitle => 'Yang perlu diperbaiki';

  @override
  String get legalPrivacy11CalloutBody =>
      'Aplikasi belum memiliki gerbang verifikasi usia. Kami mencantumkannya sebagai penghalang rilis, bukan sebagai kontrol yang sudah berjalan.';

  @override
  String get legalPrivacy12Label => 'Versi dokumen';

  @override
  String get legalPrivacy12Title => 'Perubahan, versi, dan kontak';

  @override
  String get legalPrivacy12SlideTitle => 'Versi dan perubahan';

  @override
  String get legalPrivacy12Summary =>
      'Perubahan material kami beritahukan sebelum berlaku. Versi dan tanggal efektif selalu tampil di aplikasi.';

  @override
  String get legalPrivacy12List1Item1 =>
      'Setiap versi punya nomor dan tanggal berlaku. Versi saat ini: 1.0, berlaku 1 November 2026.';

  @override
  String get legalPrivacy12List1Item2 =>
      'Perubahan material akan diberitahukan di aplikasi paling lambat 14 hari sebelum berlaku, kecuali perubahan yang diwajibkan hukum.';

  @override
  String get legalPrivacy12List1Item3 =>
      'Versi lama dapat diminta melalui kontak privasi.';

  @override
  String get legalPrivacy12List1Item4 =>
      'Melanjutkan penggunaan setelah tanggal berlaku berarti kamu menerima versi terbaru. Kalau kamu tidak setuju, kamu dapat berhenti memakai layanan dan menghapus akun.';

  @override
  String get legalPrivacy12Body1 => 'Kontak: cvfast-contact@gmail.com';

  @override
  String get legalPrivacy12Head1 => 'Rujukan hukum';

  @override
  String get legalPrivacy12List2Item1 =>
      'UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi — peraturan.bpk.go.id/Details/229798/uu-no-27-tahun-2022';

  @override
  String get legalPrivacy12List2Item2 =>
      'PP No. 33 Tahun 2026 tentang Peraturan Pelaksanaan UU PDP — berlaku 16 Januari 2027';

  @override
  String get legalPrivacy12List2Item3 =>
      'UU No. 1 Tahun 2024 tentang Perubahan Kedua UU ITE — peraturan.bpk.go.id/Details/274494';

  @override
  String get legalPrivacy12List2Item4 =>
      'UU No. 8 Tahun 1999 tentang Perlindungan Konsumen, Pasal 18';

  @override
  String get legalTerms01Label => 'Ringkasan';

  @override
  String get legalTerms01Title => 'Ringkasan';

  @override
  String get legalTerms01SlideTitle => 'Sebelum kamu mulai';

  @override
  String get legalTerms01Summary =>
      'CleverCV alat bantu menulis CV, bukan agen rekrutmen. Kami tidak menjanjikan pekerjaan, dan AI bisa salah.';

  @override
  String get legalTerms01List1Item1 =>
      'CleverCV adalah alat bantu menulis dan menyesuaikan CV dengan AI. Kami bukan agen rekrutmen, bukan perusahaan penempatan kerja, dan tidak menjanjikan pekerjaan.';

  @override
  String get legalTerms01List1Item2 =>
      'Kamu memiliki isi CV-mu. Kami hanya memprosesnya untuk menjalankan layanan.';

  @override
  String get legalTerms01List1Item3 =>
      'Sebagian fitur berbayar. Harga dan ketentuan pembelian ditampilkan di Google Play atau App Store sebelum kamu membayar.';

  @override
  String get legalTerms01List1Item4 =>
      'AI bisa salah. Periksa setiap CV sebelum dikirim ke perekrut.';

  @override
  String get legalTerms01List1Item5 =>
      'Kamu dapat menghapus akun kapan saja dari dalam aplikasi.';

  @override
  String get legalTerms02Label => 'Definisi';

  @override
  String get legalTerms02Title => 'Definisi';

  @override
  String get legalTerms02SlideTitle => 'Istilah yang kami pakai';

  @override
  String get legalTerms02Summary =>
      'Layanan, Akun, Konten Kamu, Keluaran AI, Job Hunter Pass, dan Toko Aplikasi punya arti khusus di dokumen ini.';

  @override
  String get legalTerms02List1Item1 => 'Layanan';

  @override
  String get legalTerms02List1Item1Detail =>
      'aplikasi CleverCV, situs, dan fitur yang kami sediakan.';

  @override
  String get legalTerms02List1Item2 => 'Akun';

  @override
  String get legalTerms02List1Item2Detail =>
      'akses yang kamu buat dengan email, kata sandi, atau akun Google.';

  @override
  String get legalTerms02List1Item3 => 'Konten Kamu';

  @override
  String get legalTerms02List1Item3Detail =>
      'teks, data, foto, dan berkas yang kamu masukkan, termasuk isi CV, riwayat pekerjaan, dan deskripsi lowongan.';

  @override
  String get legalTerms02List1Item4 => 'Keluaran AI';

  @override
  String get legalTerms02List1Item4Detail =>
      'teks yang dihasilkan model bahasa berdasarkan permintaanmu.';

  @override
  String get legalTerms02List1Item5 => 'Job Hunter Pass';

  @override
  String get legalTerms02List1Item5Detail =>
      'paket akses berbayar dengan durasi tertentu.';

  @override
  String get legalTerms02List1Item6 => 'Toko Aplikasi';

  @override
  String get legalTerms02List1Item6Detail =>
      'Google Play Store atau Apple App Store.';

  @override
  String get legalTerms03Label => 'Akun';

  @override
  String get legalTerms03Title => 'Akun dan kelayakan';

  @override
  String get legalTerms03SlideTitle => 'Akun dan kelayakan';

  @override
  String get legalTerms03Summary =>
      'Minimal 13 tahun, data harus akurat, dan kamu menjaga kerahasiaan akunmu.';

  @override
  String get legalTerms03List1Item1 =>
      'Kamu harus berusia minimal 13 tahun. Jika kamu berusia di bawah 18 tahun, kamu hanya boleh memakai Layanan dengan persetujuan orang tua atau wali, dan orang tua atau wali tersebut ikut bertanggung jawab atas penggunaanmu.';

  @override
  String get legalTerms03List1Item2 =>
      'Kamu wajib memberikan informasi yang akurat dan menjaganya tetap benar. CV yang dibuat dari data palsu adalah tanggung jawabmu.';

  @override
  String get legalTerms03List1Item3 =>
      'Satu orang sebaiknya menggunakan satu akun. Kamu bertanggung jawab menjaga kerahasiaan kata sandi dan perangkatmu.';

  @override
  String get legalTerms03List1Item4 =>
      'Kamu bertanggung jawab atas semua aktivitas yang terjadi melalui Akunmu. Beri tahu kami segera jika mencurigai akses tanpa izin.';

  @override
  String get legalTerms03List1Item5 =>
      'Kami dapat meminta verifikasi tambahan jika terdapat indikasi penyalahgunaan, penipuan, atau pelanggaran syarat ini.';

  @override
  String get legalTerms04Label => 'Layanan';

  @override
  String get legalTerms04Title => 'Layanan yang kami sediakan';

  @override
  String get legalTerms04SlideTitle => 'Layanan yang kami sediakan';

  @override
  String get legalTerms04Summary =>
      'Menyusun, menyesuaikan, dan mengekspor CV — tanpa jaminan ketersediaan atau hasil seleksi kerja.';

  @override
  String get legalTerms04Body1 => 'CleverCV membantu kamu:';

  @override
  String get legalTerms04List1Item1 =>
      'menyusun CV dari data profil, impor CV lama, atau unggahan transkrip;';

  @override
  String get legalTerms04List1Item2 =>
      'menyesuaikan CV dengan deskripsi lowongan tertentu;';

  @override
  String get legalTerms04List1Item3 =>
      'memilih templat dan mengekspor CV ke PDF;';

  @override
  String get legalTerms04List1Item4 => 'menyimpan draf dan riwayat CV;';

  @override
  String get legalTerms04List1Item5 =>
      'membeli akses tambahan melalui Job Hunter Pass.';

  @override
  String get legalTerms04Head1 => 'Yang tidak kami janjikan:';

  @override
  String get legalTerms04List2Item1 =>
      'ketersediaan tanpa gangguan. Kami dapat melakukan pemeliharaan, dan fitur dapat berubah atau dihentikan;';

  @override
  String get legalTerms04List2Item2 =>
      'hasil seleksi kerja dalam bentuk apa pun;';

  @override
  String get legalTerms04List2Item3 =>
      'bahwa Keluaran AI bebas dari kesalahan atau cocok untuk posisi tertentu;';

  @override
  String get legalTerms04List2Item4 =>
      'bahwa templat tertentu akan tersedia selamanya.';

  @override
  String get legalTerms04Body2 =>
      'Fitur uji coba. Sebagian fitur dapat ditandai sebagai beta. Fitur beta bisa berubah atau dihentikan tanpa pemberitahuan panjang, dan kami akan berusaha memberi tahu sebelum menghentikannya secara permanen.';

  @override
  String get legalTerms05Label => 'AI';

  @override
  String get legalTerms05Title => 'AI dan Keluaran AI';

  @override
  String get legalTerms05SlideTitle => 'AI dan Keluaran AI';

  @override
  String get legalTerms05Summary =>
      'Keluaran AI bisa salah dan bukan nasihat profesional. Periksa setiap hasil sebelum dipakai.';

  @override
  String get legalTerms05List1Item1 =>
      'Keluaran AI dihasilkan secara otomatis dan bisa salah, termasuk mengarang pengalaman, angka, atau sertifikasi. Kamu wajib memeriksa dan menyuntingnya sebelum digunakan.';

  @override
  String get legalTerms05List1Item2 =>
      'Keluaran AI bukan nasihat hukum, pajak, imigrasi, atau karier profesional. Untuk keputusan penting, konsultasikan dengan manusia yang kompeten.';

  @override
  String get legalTerms05List1Item3 =>
      'Kami tidak menggunakan hasil AI untuk membuat keputusan otomatis yang berdampak hukum terhadapmu, misalnya menolak akses atau menetapkan skor kelayakan kerja.';

  @override
  String get legalTerms05List1Item4 =>
      'Kamu tidak boleh mengandalkan CleverCV sebagai satu-satunya sumber kebenaran atas riwayat hidupmu. Data yang kamu masukkan harus dapat kamu buktikan jika perekrut memintanya.';

  @override
  String get legalTerms05List1Item5 =>
      'Kami dapat membatasi jumlah permintaan AI per akun untuk menjaga kestabilan layanan dan mencegah penyalahgunaan.';

  @override
  String get legalTerms06Label => 'Langganan';

  @override
  String get legalTerms06Title =>
      'Langganan, pembayaran, dan pengembalian dana';

  @override
  String get legalTerms06SlideTitle => 'Langganan dan dana kembali';

  @override
  String get legalTerms06Summary =>
      'Harga tampil di Google Play atau App Store. Pembatalan lewat toko. Hakmu menurut hukum Indonesia tetap berlaku.';

  @override
  String get legalTerms06List1Item1 => 'Harga';

  @override
  String get legalTerms06List1Item1Detail =>
      'Harga Job Hunter Pass ditampilkan di Toko Aplikasi sebelum pembelian, dalam mata uang yang berlaku di akunmu. Kami tidak menetapkan atau menagih pembayaran secara langsung.';

  @override
  String get legalTerms06List1Item2 => 'Penagihan';

  @override
  String get legalTerms06List1Item2Detail =>
      'Pembayaran diproses oleh Google Play atau Apple App Store sesuai ketentuan mereka. Langganan berulang diperpanjang otomatis sampai kamu membatalkannya melalui Toko Aplikasi, paling lambat sesuai tenggat yang ditetapkan toko (umumnya 24 jam sebelum periode berikutnya).';

  @override
  String get legalTerms06List1Item3 => 'Pembatalan';

  @override
  String get legalTerms06List1Item3Detail =>
      'Kamu dapat membatalkan kapan saja melalui pengaturan langganan di Toko Aplikasi. Pembatalan menghentikan perpanjangan berikutnya; akses tetap berjalan sampai akhir periode yang sudah dibayar.';

  @override
  String get legalTerms06List1Item4 => 'Pengembalian dana';

  @override
  String get legalTerms06List1Item4Detail =>
      'Permintaan pengembalian dana diajukan melalui Toko Aplikasi sesuai kebijakan mereka. Hakmu menurut hukum Indonesia tetap berlaku dan tidak dikurangi oleh syarat ini, termasuk hak atas barang atau jasa yang tidak sesuai dengan yang dijanjikan.';

  @override
  String get legalTerms06List1Item5 => 'Perubahan harga';

  @override
  String get legalTerms06List1Item5Detail =>
      'Kami dapat mengubah harga untuk periode berikutnya. Perubahan tidak berlaku surut dan akan ditampilkan di Toko Aplikasi sebelum kamu membayar.';

  @override
  String get legalTerms06List1Item6 =>
      'Penghapusan akun dengan langganan aktif';

  @override
  String get legalTerms06List1Item6Detail =>
      'Menghapus akun akan menghilangkan akses ke sisa periode yang sudah dibayar. Aplikasi akan memperingatkanmu sebelum melanjutkan. Pengembalian dana mengikuti kebijakan Toko Aplikasi dan hukum yang berlaku.';

  @override
  String get legalTerms07Label => 'Konten Kamu';

  @override
  String get legalTerms07Title => 'Konten Kamu';

  @override
  String get legalTerms07SlideTitle => 'Konten Kamu';

  @override
  String get legalTerms07Summary =>
      'Kamu tetap pemilik isi CV-mu. Kami hanya memprosesnya untuk menjalankan layanan.';

  @override
  String get legalTerms07Body1 =>
      'Kamu tetap memiliki Konten Kamu. Kami tidak mengklaim kepemilikan atas isi CV, riwayat pekerjaan, atau berkas yang kamu unggah.';

  @override
  String get legalTerms07List1Item1 => 'Lisensi terbatas';

  @override
  String get legalTerms07List1Item1Detail =>
      'Kamu memberi kami lisensi non-eksklusif untuk menyimpan, menyalin, mengirim ke penyedia pemrosesan, dan menampilkan Konten Kamu hanya untuk menjalankan Layanan. Lisensi ini berakhir saat kamu menghapus konten atau akun, kecuali salinan yang wajib kami simpan menurut hukum.';

  @override
  String get legalTerms07List1Item2 => 'Jaminan hak';

  @override
  String get legalTerms07List1Item2Detail =>
      'Kamu menyatakan bahwa kamu berhak atas Konten Kamu dan bahwa memasukkannya tidak melanggar hak orang lain. Jangan mengunggah CV, transkrip, atau data pribadi orang lain tanpa izin mereka.';

  @override
  String get legalTerms07List1Item3 => 'Batas penggunaan';

  @override
  String get legalTerms07List1Item3Detail =>
      'Kami tidak memakai isi CV-mu untuk melatih model AI publik dan tidak menjualnya.';

  @override
  String get legalTerms07List1Item4 => 'Penyimpanan';

  @override
  String get legalTerms07List1Item4Detail =>
      'Kamu bertanggung jawab menyimpan salinan CV yang penting. Kami bukan layanan pencadangan dan tidak menjamin pemulihan data yang telah kamu hapus.';

  @override
  String get legalTerms08Label => 'Penggunaan dilarang';

  @override
  String get legalTerms08Title => 'Penggunaan yang dilarang';

  @override
  String get legalTerms08SlideTitle => 'Penggunaan yang dilarang';

  @override
  String get legalTerms08Summary =>
      'Data palsu, rekayasa balik, scraping, dan penyalahgunaan lain dapat berujung pada penangguhan akun.';

  @override
  String get legalTerms08Body1 => 'Kamu tidak boleh:';

  @override
  String get legalTerms08List1Item1 =>
      'melanggar hukum, termasuk UU ITE dan UU PDP;';

  @override
  String get legalTerms08List1Item2 =>
      'membuat CV atau dokumen dengan data palsu, ijazah palsu, atau identitas orang lain;';

  @override
  String get legalTerms08List1Item3 =>
      'mengunggah data pribadi orang lain tanpa persetujuan mereka;';

  @override
  String get legalTerms08List1Item4 =>
      'menyalin, menjual, atau melisensikan ulang Layanan atau templat kami;';

  @override
  String get legalTerms08List1Item5 =>
      'melakukan rekayasa balik, mengakses kode sumber, atau mencoba melewati pembatasan berbayar;';

  @override
  String get legalTerms08List1Item6 =>
      'mengotomatiskan akses secara berlebihan, mengambil data secara massal (scraping), atau membebani server;';

  @override
  String get legalTerms08List1Item7 =>
      'mengunggah malware atau kode berbahaya;';

  @override
  String get legalTerms08List1Item8 =>
      'menggunakan Layanan untuk spam, penipuan, atau menyamar sebagai pihak lain;';

  @override
  String get legalTerms08List1Item9 =>
      'mengganggu keamanan atau integritas Layanan.';

  @override
  String get legalTerms08Body2 =>
      'Pelanggaran dapat menyebabkan penangguhan atau penghentian akun sesuai bagian 10.';

  @override
  String get legalTerms09Label => 'Kekayaan intelektual';

  @override
  String get legalTerms09Title => 'Kekayaan intelektual';

  @override
  String get legalTerms09SlideTitle => 'Kekayaan intelektual';

  @override
  String get legalTerms09Summary =>
      'Aplikasi, templat, dan maskot milik Clever Labs. Masukan yang kamu kirim kami pakai untuk memperbaiki layanan.';

  @override
  String get legalTerms09List1Item1 =>
      'Aplikasi, kode, desain antarmuka, maskot, ilustrasi, dan templat CV adalah milik Clever Labs dan dilindungi hukum.';

  @override
  String get legalTerms09List1Item2 =>
      'Kami memberimu lisensi terbatas, tidak dapat dialihkan, dan tidak eksklusif untuk memakai Layanan sesuai syarat ini. Lisensi ini berhenti jika akunmu ditutup.';

  @override
  String get legalTerms09List1Item3 =>
      'Kamu tidak boleh menggunakan merek atau logo kami tanpa izin tertulis.';

  @override
  String get legalTerms09List1Item4 =>
      'Masukan. Jika kamu mengirim saran atau laporan, kamu mengizinkan kami memakainya untuk memperbaiki Layanan tanpa kewajiban membayar. Kami tidak akan mempublikasikan identitasmu tanpa izin.';

  @override
  String get legalTerms10Label => 'Penangguhan akun';

  @override
  String get legalTerms10Title =>
      'Penangguhan, penghentian, dan penghapusan akun';

  @override
  String get legalTerms10SlideTitle => 'Penangguhan dan penghapusan';

  @override
  String get legalTerms10Summary =>
      'Kamu dapat menghapus akun kapan saja; penangguhan tetap mendapat alasan dan kesempatan keberatan.';

  @override
  String get legalTerms10List1Item1 =>
      'Kamu dapat berhenti kapan saja. Hapus akun melalui menu profil di aplikasi, atau minta melalui kontak di bawah. Penghapusan mengikuti Kebijakan Privasi.';

  @override
  String get legalTerms10List1Item2 =>
      'Kami dapat menangguhkan Akun jika ada indikasi pelanggaran berat, penipuan, ancaman keamanan, atau kewajiban hukum. Kecuali keadaan mendesak atau diwajibkan hukum, kami akan: memberi tahu alasan penangguhan; memberi kesempatan untuk memperbaiki dalam waktu yang wajar; menjelaskan cara mengajukan keberatan.';

  @override
  String get legalTerms10List1Item3 =>
      'Penghentian Layanan. Jika kami menghentikan Layanan secara keseluruhan, kami akan memberi pemberitahuan paling lambat 30 hari sebelumnya dan, bila memungkinkan, membantumu mengekspor CV. Hak atas sisa periode berbayar diselesaikan sesuai hukum yang berlaku.';

  @override
  String get legalTerms10List1Item4 =>
      'Kami tidak menghapus Akun hanya karena kamu menyampaikan keluhan atau meminta hak privasimu.';

  @override
  String get legalTerms11Label => 'Batas tanggung jawab';

  @override
  String get legalTerms11Title => 'Batas tanggung jawab';

  @override
  String get legalTerms11SlideTitle => 'Kalau ada masalah';

  @override
  String get legalTerms11Summary =>
      'Layanan disediakan sebagaimana adanya, tetapi kami tidak membatasi tanggung jawab atas kelalaian berat atau hak konsumen.';

  @override
  String get legalTerms11List1Item1 =>
      'Layanan disediakan sebagaimana adanya. Sejauh diizinkan hukum, kami tidak menjamin bahwa Layanan akan selalu tersedia, bebas kesalahan, atau sesuai dengan kebutuhan tertentu.';

  @override
  String get legalTerms11List1Item2 =>
      'Kami tidak bertanggung jawab atas keputusan perekrut, hasil seleksi, atau kerugian yang timbul dari isi CV yang kamu buat atau setujui.';

  @override
  String get legalTerms11List1Item3 =>
      'Yang tidak kami batasi. Tidak ada bagian dari syarat ini yang membatasi tanggung jawab kami atas: kerugian yang timbul dari kesengajaan atau kelalaian berat kami; kematian atau cedera badan; penipuan; hak konsumen yang tidak dapat dikesampingkan menurut UU No. 8 Tahun 1999.';

  @override
  String get legalTerms11List1Item4 =>
      'Jika kami lalai menjalankan Layanan sesuai perjanjian, kami bertanggung jawab atas kerugian langsung yang wajar dan dapat dibuktikan, sejauh diizinkan hukum.';

  @override
  String get legalTerms11List1Item5 =>
      'Kamu bertanggung jawab atas kerugian yang timbul karena kamu memberikan data yang melanggar hak orang lain atau memakai Layanan secara melanggar hukum.';

  @override
  String get legalTerms12Label => 'Hukum yang berlaku';

  @override
  String get legalTerms12Title =>
      'Hukum yang berlaku dan penyelesaian sengketa';

  @override
  String get legalTerms12SlideTitle => 'Hukum dan sengketa';

  @override
  String get legalTerms12Summary =>
      'Diatur hukum Indonesia — musyawarah dulu 30 hari, lalu BPSK atau pengadilan.';

  @override
  String get legalTerms12List1Item1 =>
      'Syarat ini diatur oleh hukum Republik Indonesia.';

  @override
  String get legalTerms12List1Item2 =>
      'Sebelum berperkara, kami memintamu menghubungi kami lebih dulu di cvfast-contact@gmail.com agar sengketa dapat diselesaikan secara musyawarah dalam waktu 30 hari.';

  @override
  String get legalTerms12List1Item3 =>
      'Jika tidak tercapai kesepakatan, kamu dapat menggunakan mekanisme penyelesaian sengketa konsumen, termasuk Badan Penyelesaian Sengketa Konsumen (BPSK) atau pengadilan yang berwenang di Indonesia, sesuai hakmu sebagai konsumen.';

  @override
  String get legalTerms12List1Item4 =>
      'Bahasa. Versi Bahasa Indonesia adalah versi yang mengikat. Terjemahan, jika tersedia, hanya untuk kemudahan.';

  @override
  String get legalTerms12List1Item5 =>
      'Keterpisahan. Jika satu ketentuan dinyatakan tidak sah, ketentuan lain tetap berlaku.';

  @override
  String get legalTerms12List1Item6 =>
      'Perubahan syarat. Kami dapat memperbarui syarat ini. Perubahan material diberitahukan paling lambat 14 hari sebelum berlaku. Melanjutkan penggunaan berarti kamu menerima versi baru; jika tidak setuju, kamu dapat berhenti dan menghapus akun.';

  @override
  String get legalTerms13Label => 'Kontak';

  @override
  String get legalTerms13Title => 'Kontak';

  @override
  String get legalTerms13SlideTitle => 'Kontak';

  @override
  String get legalTerms13Summary =>
      'Clever Labs — cvfast-contact@gmail.com. Gunakan subjek email yang jelas agar cepat sampai.';

  @override
  String get legalTerms13Body1 => 'Clever Labs — pengelola CleverCV';

  @override
  String get legalTerms13Body2 => 'Email: cvfast-contact@gmail.com';

  @override
  String get legalTerms13Body3 =>
      'Untuk pertanyaan hukum, privasi, atau keberatan atas penangguhan akun, gunakan subjek email yang jelas agar permintaanmu cepat sampai ke orang yang tepat.';

  @override
  String get legalTerms13Head1 => 'Rujukan hukum';

  @override
  String get legalTerms13List1Item1 =>
      'UU No. 8 Tahun 1999 tentang Perlindungan Konsumen, khususnya Pasal 18 tentang klausula baku';

  @override
  String get legalTerms13List1Item2 =>
      'UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi';

  @override
  String get legalTerms13List1Item3 =>
      'UU No. 1 Tahun 2024 tentang Perubahan Kedua atas UU ITE';

  @override
  String get legalTerms13List1Item4 =>
      'Kitab Undang-Undang Hukum Perdata, Pasal 1320 dan Pasal 1338 tentang syarat sah dan kekuatan perjanjian';

  @override
  String get paywallHeadlineDefault => 'cv kamu udah jadi.\nsatu langkah lagi.';

  @override
  String get paywallSubtitleDefault =>
      'buka akses penuh buat kirim semua lamaran tanpa batas.';

  @override
  String get paywallHeadlineWallet => 'satu pass,\nsemua lamaran.';

  @override
  String get paywallSubtitleWallet =>
      'akses penuh buat semua lamaran kerja kamu, bebas batas.';

  @override
  String get paywallFeatureUnlimitedDownloads => 'download cv pdf tanpa batas';

  @override
  String get paywallFeatureAllTemplates => 'semua 9 template profesional';

  @override
  String get paywallFeatureAiTailoring => 'tailoring ai untuk tiap lowongan';

  @override
  String get paywallFeatureAdFree => 'pengalaman bersih tanpa iklan';

  @override
  String get paywallAnnualToggleLabel => 'paket tahunan';

  @override
  String paywallSavePercent(int percent) {
    return 'hemat $percent%';
  }

  @override
  String get paywallPerYear => 'per tahun';

  @override
  String get paywallPerMonth => 'per bulan';

  @override
  String get paywallPerWeekShort => '/minggu';

  @override
  String get paywallPer24hShort => '/24 jam';

  @override
  String paywallEquivalentMonthly(String price) {
    return 'setara $price/bulan';
  }

  @override
  String paywallPerDayFlexible(String price) {
    return '$price/hari · fleksibel';
  }

  @override
  String paywallPerDayPill(String price) {
    return '$price/hari';
  }

  @override
  String get paywallOneTimePill => 'sekali bayar';

  @override
  String paywallAnnualSavingsSubline(String savings, String perApp) {
    return 'hemat $savings dari bulanan · ≈ $perApp per lamaran';
  }

  @override
  String paywallAnnualSavingsSimple(String savings) {
    return 'hemat $savings dari bulanan';
  }

  @override
  String paywallMonthlyNudge(String savings) {
    return 'nyalakan tahunan di atas buat hemat $savings setahun';
  }

  @override
  String paywallCtaAnnual(String price) {
    return 'lanjut · $price/tahun';
  }

  @override
  String paywallCtaMonthly(String price) {
    return 'lanjut · $price/bulan';
  }

  @override
  String get paywallFooterPrepaid =>
      'bayar via Google Play · tanpa perpanjang otomatis';

  @override
  String get paywallFooterAutoRenew =>
      'bayar via Google Play · perpanjang otomatis · batalkan kapan saja';

  @override
  String get paywallRestore => 'pulihkan pembelian';

  @override
  String get paywallTerms => 'syarat';

  @override
  String get paywallPrivacy => 'privasi';

  @override
  String get paywallDownsellPill => 'mulai dari yang kecil';

  @override
  String get paywallDownsellHeadline =>
      'belum siap setahun?\ncoba dulu sesuai butuhmu.';

  @override
  String get paywallTabWeekly => 'mingguan';

  @override
  String get paywallTab24h => 'pass 24 jam';

  @override
  String get paywallWeeklyCaptionAutoRenew =>
      'perpanjang otomatis tiap minggu · batalkan kapan saja';

  @override
  String get paywallWeeklyCaptionPrepaid =>
      'akses penuh 7 hari · tanpa perpanjang otomatis';

  @override
  String get paywall24hCaption =>
      'akses penuh 24 jam · tanpa perpanjang otomatis';

  @override
  String paywallHintTry24h(String price) {
    return 'butuh buat hari ini? pilih pass 24 jam · $price sekali bayar';
  }

  @override
  String paywallHintTryWeekly(String price) {
    return 'lamar sepanjang minggu? pilih mingguan · $price';
  }

  @override
  String paywallCtaWeekly(String price) {
    return 'ambil mingguan · $price';
  }

  @override
  String paywallCta24h(String price) {
    return 'ambil pass 24 jam · $price';
  }

  @override
  String get paywallBackToAnnual => 'balik ke tahunan';

  @override
  String get paywallNoThanks => 'nggak, makasih';

  @override
  String get paywallSuccessPill => '✓ pass aktif';

  @override
  String get paywallSuccessHeadline => 'selamat, kamu sekarang Pro.';

  @override
  String get paywallSuccessSubtitle =>
      'semua 9 template & download cv tanpa batas sudah terbuka.';

  @override
  String get paywallPlanLabelAnnual => 'Pro · tahunan';

  @override
  String get paywallPlanLabelMonthly => 'Pro · bulanan';

  @override
  String get paywallPlanLabelWeekly => 'Pro · mingguan';

  @override
  String get paywallPlanLabel24h => 'Pro · pass 24 jam';

  @override
  String paywallSavingsChip(String amount) {
    return 'hemat $amount';
  }

  @override
  String paywallActiveUntil(String date, String price) {
    return 'aktif sampai $date · $price';
  }

  @override
  String get paywallSuccessCtaDownload => 'download cv-ku sekarang';

  @override
  String get paywallSuccessCtaStart => 'mulai buat cv sekarang';

  @override
  String get paywallSuccessViewWallet => 'lihat riwayat transaksi';

  @override
  String get paywallPendingPill => 'menunggu pembayaran';

  @override
  String get paywallPendingHeadline => 'pembayaranmu lagi diproses.';

  @override
  String get paywallPendingSubtitle =>
      'selesaikan pembayaran via Google Play. pass Pro kamu bakal aktif otomatis begitu terkonfirmasi.';

  @override
  String get paywallPendingCta => 'oke, mengerti';

  @override
  String get paywallErrorNoProducts =>
      'paket belum tersedia saat ini. coba lagi sebentar ya.';

  @override
  String get paywallErrorGeneric => 'pembelian gagal diproses. coba lagi ya.';

  @override
  String get paywallRestoreSuccess => 'pembelian berhasil dipulihkan!';

  @override
  String get paywallRestoreEmpty => 'belum ada langganan aktif yang ditemukan.';

  @override
  String templateQuotaRemaining(int count) {
    return '$count gratis';
  }

  @override
  String get templateUnlockProBadge => 'buka Pro';

  @override
  String get templateLockedBannerTitle => 'kuota gratis sudah habis';

  @override
  String get templateLockedBannerSubtitle =>
      'aktifkan Pro untuk pakai semua 9 template tanpa batas';

  @override
  String get templateUnlockAllCta => 'buka semua template · Pro';

  @override
  String get aiTailoringAnalyzingMatch => 'menganalisa kecocokan profil';

  @override
  String get aiTailoringMatchingKeywords => 'menyesuaikan keyword ATS';

  @override
  String get aiTailoringCheckingRecruiter => 'memeriksa standar rekruter';

  @override
  String get ocrFilteringRequirements => 'menyaring kualifikasi utama';

  @override
  String get pdfVerifyingAts => 'memastikan struktur ATS';

  @override
  String get importCvReading => 'membaca isi CV lama';

  @override
  String get importCvExtractingHistory => 'memilah riwayat pengalaman';

  @override
  String get importCvDetectingSkills => 'mendeteksi pendidikan & skill';

  @override
  String get importCvFillingBank => 'mengisi career bank';

  @override
  String get importKhsScanning => 'memindai dokumen KHS';

  @override
  String get importKhsReadingCourses => 'membaca daftar mata kuliah';

  @override
  String get importKhsExtractingGrades => 'mengekstrak nilai & SKS';

  @override
  String get importKhsOrganizing => 'merapikan catatan akademik';

  @override
  String get authLoadingVerifying => 'memverifikasi akun kamu';

  @override
  String get authLoadingSyncingBank => 'memuat career bank';

  @override
  String get authLoadingPreparing => 'menyiapkan ruang kerja';

  @override
  String get profileSectionSubscription => 'langganan';

  @override
  String get profileSectionSecurity => 'keamanan';

  @override
  String get subscriptionPlanFree => 'paket gratis';

  @override
  String subscriptionFreeQuotaUsed(int used, int max) {
    return '$used dari $max ekspor gratis terpakai';
  }

  @override
  String get subscriptionFreeUpgradeDesc =>
      'buka Pro untuk akses semua 9 template & ekspor pdf tanpa batas.';

  @override
  String get subscriptionUpgradeCta => 'upgrade ke Pro';

  @override
  String get subscriptionManagePlan => 'kelola paket';

  @override
  String subscriptionActiveUntilDate(String date) {
    return 'aktif sampai $date';
  }

  @override
  String get subscriptionActiveLifetime => 'aktif selamanya';

  @override
  String subscriptionProPerksSummary(String remaining) {
    return 'tersisa $remaining · 9 template & ekspor pdf tanpa batas';
  }

  @override
  String get subscriptionProPerksOnly => '9 template & ekspor pdf tanpa batas';

  @override
  String get subscriptionTierAnnual => 'tahunan';

  @override
  String get subscriptionTierMonthly => 'bulanan';

  @override
  String get subscriptionTierWeekly => 'mingguan';

  @override
  String get subscriptionTier3d => '3 hari';

  @override
  String get subscriptionTier24h => '24 jam';

  @override
  String get subscriptionTierLifetime => 'selamanya';

  @override
  String get subscriptionPass24hTitle => 'Pass 24 jam';

  @override
  String get subscriptionPass3dTitle => 'Pass 3 hari';

  @override
  String get txEventPurchase => 'pembelian baru';

  @override
  String get txEventRenewal => 'perpanjangan';

  @override
  String get txEventCanceled => 'dibatalkan';

  @override
  String get txEventExpired => 'masa aktif berakhir';

  @override
  String get txEventPlanChanged => 'perubahan paket';

  @override
  String get txEventActivated => 'pass diaktifkan';

  @override
  String get txStatusActive => 'aktif';

  @override
  String get txStatusLifetime => 'selamanya';

  @override
  String get txStatusCanceled => 'dibatalkan';

  @override
  String get txStatusExpired => 'berakhir';

  @override
  String get txFooterProcessedByStore =>
      'pembayaran diproses lewat Google Play';

  @override
  String get txEmptyTitle => 'belum ada transaksi';

  @override
  String get txEmptySubtitle =>
      'riwayat pembelian dan perpanjangan paket Pro kamu bakal muncul di sini.';

  @override
  String get txEmptyCta => 'lihat paket Pro';

  @override
  String get previewWithPhoto => 'dengan foto';

  @override
  String get previewWithoutPhoto => 'tanpa foto';

  @override
  String get previewEditPhotoShort => 'ubah';

  @override
  String get slideToExport => 'geser untuk ekspor';

  @override
  String get justNow => 'baru saja';

  @override
  String get copyLabel => 'salin';
}
