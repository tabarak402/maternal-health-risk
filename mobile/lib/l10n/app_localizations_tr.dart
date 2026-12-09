// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Gebelik Risk Takibi';

  @override
  String get login => 'Giriş yap';

  @override
  String get register => 'Hesap oluştur';

  @override
  String get noAccount => 'Hesabın yok mu? Oluştur';

  @override
  String get haveAccount => 'Zaten hesabın var mı? Giriş yap';

  @override
  String get email => 'E-posta';

  @override
  String get password => 'Şifre';

  @override
  String get fullName => 'Ad soyad';

  @override
  String get birthDate => 'Doğum tarihi';

  @override
  String get pregnancyStart => 'Son adet tarihinin ilk günü';

  @override
  String get optional => 'isteğe bağlı';

  @override
  String get pickDate => 'Tarih seç';

  @override
  String get required => 'Zorunlu';

  @override
  String get invalidEmail => 'Geçerli bir e-posta girin';

  @override
  String get passwordTooShort => 'En az 8 karakter';

  @override
  String get welcomeTagline => 'Ölçümlerini takip et, gebelik riskini anla.';

  @override
  String get tabHome => 'Ana sayfa';

  @override
  String get tabHistory => 'Geçmiş';

  @override
  String get tabTrends => 'Grafikler';

  @override
  String get tabProfile => 'Profil';

  @override
  String hello(Object name) {
    return 'Merhaba, $name';
  }

  @override
  String pregnancyWeek(Object week) {
    return 'Gebeliğin $week. haftası';
  }

  @override
  String get noPregnancyDate =>
      'Haftanı görmek için profilden gebelik tarihini ekle';

  @override
  String get latestAssessment => 'Son değerlendirme';

  @override
  String get noMeasurements => 'Henüz ölçüm yok';

  @override
  String get noMeasurementsHint =>
      'Risk değerlendirmesi için ilk ölçümünü ekle.';

  @override
  String get newMeasurement => 'Yeni ölçüm';

  @override
  String get last30Days => 'Son 30 gün';

  @override
  String measurementsCount(Object count) {
    return '$count ölçüm';
  }

  @override
  String get systolic => 'Büyük tansiyon';

  @override
  String get diastolic => 'Küçük tansiyon';

  @override
  String get bloodSugar => 'Kan şekeri';

  @override
  String get bodyTemp => 'Vücut ısısı';

  @override
  String get heartRate => 'Nabız';

  @override
  String get age => 'Yaş';

  @override
  String get bpmUnit => 'atım/dk';

  @override
  String rangeError(Object min, Object max) {
    return '$min ile $max arasında olmalı';
  }

  @override
  String get diastolicLower => 'Büyük tansiyondan düşük olmalı';

  @override
  String get assess => 'Riski değerlendir';

  @override
  String get result => 'Sonuç';

  @override
  String get riskLow => 'Düşük risk';

  @override
  String get riskMid => 'Orta risk';

  @override
  String get riskHigh => 'Yüksek risk';

  @override
  String get probabilities => 'Model olasılıkları';

  @override
  String get whyTitle => 'Bu sonuç neden çıktı?';

  @override
  String whySubtitle(Object risk) {
    return 'Her değerin tahmini \"$risk\" yönüne ne kadar ittiği (SHAP).';
  }

  @override
  String get raises => 'artırıyor';

  @override
  String get lowers => 'azaltıyor';

  @override
  String get alerts => 'Uyarılar';

  @override
  String get alert_hypertension =>
      'Tansiyon 140/90 mmHg veya üzerinde. Doktorunuza başvurun.';

  @override
  String get alert_severe_hypertension =>
      'Tansiyon 160/110 mmHg veya üzerinde. Bugün bir sağlık kuruluşuna başvurun.';

  @override
  String get alert_fever => 'Ateş (38 °C veya üzeri).';

  @override
  String get alert_tachycardia => 'Nabız 120 atım/dk üzerinde.';

  @override
  String get alert_bradycardia => 'Nabız 50 atım/dk altında.';

  @override
  String get alert_high_blood_sugar =>
      'Kan şekeri 11.1 mmol/L (200 mg/dL) veya üzerinde.';

  @override
  String get alert_high_risk => 'Model bu ölçümü yüksek riskli buldu.';

  @override
  String get alert_repeated_high_risk =>
      'Üst üste iki ölçümde yüksek risk. Lütfen doktorunuza başvurun.';

  @override
  String get disclaimer =>
      'Yalnızca bilgilendirme amaçlıdır, tanı değildir. Her zaman doktorunuza veya ebenize danışın.';

  @override
  String modelInfo(Object name, Object version) {
    return 'Model: $name v$version';
  }

  @override
  String get deleteTitle => 'Ölçüm silinsin mi?';

  @override
  String get delete => 'Sil';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get deleted => 'Ölçüm silindi';

  @override
  String get bpChartTitle => 'Tansiyon';

  @override
  String get riskChartTitle => 'Yüksek risk olasılığı';

  @override
  String get notEnoughData => 'Grafik için en az iki ölçüm ekle.';

  @override
  String days(Object days) {
    return '$days gün';
  }

  @override
  String get report => 'PDF rapor (son 30 gün)';

  @override
  String get reportHint => 'Bir sonraki kontrole götür';

  @override
  String get importData => 'CSV / Excel\'den içe aktar';

  @override
  String get importHint =>
      'Sütunlar: systolic_bp, diastolic_bp, blood_sugar, body_temp, heart_rate';

  @override
  String importDone(Object count) {
    return '$count ölçüm içe aktarıldı';
  }

  @override
  String importErrors(Object count) {
    return '$count satır atlandı';
  }

  @override
  String get language => 'Dil';

  @override
  String get logout => 'Çıkış yap';

  @override
  String get editPregnancy => 'Gebelik tarihini güncelle';

  @override
  String get saved => 'Kaydedildi';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get error => 'Bir hata oluştu';

  @override
  String get about => 'Model hakkında';

  @override
  String get aboutText =>
      'UCI Maternal Health Risk veri setinin 451 benzersiz kaydıyla eğitilmiş bir yapay sinir ağı. Lojistik regresyon, random forest ve XGBoost ile karşılaştırıldı. Doğruluk yaklaşık %66: tanı aracı değil, takip yardımcısı olarak kullanın.';
}
