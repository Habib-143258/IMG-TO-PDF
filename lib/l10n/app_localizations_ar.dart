import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get imageToPdf => 'تحويل الصور إلى PDF';

  @override
  String get exitApp => 'الخروج من التطبيق';

  @override
  String get areYouSureExit => 'هل أنت متأكد أنك تريد الخروج؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get limitReached => 'تم الوصول إلى الحد';

  @override
  String onlyFirstImagesSelected(int maxImages) {
    return 'سيتم اختيار أول $maxImages صور فقط';
  }

  @override
  String get errorPickingImages => 'حدث خطأ أثناء اختيار الصور';

  @override
  String errorPickingImagesWithError(String error) {
    return 'حدث خطأ أثناء اختيار الصور: $error';
  }

  @override
  String get pdfGenerated => 'تم إنشاء ملف PDF';

  @override
  String get openPdfPrompt => 'هل تريد فتح ملف PDF؟';

  @override
  String get open => 'فتح';

  @override
  String get pickImagesFromGallery => 'اختر الصور من المعرض';

  @override
  String get errorWhileConvertingPdf => 'حدث خطأ أثناء تحويل PDF';

  @override
  String pdfConversionError(String error) {
    return 'خطأ في تحويل PDF: $error';
  }

  @override
  String get photoAddedSuccessfully => 'تمت إضافة الصورة بنجاح';

  @override
  String errorTakingPhoto(String error) {
    return 'حدث خطأ أثناء التقاط الصورة: $error';
  }

  @override
  String get hereIsYourPdfFile => 'هذا هو ملف PDF الخاص بك.';

  @override
  String get fileDoesNotExist => 'الملف غير موجود';

  @override
  String errorSharingFile(String error) {
    return 'حدث خطأ أثناء مشاركة الملف: $error';
  }

  @override
  String get editFileName => 'تعديل اسم الملف';

  @override
  String get fileName => 'اسم الملف';

  @override
  String get enterNewName => 'أدخل اسمًا جديدًا (مثل: myfile.pdf)';

  @override
  String errorRenamingFile(String error) {
    return 'حدث خطأ أثناء إعادة تسمية الملف: $error';
  }

  @override
  String get save => 'حفظ';

  @override
  String get deleteFile => 'حذف الملف؟';

  @override
  String get deletePdfPrompt => 'هل أنت متأكد أنك تريد حذف ملف PDF هذا؟';

  @override
  String get fileDeleted => 'تم حذف الملف';

  @override
  String errorDeletingFile(String error) {
    return 'حدث خطأ أثناء حذف الملف: $error';
  }

  @override
  String get delete => 'حذف';

  @override
  String errorGeneratingThumbnail(String error) {
    return 'حدث خطأ أثناء إنشاء الصورة المصغرة: $error';
  }

  @override
  String get removeThisImage => 'إزالة هذه الصورة؟';

  @override
  String get removeImagePrompt => 'هل تريد إزالة هذه الصورة من التحديد؟';

  @override
  String get pdfFileNotFound => 'ملف PDF غير موجود!';

  @override
  String get createNewPdf => 'إنشاء ملف PDF جديد';

  @override
  String get browseFromGallery => 'تصفح من المعرض';

  @override
  String get camera => 'الكاميرا';

  @override
  String get convertToPdf => 'تحويل إلى PDF';

  @override
  String get viewPdf => 'عرض PDF';

  @override
  String get deleteConfirmation => 'تأكيد الحذف';

  @override
  String get clearScreenPrompt => 'هل أنت متأكد أنك تريد مسح الشاشة؟';

  @override
  String get selectedImagesCleared => 'تم مسح الصور المحددة';

  @override
  String get ok => 'موافق';

  @override
  String get recentFiles => 'الملفات الأخيرة';

  @override
  String get noRecentFiles => 'لا توجد ملفات حديثة';

  @override
  String get selectLanguage => 'اختر لغة';

  @override
  String get confirm => 'تأكيد';
}
