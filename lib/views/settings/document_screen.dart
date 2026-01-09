import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../providers/locale_provider.dart';

class DocumentScreen extends ConsumerWidget {
  final String type;

  const DocumentScreen({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isEnglish = locale.languageCode == 'en';
    final content = _getContent(type, isEnglish);

    return Scaffold(
      appBar: AppBar(
        title: Text(content.title),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
      ),
      body: ListView(
        padding: AppDimensions.screenPadding,
        children: [
          Text(
            content.title,
            style: const TextStyle(
              fontSize: AppDimensions.fontH5,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Text(
            content.body,
            style: const TextStyle(
              fontSize: AppDimensions.fontBodyMd,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  _DocumentContent _getContent(String type, bool isEnglish) {
    switch (type) {
      case 'terms':
        return _DocumentContent(
          title: isEnglish ? 'Terms of Service' : 'Syarat & Ketentuan',
          body: isEnglish
              ? _termsEn
              : _termsId,
        );
      case 'privacy':
        return _DocumentContent(
          title: isEnglish ? 'Privacy Policy' : 'Kebijakan Privasi',
          body: isEnglish
              ? _privacyEn
              : _privacyId,
        );
      case 'help':
      default:
        return _DocumentContent(
          title: isEnglish ? 'Help' : 'Bantuan',
          body: isEnglish
              ? _helpEn
              : _helpId,
        );
    }
  }
}

class _DocumentContent {
  final String title;
  final String body;

  const _DocumentContent({
    required this.title,
    required this.body,
  });
}

const String _termsId = '''
Dengan menggunakan PlateMate, Anda menyetujui bahwa:

1. Data yang Anda input digunakan untuk perhitungan nutrisi dan pelacakan konsumsi.
2. Estimasi AI bersifat perkiraan dan bukan pengganti saran medis profesional.
3. Anda bertanggung jawab atas akurasi data makanan yang dicatat.
4. Layanan dapat berubah atau diperbarui untuk meningkatkan pengalaman pengguna.

Jika Anda tidak setuju dengan ketentuan ini, mohon hentikan penggunaan aplikasi.
''';

const String _privacyId = '''
Kami menghargai privasi Anda. Informasi yang dikumpulkan meliputi:

1. Data akun (email) untuk autentikasi.
2. Data profil (usia, tinggi, berat, target) untuk perhitungan nutrisi.
3. Riwayat makanan dan konsumsi untuk analisis harian.

Data tidak dibagikan ke pihak ketiga tanpa izin Anda dan disimpan dengan aman.
''';

const String _helpId = '''
Butuh bantuan? Coba langkah berikut:

1. Pastikan koneksi internet aktif.
2. Periksa input makanan sebelum disimpan.
3. Jika estimasi AI tidak sesuai, gunakan input manual.

Untuk bantuan lebih lanjut, hubungi tim dukungan melalui email yang terdaftar.
''';

const String _termsEn = '''
By using PlateMate, you agree that:

1. Your input data is used for nutrition calculations and tracking.
2. AI estimates are approximations and not medical advice.
3. You are responsible for the accuracy of logged food data.
4. Services may change or be updated to improve user experience.

If you do not agree, please stop using the app.
''';

const String _privacyEn = '''
We respect your privacy. The information collected includes:

1. Account data (email) for authentication.
2. Profile data (age, height, weight, goals) for nutrition calculations.
3. Food logs and intake history for daily insights.

Your data is not shared with third parties without consent and is stored securely.
''';

const String _helpEn = '''
Need help? Try the following:

1. Make sure your internet connection is active.
2. Review your food input before saving.
3. If AI estimation is off, use manual input.

For further assistance, contact support via your registered email.
''';
