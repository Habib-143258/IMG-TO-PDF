import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get imageToPdf => 'تصویر سے پی ڈی ایف';

  @override
  String get exitApp => 'ایپ سے باہر نکلیں';

  @override
  String get areYouSureExit => 'کیا آپ واقعی باہر نکلنا چاہتے ہیں؟';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get limitReached => 'حد مکمل ہو گئی';

  @override
  String onlyFirstImagesSelected(int maxImages) {
    return 'صرف پہلی $maxImages تصاویر منتخب کی جائیں گی';
  }

  @override
  String get errorPickingImages => 'تصاویر منتخب کرنے میں خرابی';

  @override
  String errorPickingImagesWithError(String error) {
    return 'تصاویر منتخب کرنے میں خرابی: $error';
  }

  @override
  String get pdfGenerated => 'پی ڈی ایف بن گئی';

  @override
  String get openPdfPrompt => 'کیا آپ پی ڈی ایف فائل کھولنا چاہتے ہیں؟';

  @override
  String get open => 'کھولیں';

  @override
  String get pickImagesFromGallery => 'گیلری سے تصاویر منتخب کریں';

  @override
  String get errorWhileConvertingPdf => 'پی ڈی ایف میں تبدیل کرنے میں خرابی';

  @override
  String pdfConversionError(String error) {
    return 'پی ڈی ایف تبدیلی کی خرابی: $error';
  }

  @override
  String get photoAddedSuccessfully => 'تصویر کامیابی سے شامل ہو گئی';

  @override
  String errorTakingPhoto(String error) {
    return 'تصویر لینے میں خرابی: $error';
  }

  @override
  String get hereIsYourPdfFile => 'یہ رہی آپ کی پی ڈی ایف فائل۔';

  @override
  String get fileDoesNotExist => 'فائل موجود نہیں ہے';

  @override
  String errorSharingFile(String error) {
    return 'فائل شیئر کرنے میں خرابی: $error';
  }

  @override
  String get editFileName => 'فائل کا نام تبدیل کریں';

  @override
  String get fileName => 'فائل کا نام';

  @override
  String get enterNewName => 'نیا نام درج کریں (مثلاً: myfile.pdf)';

  @override
  String errorRenamingFile(String error) {
    return 'فائل کا نام تبدیل کرنے میں خرابی: $error';
  }

  @override
  String get save => 'محفوظ کریں';

  @override
  String get deleteFile => 'فائل حذف کریں؟';

  @override
  String get deletePdfPrompt => 'کیا آپ واقعی اس پی ڈی ایف کو حذف کرنا چاہتے ہیں؟';

  @override
  String get fileDeleted => 'فائل حذف کر دی گئی';

  @override
  String errorDeletingFile(String error) {
    return 'فائل حذف کرنے میں خرابی: $error';
  }

  @override
  String get delete => 'حذف کریں';

  @override
  String errorGeneratingThumbnail(String error) {
    return 'تھمب نیل بنانے میں خرابی: $error';
  }

  @override
  String get removeThisImage => 'یہ تصویر ہٹائیں؟';

  @override
  String get removeImagePrompt => 'کیا آپ اس تصویر کو منتخب سے ہٹانا چاہتے ہیں؟';

  @override
  String get pdfFileNotFound => 'پی ڈی ایف فائل نہیں ملی!';

  @override
  String get createNewPdf => 'نئی پی ڈی ایف بنائیں';

  @override
  String get browseFromGallery => 'گیلری سے براؤز کریں';

  @override
  String get camera => 'کیمرہ';

  @override
  String get convertToPdf => 'پی ڈی ایف میں تبدیل کریں';

  @override
  String get viewPdf => 'پی ڈی ایف دیکھیں';

  @override
  String get deleteConfirmation => 'حذف کرنے کی تصدیق';

  @override
  String get clearScreenPrompt => 'کیا آپ واقعی اسکرین صاف کرنا چاہتے ہیں؟';

  @override
  String get selectedImagesCleared => 'منتخب تصاویر ہٹا دی گئیں';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get recentFiles => 'حالیہ فائلیں';

  @override
  String get noRecentFiles => 'کوئی حالیہ فائل موجود نہیں';

  @override
  String get selectLanguage => 'زبان منتخب کریں';

  @override
  String get confirm => 'تصدیق کریں';
}
