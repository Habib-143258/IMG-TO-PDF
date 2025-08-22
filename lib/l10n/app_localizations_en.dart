import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get imageToPdf => 'Image To PDF';

  @override
  String get exitApp => 'Exit App';

  @override
  String get areYouSureExit => 'Are you sure you want to exit?';

  @override
  String get cancel => 'Cancel';

  @override
  String get limitReached => 'Limit Reached';

  @override
  String onlyFirstImagesSelected(int maxImages) {
    return 'Only first $maxImages images will be selected';
  }

  @override
  String get errorPickingImages => 'Error picking images';

  @override
  String errorPickingImagesWithError(String error) {
    return 'Error picking images: $error';
  }

  @override
  String get pdfGenerated => 'PDF Generated';

  @override
  String get openPdfPrompt => 'Do you want to open the PDF file?';

  @override
  String get open => 'Open';

  @override
  String get pickImagesFromGallery => 'Pick images from gallery';

  @override
  String get errorWhileConvertingPdf => 'Error while converting PDF';

  @override
  String pdfConversionError(String error) {
    return 'PDF conversion error: $error';
  }

  @override
  String get photoAddedSuccessfully => 'Photo added successfully';

  @override
  String errorTakingPhoto(String error) {
    return 'Error taking photo: $error';
  }

  @override
  String get hereIsYourPdfFile => 'Here is your PDF file.';

  @override
  String get fileDoesNotExist => 'File does not exist';

  @override
  String errorSharingFile(String error) {
    return 'Error sharing file: $error';
  }

  @override
  String get editFileName => 'Edit File Name';

  @override
  String get fileName => 'File Name';

  @override
  String get enterNewName => 'Enter new name (e.g., myfile.pdf)';

  @override
  String errorRenamingFile(String error) {
    return 'Error renaming file: $error';
  }

  @override
  String get save => 'Save';

  @override
  String get deleteFile => 'Delete File?';

  @override
  String get deletePdfPrompt => 'Are you sure you want to delete this PDF?';

  @override
  String get fileDeleted => 'File deleted';

  @override
  String errorDeletingFile(String error) {
    return 'Error deleting file: $error';
  }

  @override
  String get delete => 'Delete';

  @override
  String errorGeneratingThumbnail(String error) {
    return 'Error generating thumbnail: $error';
  }

  @override
  String get removeThisImage => 'Remove This Image?';

  @override
  String get removeImagePrompt => 'Do you want to remove this image from the selection?';

  @override
  String get pdfFileNotFound => 'PDF file not found!';

  @override
  String get createNewPdf => 'Create New PDF';

  @override
  String get browseFromGallery => 'Browse From Gallery';

  @override
  String get camera => 'Camera';

  @override
  String get convertToPdf => 'Convert to PDF';

  @override
  String get viewPdf => 'View PDF';

  @override
  String get deleteConfirmation => 'Delete Confirmation';

  @override
  String get clearScreenPrompt => 'Are you sure you want to clear screen?';

  @override
  String get selectedImagesCleared => 'Selected images cleared';

  @override
  String get ok => 'OK';

  @override
  String get recentFiles => 'Recent Files';

  @override
  String get noRecentFiles => 'No recent files available';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get confirm => 'Confirm';
}
