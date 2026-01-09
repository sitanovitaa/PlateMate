/// Application string constants for PlateMate
/// Centralized location for all app text strings
class AppStrings {
  // Prevent instantiation
  AppStrings._();

  // App Identity
  static const String appName = 'PlateMate';
  static const String appTagline = 'Eat Smarter, Live Better with AI';
  static const String appDescription = 'Your AI-powered nutrition companion for healthier eating';

  // Meal Types
  static const String mealBreakfast = 'Sarapan';
  static const String mealLunch = 'Makan Siang';
  static const String mealDinner = 'Makan Malam';
  static const String mealSnack = 'Snack';

  // Health Goals
  static const String goalLoseWeight = 'Turunkan Berat';
  static const String goalMaintainWeight = 'Pertahankan';
  static const String goalGainWeight = 'Naikkan Berat';

  // Common Button Texts
  static const String btnContinue = 'Lanjutkan';
  static const String btnNext = 'Berikutnya';
  static const String btnBack = 'Kembali';
  static const String btnSave = 'Simpan';
  static const String btnCancel = 'Batal';
  static const String btnDelete = 'Hapus';
  static const String btnEdit = 'Edit';
  static const String btnConfirm = 'Konfirmasi';
  static const String btnSubmit = 'Kirim';
  static const String btnRetry = 'Coba Lagi';
  static const String btnDone = 'Selesai';
  static const String btnSkip = 'Lewati';
  static const String btnOk = 'OK';
  static const String btnYes = 'Ya';
  static const String btnNo = 'Tidak';
  static const String btnClose = 'Tutup';
  static const String btnLogout = 'Keluar';
  static const String btnLogin = 'Masuk';
  static const String btnSignUp = 'Daftar';

  // Common Labels
  static const String labelName = 'Nama';
  static const String labelEmail = 'Email';
  static const String labelPassword = 'Kata Sandi';
  static const String labelConfirmPassword = 'Konfirmasi Kata Sandi';
  static const String labelAge = 'Usia';
  static const String labelGender = 'Jenis Kelamin';
  static const String labelHeight = 'Tinggi Badan';
  static const String labelWeight = 'Berat Badan';
  static const String labelGoal = 'Target';
  static const String labelCalories = 'Kalori';
  static const String labelProtein = 'Protein';
  static const String labelCarbs = 'Karbohidrat';
  static const String labelFat = 'Lemak';
  static const String labelFiber = 'Serat';

  // Gender Options
  static const String genderMale = 'Pria';
  static const String genderFemale = 'Wanita';

  // BMI Categories
  static const String bmiUnderweight = 'Kurus';
  static const String bmiNormal = 'Normal';
  static const String bmiOverweight = 'Kelebihan Berat';
  static const String bmiObese = 'Obesitas';

  // Error Messages
  static const String errorGeneral = 'Terjadi kesalahan. Silakan coba lagi.';
  static const String errorNetwork = 'Koneksi internet bermasalah. Periksa jaringan Anda.';
  static const String errorServer = 'Server sedang bermasalah. Coba lagi nanti.';
  static const String errorAuth = 'Autentikasi gagal. Silakan login kembali.';
  static const String errorInvalidInput = 'Input tidak valid. Periksa kembali data Anda.';
  static const String errorEmailInvalid = 'Format email tidak valid.';
  static const String errorPasswordShort = 'Kata sandi minimal 6 karakter.';
  static const String errorPasswordMismatch = 'Kata sandi tidak cocok.';
  static const String errorFieldRequired = 'Field ini wajib diisi.';
  static const String errorImagePick = 'Gagal memilih gambar.';
  static const String errorCameraPermission = 'Izin kamera diperlukan.';
  static const String errorGalleryPermission = 'Izin galeri diperlukan.';

  // Success Messages
  static const String successSaved = 'Data berhasil disimpan.';
  static const String successUpdated = 'Data berhasil diperbarui.';
  static const String successDeleted = 'Data berhasil dihapus.';
  static const String successLogin = 'Login berhasil.';
  static const String successSignUp = 'Pendaftaran berhasil.';
  static const String successLogout = 'Logout berhasil.';

  // Loading Messages
  static const String loadingPleaseWait = 'Mohon tunggu...';
  static const String loadingData = 'Memuat data...';
  static const String loadingImage = 'Memuat gambar...';
  static const String loadingAnalyzing = 'Menganalisis makanan...';
  static const String loadingProcessing = 'Memproses...';

  // Empty States
  static const String emptyNoData = 'Tidak ada data.';
  static const String emptyNoMeals = 'Belum ada data makanan.';
  static const String emptyNoHistory = 'Belum ada riwayat.';
  static const String emptyNoNotifications = 'Tidak ada notifikasi.';

  // Dialog Titles
  static const String dialogConfirmation = 'Konfirmasi';
  static const String dialogError = 'Error';
  static const String dialogSuccess = 'Berhasil';
  static const String dialogWarning = 'Peringatan';
  static const String dialogInfo = 'Informasi';

  // Units
  static const String unitKg = 'kg';
  static const String unitCm = 'cm';
  static const String unitCal = 'kal';
  static const String unitGram = 'g';
  static const String unitMl = 'ml';
  static const String unitYears = 'tahun';

  // Navigation Menu
  static const String navHome = 'Beranda';
  static const String navScan = 'Scan';
  static const String navHistory = 'Riwayat';
  static const String navProfile = 'Profil';
  static const String navSettings = 'Pengaturan';

  // Profile Sections
  static const String profilePersonalInfo = 'Informasi Pribadi';
  static const String profileHealthData = 'Data Kesehatan';
  static const String profileGoals = 'Target Kesehatan';
  static const String profilePrivacy = 'Privasi';
  static const String profileAbout = 'Tentang';

  // Settings
  static const String settingsLanguage = 'Bahasa';
  static const String settingsNotifications = 'Notifikasi';
  static const String settingsTheme = 'Tema';
  static const String settingsPrivacy = 'Privasi';
  static const String settingsTerms = 'Syarat & Ketentuan';
  static const String settingsHelp = 'Bantuan';

  // Onboarding
  static const String onboardingWelcome = 'Selamat datang di PlateMate';
  static const String onboardingTitle1 = 'Scan Makanan Anda';
  static const String onboardingDesc1 = 'Ambil foto makanan dan dapatkan info nutrisi lengkap secara instan';
  static const String onboardingTitle2 = 'Lacak Kalori Harian';
  static const String onboardingDesc2 = 'Pantau asupan kalori dan nutrisi Anda setiap hari';
  static const String onboardingTitle3 = 'Capai Target Kesehatan';
  static const String onboardingDesc3 = 'Dapatkan rekomendasi personal untuk mencapai goal Anda';

  // Scan Screen
  static const String scanTitle = 'Scan Makanan';
  static const String scanInstruction = 'Ambil foto makanan atau pilih dari galeri';
  static const String scanTakePhoto = 'Ambil Foto';
  static const String scanFromGallery = 'Pilih dari Galeri';
  static const String scanAnalyzing = 'Menganalisis makanan Anda...';
  static const String scanResult = 'Hasil Analisis';

  // Confirmation Messages
  static const String confirmDelete = 'Apakah Anda yakin ingin menghapus?';
  static const String confirmLogout = 'Apakah Anda yakin ingin keluar?';
  static const String confirmCancel = 'Apakah Anda yakin ingin membatalkan?';
}
