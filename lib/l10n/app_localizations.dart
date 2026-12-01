import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat Media Cleaner'**
  String get appTitle;

  /// No description provided for @appWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get appWhatsApp;

  /// No description provided for @appWhatsAppBusiness.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Business'**
  String get appWhatsAppBusiness;

  /// No description provided for @appOtherFolder.
  ///
  /// In en, this message translates to:
  /// **'Chat media folder'**
  String get appOtherFolder;

  /// No description provided for @accessTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your chat media folder'**
  String get accessTitle;

  /// No description provided for @accessBody.
  ///
  /// In en, this message translates to:
  /// **'Android keeps WhatsApp photos, videos and voice notes in a folder that other apps can only open if you choose it. Choose it once, and Chat Media Cleaner can show you what\'s taking up space.'**
  String get accessBody;

  /// No description provided for @accessStep1.
  ///
  /// In en, this message translates to:
  /// **'Tap Choose WhatsApp folder below.'**
  String get accessStep1;

  /// No description provided for @accessStep2.
  ///
  /// In en, this message translates to:
  /// **'Android\'s file picker opens at Android › media › com.whatsapp › WhatsApp › Media.'**
  String get accessStep2;

  /// No description provided for @accessStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap Use this folder, then Allow.'**
  String get accessStep3;

  /// No description provided for @promiseOnlyFolder.
  ///
  /// In en, this message translates to:
  /// **'A folder you choose is the only one the app can open, unless you allow all files.'**
  String get promiseOnlyFolder;

  /// No description provided for @promiseOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet permission: nothing ever leaves your phone.'**
  String get promiseOffline;

  /// No description provided for @promiseReview.
  ///
  /// In en, this message translates to:
  /// **'Nothing is deleted until you select files and confirm.'**
  String get promiseReview;

  /// No description provided for @promiseTrash.
  ///
  /// In en, this message translates to:
  /// **'Deleted files wait in the app\'s trash first, so you can restore them.'**
  String get promiseTrash;

  /// No description provided for @chooseWhatsAppFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose WhatsApp folder'**
  String get chooseWhatsAppFolder;

  /// No description provided for @chooseBusinessFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose WhatsApp Business folder'**
  String get chooseBusinessFolder;

  /// No description provided for @accessLegacyHint.
  ///
  /// In en, this message translates to:
  /// **'On Android 10 or older, the folder is WhatsApp › Media at the top of your phone\'s storage.'**
  String get accessLegacyHint;

  /// No description provided for @notAffiliatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not affiliated'**
  String get notAffiliatedTitle;

  /// No description provided for @notAffiliated.
  ///
  /// In en, this message translates to:
  /// **'Chat Media Cleaner is an independent app. It is not made by, affiliated with or endorsed by WhatsApp or Meta.'**
  String get notAffiliated;

  /// No description provided for @addFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a folder'**
  String get addFolderTitle;

  /// No description provided for @addFolder.
  ///
  /// In en, this message translates to:
  /// **'Add folder'**
  String get addFolder;

  /// No description provided for @folderAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {names}.'**
  String folderAdded(String names);

  /// No description provided for @folderNotChatMedia.
  ///
  /// In en, this message translates to:
  /// **'That folder doesn\'t contain WhatsApp media. Choose the Media folder inside WhatsApp, or use Choose another folder.'**
  String get folderNotChatMedia;

  /// No description provided for @folderPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the folder picker. Please try again.'**
  String get folderPickFailed;

  /// No description provided for @trashTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trashTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @scanPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Find what\'s taking up space'**
  String get scanPromptTitle;

  /// No description provided for @scanPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Scanning reads file names, sizes and dates. Nothing is opened, changed or uploaded.'**
  String get scanPromptBody;

  /// No description provided for @scanNow.
  ///
  /// In en, this message translates to:
  /// **'Scan now'**
  String get scanNow;

  /// No description provided for @rescan.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get rescan;

  /// No description provided for @scanListing.
  ///
  /// In en, this message translates to:
  /// **'Looking through your media…'**
  String get scanListing;

  /// No description provided for @scanHashing.
  ///
  /// In en, this message translates to:
  /// **'Comparing files… {done} of {total}'**
  String scanHashing(int done, int total);

  /// No description provided for @scanFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{formattedCount} files}} · {size} so far'**
  String scanFound(int count, String formattedCount, String size);

  /// No description provided for @scanNoAccess.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open the folder any more. Access may have been removed in system settings, or WhatsApp moved its files. Choose the folder again.'**
  String get scanNoAccess;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'The scan didn\'t finish. Please try again.'**
  String get scanFailed;

  /// No description provided for @scanPartial.
  ///
  /// In en, this message translates to:
  /// **'Some folders couldn\'t be read and are not included.'**
  String get scanPartial;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @totalFiles.
  ///
  /// In en, this message translates to:
  /// **'in {count, plural, =1{1 file} other{{formatted} files}}'**
  String totalFiles(int count, String formatted);

  /// No description provided for @fileCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{formatted} files}}'**
  String fileCount(int count, String formatted);

  /// No description provided for @cleanUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean up'**
  String get cleanUpTitle;

  /// No description provided for @groupLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest files'**
  String get groupLargest;

  /// No description provided for @groupLargestDescription.
  ///
  /// In en, this message translates to:
  /// **'The biggest files, 1 MB and up.'**
  String get groupLargestDescription;

  /// No description provided for @groupOldForwards.
  ///
  /// In en, this message translates to:
  /// **'Old forwards and memes'**
  String get groupOldForwards;

  /// No description provided for @groupOldForwardsDescription.
  ///
  /// In en, this message translates to:
  /// **'Received photos, GIFs and short videos older than {months, plural, =1{1 month} other{{months} months}}.'**
  String groupOldForwardsDescription(int months);

  /// No description provided for @groupSentCopies.
  ///
  /// In en, this message translates to:
  /// **'Sent media copies'**
  String get groupSentCopies;

  /// No description provided for @groupSentCopiesDescription.
  ///
  /// In en, this message translates to:
  /// **'Copies of media you sent. The originals usually stay in your gallery.'**
  String get groupSentCopiesDescription;

  /// No description provided for @groupEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get groupEmpty;

  /// No description provided for @typeVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get typeVideos;

  /// No description provided for @typeImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get typeImages;

  /// No description provided for @typeVoiceNotes.
  ///
  /// In en, this message translates to:
  /// **'Voice notes'**
  String get typeVoiceNotes;

  /// No description provided for @typeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get typeAudio;

  /// No description provided for @typeDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get typeDocuments;

  /// No description provided for @typeStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get typeStickers;

  /// No description provided for @typeGifs.
  ///
  /// In en, this message translates to:
  /// **'GIFs'**
  String get typeGifs;

  /// No description provided for @typeStatuses.
  ///
  /// In en, this message translates to:
  /// **'Statuses'**
  String get typeStatuses;

  /// No description provided for @typeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get typeOther;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to select. Touch and hold to open.'**
  String get reviewHint;

  /// No description provided for @reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing left here.'**
  String get reviewEmpty;

  /// No description provided for @previewHint.
  ///
  /// In en, this message translates to:
  /// **'preview'**
  String get previewHint;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;

  /// No description provided for @sortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortTooltip;

  /// No description provided for @sortLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest first'**
  String get sortLargest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldest;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @selectedSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{formatted} selected}} · {size}'**
  String selectedSummary(int count, String formatted, String size);

  /// No description provided for @moveToTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get moveToTrash;

  /// No description provided for @moveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Move {count, plural, =1{1 file} other{{formatted} files}} to the trash?'**
  String moveConfirmTitle(int count, String formatted);

  /// No description provided for @moveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{size} goes to the app\'s trash. You can restore anything from there for {days, plural, =1{1 day} other{{days} days}}. The space is freed when the trash is emptied.'**
  String moveConfirmBody(String size, int days);

  /// No description provided for @movingProgress.
  ///
  /// In en, this message translates to:
  /// **'Moving to the trash… {done} of {total}'**
  String movingProgress(int done, int total);

  /// No description provided for @moveFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The file couldn\'t be moved.} other{The files couldn\'t be moved.}} Try scanning again.'**
  String moveFailed(int count);

  /// No description provided for @movedTitle.
  ///
  /// In en, this message translates to:
  /// **'Moved {count, plural, =1{1 file} other{{formatted} files}} ({size}) to the trash'**
  String movedTitle(int count, String formatted, String size);

  /// No description provided for @movedBody.
  ///
  /// In en, this message translates to:
  /// **'Delete them now to free the space, or keep them in the trash for {days, plural, =1{1 day} other{{days} days}} in case you change your mind.'**
  String movedBody(int days);

  /// No description provided for @someNotMoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file couldn\'t be moved and was left where it was.} other{{count} files couldn\'t be moved and were left where they were.}}'**
  String someNotMoved(int count);

  /// No description provided for @keepInTrash.
  ///
  /// In en, this message translates to:
  /// **'Keep for {days, plural, =1{1 day} other{{days} days}}'**
  String keepInTrash(int days);

  /// No description provided for @deleteNow.
  ///
  /// In en, this message translates to:
  /// **'Delete now'**
  String get deleteNow;

  /// No description provided for @freed.
  ///
  /// In en, this message translates to:
  /// **'Freed {size}'**
  String freed(String size);

  /// No description provided for @freedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Freed so far: {size}'**
  String freedSoFar(String size);

  /// No description provided for @detailFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get detailFolder;

  /// No description provided for @detailSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get detailSize;

  /// No description provided for @detailDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get detailDate;

  /// No description provided for @detailType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get detailType;

  /// No description provided for @openWith.
  ///
  /// In en, this message translates to:
  /// **'Open with…'**
  String get openWith;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @noAppToOpen.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open this file.'**
  String get noAppToOpen;

  /// No description provided for @emptyTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty trash'**
  String get emptyTrash;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty'**
  String get trashEmpty;

  /// No description provided for @trashInfo.
  ///
  /// In en, this message translates to:
  /// **'Files here are deleted for good after {days, plural, =1{1 day} other{{days} days}}. Restore puts them back where they were.'**
  String trashInfo(int days);

  /// No description provided for @trashCardTitle.
  ///
  /// In en, this message translates to:
  /// **'In the trash: {size}'**
  String trashCardTitle(String size);

  /// No description provided for @trashCardBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{formatted} files}}, deleted for good after {days, plural, =1{1 day} other{{days} days}}'**
  String trashCardBody(int count, String formatted, int days);

  /// No description provided for @deletedForGoodIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Deleted for good today} =1{Deleted for good in 1 day} other{Deleted for good in {days} days}}'**
  String deletedForGoodIn(int days);

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get deleteForever;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {count, plural, =1{1 file} other{{formatted} files}} for good?'**
  String deleteConfirmTitle(int count, String formatted);

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This frees {size}. You can\'t undo this.'**
  String deleteConfirmBody(String size);

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file couldn\'t be deleted.} other{{count} files couldn\'t be deleted.}}'**
  String deleteFailed(int count);

  /// No description provided for @restoreCount.
  ///
  /// In en, this message translates to:
  /// **'Restore ({count})'**
  String restoreCount(int count);

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Restored 1 file.} other{Restored {count} files.}}'**
  String restored(int count);

  /// No description provided for @restoreFolderGone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file stayed in the trash because its folder no longer exists.} other{{count} files stayed in the trash because their folder no longer exists.}}'**
  String restoreFolderGone(int count);

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file couldn\'t be restored.} other{{count} files couldn\'t be restored.}}'**
  String restoreFailed(int count);

  /// No description provided for @settingsTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get settingsTrash;

  /// No description provided for @trashDaysSetting.
  ///
  /// In en, this message translates to:
  /// **'Keep deleted files for'**
  String get trashDaysSetting;

  /// No description provided for @settingsGroups.
  ///
  /// In en, this message translates to:
  /// **'Smart groups'**
  String get settingsGroups;

  /// No description provided for @oldMonthsSetting.
  ///
  /// In en, this message translates to:
  /// **'Old means older than'**
  String get oldMonthsSetting;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String months(int count);

  /// No description provided for @settingsFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get settingsFolders;

  /// No description provided for @removeAccess.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get removeAccess;

  /// No description provided for @removeAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove access to {app}?'**
  String removeAccessTitle(String app);

  /// No description provided for @removeAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Files from this folder that are in the trash are deleted for good first. Nothing else is changed.'**
  String get removeAccessBody;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'No internet permission, no analytics, no ads. Everything happens on your phone.'**
  String get privacyBody;

  /// No description provided for @aboutAndLicenses.
  ///
  /// In en, this message translates to:
  /// **'About and licenses'**
  String get aboutAndLicenses;

  /// No description provided for @legalese.
  ///
  /// In en, this message translates to:
  /// **'Open source under the MIT license.'**
  String get legalese;

  /// No description provided for @chooseFolderAgain.
  ///
  /// In en, this message translates to:
  /// **'Choose folder again'**
  String get chooseFolderAgain;

  /// No description provided for @byTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'By type'**
  String get byTypeTitle;

  /// No description provided for @groupDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Exact duplicates'**
  String get groupDuplicates;

  /// No description provided for @groupDuplicatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Extra copies of identical files. The oldest copy of each is kept and never listed here.'**
  String get groupDuplicatesDescription;

  /// No description provided for @trashTooltip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Trash} =1{Trash, 1 file} other{Trash, {count} files}}'**
  String trashTooltip(int count);

  /// No description provided for @tabClean.
  ///
  /// In en, this message translates to:
  /// **'Clean up'**
  String get tabClean;

  /// No description provided for @tabFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get tabFiles;

  /// No description provided for @filesTitle.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesTitle;

  /// No description provided for @filesIntro.
  ///
  /// In en, this message translates to:
  /// **'Browse the folders you chose, open anything right here, and copy, move, rename, compress or delete files.'**
  String get filesIntro;

  /// No description provided for @chooseOtherFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose another folder'**
  String get chooseOtherFolder;

  /// No description provided for @accessOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Other folders work too, for example Telegram, Download or Camera: tap Choose another folder and pick one.'**
  String get accessOtherHint;

  /// No description provided for @folderStats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{formatted} files}} · {size}'**
  String folderStats(int count, String formatted, String size);

  /// No description provided for @folderEmpty.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty'**
  String get folderEmpty;

  /// No description provided for @folderLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this folder. It may have been moved or deleted.'**
  String get folderLoadFailed;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in this folder'**
  String get searchHint;

  /// No description provided for @searchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTooltip;

  /// No description provided for @searchClose.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get searchClose;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing here matches \"{query}\".'**
  String searchNoResults(String query);

  /// No description provided for @viewAsGrid.
  ///
  /// In en, this message translates to:
  /// **'Show as grid'**
  String get viewAsGrid;

  /// No description provided for @viewAsList.
  ///
  /// In en, this message translates to:
  /// **'Show as list'**
  String get viewAsList;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortSmallest.
  ///
  /// In en, this message translates to:
  /// **'Smallest first'**
  String get sortSmallest;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{formatted} selected}}'**
  String selectedCount(int count, String formatted);

  /// No description provided for @cancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get cancelSelection;

  /// No description provided for @fileMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'More actions for {name}'**
  String fileMenuTooltip(String name);

  /// No description provided for @actionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get actionOpen;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionRename;

  /// No description provided for @actionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get actionDetails;

  /// No description provided for @actionMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get actionMore;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @shareTooMany.
  ///
  /// In en, this message translates to:
  /// **'Share up to {max} files at a time.'**
  String shareTooMany(int max);

  /// No description provided for @renameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename file'**
  String get renameTitle;

  /// No description provided for @renameLabel.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get renameLabel;

  /// No description provided for @renameWarning.
  ///
  /// In en, this message translates to:
  /// **'A chat app may no longer show a file after it is renamed.'**
  String get renameWarning;

  /// No description provided for @renameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a name.'**
  String get renameEmpty;

  /// No description provided for @renameBadCharacter.
  ///
  /// In en, this message translates to:
  /// **'A name can\'t contain / \\ : * ? \" < > |'**
  String get renameBadCharacter;

  /// No description provided for @renameReserved.
  ///
  /// In en, this message translates to:
  /// **'That name can\'t be used.'**
  String get renameReserved;

  /// No description provided for @renameTooLong.
  ///
  /// In en, this message translates to:
  /// **'That name is too long.'**
  String get renameTooLong;

  /// No description provided for @renameTaken.
  ///
  /// In en, this message translates to:
  /// **'This folder already has a file with that name.'**
  String get renameTaken;

  /// No description provided for @renameFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t rename the file.'**
  String get renameFailed;

  /// No description provided for @renamed.
  ///
  /// In en, this message translates to:
  /// **'Renamed to {name}.'**
  String renamed(String name);

  /// No description provided for @detailName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get detailName;

  /// No description provided for @detailDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get detailDimensions;

  /// No description provided for @detailDuration.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get detailDuration;

  /// No description provided for @dimensions.
  ///
  /// In en, this message translates to:
  /// **'{width} × {height}'**
  String dimensions(int width, int height);

  /// No description provided for @viewerPosition.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String viewerPosition(int index, int total);

  /// No description provided for @viewerNoPreview.
  ///
  /// In en, this message translates to:
  /// **'This kind of file can\'t be shown here.'**
  String get viewerNoPreview;

  /// No description provided for @viewerCantPlay.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be played here.'**
  String get viewerCantPlay;

  /// No description provided for @viewerCantShow.
  ///
  /// In en, this message translates to:
  /// **'This file couldn\'t be opened. It may be damaged.'**
  String get viewerCantShow;

  /// No description provided for @viewerPdfLocked.
  ///
  /// In en, this message translates to:
  /// **'This PDF needs a password. Open it with another app.'**
  String get viewerPdfLocked;

  /// No description provided for @viewerTextTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only the beginning of this file is shown.'**
  String get viewerTextTruncated;

  /// No description provided for @pdfPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String pdfPage(int page, int total);

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerReplay.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playerReplay;

  /// No description provided for @playerMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get playerMute;

  /// No description provided for @playerUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get playerUnmute;

  /// No description provided for @playerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playerSpeed;

  /// No description provided for @playerSpeedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get playerSpeedNormal;

  /// No description provided for @playerLoopOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat is on'**
  String get playerLoopOn;

  /// No description provided for @playerLoopOff.
  ///
  /// In en, this message translates to:
  /// **'Repeat is off'**
  String get playerLoopOff;

  /// No description provided for @playerFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get playerFullscreen;

  /// No description provided for @playerExitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get playerExitFullscreen;

  /// No description provided for @playerBack.
  ///
  /// In en, this message translates to:
  /// **'Back {seconds} seconds'**
  String playerBack(int seconds);

  /// No description provided for @playerForward.
  ///
  /// In en, this message translates to:
  /// **'Forward {seconds} seconds'**
  String playerForward(int seconds);

  /// No description provided for @playerSkipped.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String playerSkipped(int seconds);

  /// No description provided for @playerPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get playerPosition;

  /// No description provided for @openHint.
  ///
  /// In en, this message translates to:
  /// **'open'**
  String get openHint;

  /// No description provided for @browseHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to open. Touch and hold to select.'**
  String get browseHint;

  /// No description provided for @viewerToggleControls.
  ///
  /// In en, this message translates to:
  /// **'Show or hide the controls'**
  String get viewerToggleControls;

  /// No description provided for @playerLock.
  ///
  /// In en, this message translates to:
  /// **'Lock the controls'**
  String get playerLock;

  /// No description provided for @playerUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get playerUnlock;

  /// No description provided for @playerLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get playerLocked;

  /// No description provided for @playerFitFit.
  ///
  /// In en, this message translates to:
  /// **'Fit to screen'**
  String get playerFitFit;

  /// No description provided for @playerFitCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop to fill'**
  String get playerFitCrop;

  /// No description provided for @playerFitStretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get playerFitStretch;

  /// No description provided for @playerAspect.
  ///
  /// In en, this message translates to:
  /// **'Picture size: {mode}'**
  String playerAspect(String mode);

  /// No description provided for @playerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous file'**
  String get playerPrevious;

  /// No description provided for @playerNext.
  ///
  /// In en, this message translates to:
  /// **'Next file'**
  String get playerNext;

  /// No description provided for @playerRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get playerRepeat;

  /// No description provided for @playerSleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get playerSleepTimer;

  /// No description provided for @playerSleepTimerSet.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer · {minutes} min'**
  String playerSleepTimerSet(int minutes);

  /// No description provided for @sleepOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sleepOff;

  /// No description provided for @sleepMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String sleepMinutes(int minutes);

  /// No description provided for @sleepIn.
  ///
  /// In en, this message translates to:
  /// **'Pauses in {minutes} min'**
  String sleepIn(int minutes);

  /// No description provided for @sleepTimerOff.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer off'**
  String get sleepTimerOff;

  /// No description provided for @playerSaveFrame.
  ///
  /// In en, this message translates to:
  /// **'Save this frame as a photo'**
  String get playerSaveFrame;

  /// No description provided for @frameSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String frameSaved(String name);

  /// No description provided for @frameSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save this frame'**
  String get frameSaveFailed;

  /// No description provided for @resumedFrom.
  ///
  /// In en, this message translates to:
  /// **'Carrying on from {time}'**
  String resumedFrom(String time);

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @accessFolderOption.
  ///
  /// In en, this message translates to:
  /// **'Or choose one folder'**
  String get accessFolderOption;

  /// No description provided for @actionCompress.
  ///
  /// In en, this message translates to:
  /// **'Compress'**
  String get actionCompress;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get actionCreate;

  /// No description provided for @actionExtract.
  ///
  /// In en, this message translates to:
  /// **'Extract here'**
  String get actionExtract;

  /// No description provided for @actionMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get actionMove;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @addFavourite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get addFavourite;

  /// No description provided for @removeFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get removeFavourite;

  /// No description provided for @allFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse all your files'**
  String get allFilesTitle;

  /// No description provided for @allFilesBody.
  ///
  /// In en, this message translates to:
  /// **'Allow access to all files to use Chat Media Cleaner as a file manager: browse your whole phone and memory card, copy, move, compress and clean up anything. Files stay on your phone; the app has no internet permission.'**
  String get allFilesBody;

  /// No description provided for @allFilesAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Use the app as a full file manager for your phone and memory card. Your chat apps\' media folders are then found for you, with no folder picking. Your files never leave your phone.'**
  String get allFilesAccessBody;

  /// No description provided for @allFilesWithout.
  ///
  /// In en, this message translates to:
  /// **'Without it, the app works in the folders you choose.'**
  String get allFilesWithout;

  /// No description provided for @allowAllFiles.
  ///
  /// In en, this message translates to:
  /// **'Allow access to all files'**
  String get allowAllFiles;

  /// No description provided for @allFilesOn.
  ///
  /// In en, this message translates to:
  /// **'All files access is on.'**
  String get allFilesOn;

  /// No description provided for @allFilesDeclined.
  ///
  /// In en, this message translates to:
  /// **'All files access is off. You can still work in the folders you choose.'**
  String get allFilesDeclined;

  /// No description provided for @allFilesGranted.
  ///
  /// In en, this message translates to:
  /// **'All files access is on. Your storage is in the Files tab.'**
  String get allFilesGranted;

  /// No description provided for @allFilesSetting.
  ///
  /// In en, this message translates to:
  /// **'All files access'**
  String get allFilesSetting;

  /// No description provided for @allFilesSettingOn.
  ///
  /// In en, this message translates to:
  /// **'On. To turn it off, use Android\'s settings for this app.'**
  String get allFilesSettingOn;

  /// No description provided for @allFilesSettingOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Tap to allow it and browse your whole phone.'**
  String get allFilesSettingOff;

  /// No description provided for @archiveDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveDefaultName;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Kinds of files'**
  String get categoriesTitle;

  /// No description provided for @categoryImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get categoryImages;

  /// No description provided for @categoryVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get categoryVideos;

  /// No description provided for @categoryAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get categoryAudio;

  /// No description provided for @categoryDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get categoryDocuments;

  /// No description provided for @categoryArchives.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get categoryArchives;

  /// No description provided for @categoryApps.
  ///
  /// In en, this message translates to:
  /// **'Apps (APK)'**
  String get categoryApps;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @chosenFoldersTitle.
  ///
  /// In en, this message translates to:
  /// **'Your folders'**
  String get chosenFoldersTitle;

  /// No description provided for @clearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear recent files'**
  String get clearRecent;

  /// No description provided for @clipboardCopyHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item to copy.} other{{count} items to copy.}} Open a folder and tap Paste here.'**
  String clipboardCopyHint(int count);

  /// No description provided for @clipboardMoveHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item to move.} other{{count} items to move.}} Open a folder and tap Move here.'**
  String clipboardMoveHint(int count);

  /// No description provided for @clipboardCopyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item to copy} other{{formatted} items to copy}}'**
  String clipboardCopyCount(int count, String formatted);

  /// No description provided for @clipboardMoveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item to move} other{{formatted} items to move}}'**
  String clipboardMoveCount(int count, String formatted);

  /// No description provided for @compressTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Compress 1 item} other{Compress {count} items}}'**
  String compressTitle(int count);

  /// No description provided for @compressed.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}.'**
  String compressed(String name);

  /// No description provided for @detailContains.
  ///
  /// In en, this message translates to:
  /// **'Contains'**
  String get detailContains;

  /// No description provided for @detailTypeFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get detailTypeFolder;

  /// No description provided for @duplicateFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Duplicate files'**
  String get duplicateFilesTitle;

  /// No description provided for @duplicatesSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No extra copies} =1{1 extra copy · {size}} other{{formatted} extra copies · {size}}}'**
  String duplicatesSummary(int count, String formatted, String size);

  /// No description provided for @extracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting…'**
  String get extracting;

  /// No description provided for @extracted.
  ///
  /// In en, this message translates to:
  /// **'Extracted into {name}.'**
  String extracted(String name);

  /// No description provided for @extractFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t extract that archive. It may be damaged or protected by a password.'**
  String get extractFailed;

  /// No description provided for @favouriteAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name} to favourites.'**
  String favouriteAdded(String name);

  /// No description provided for @favouriteRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name} from favourites.'**
  String favouriteRemoved(String name);

  /// No description provided for @favouritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favouritesTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @findChatFolders.
  ///
  /// In en, this message translates to:
  /// **'Find chat folders'**
  String get findChatFolders;

  /// No description provided for @folderContents.
  ///
  /// In en, this message translates to:
  /// **'{files, plural, =1{1 file} other{{filesFormatted} files}}, {folders, plural, =1{1 folder} other{{foldersFormatted} folders}}'**
  String folderContents(
    int files,
    String filesFormatted,
    int folders,
    String foldersFormatted,
  );

  /// No description provided for @folderCreated.
  ///
  /// In en, this message translates to:
  /// **'Created {name}.'**
  String folderCreated(String name);

  /// No description provided for @folderSizeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t be measured'**
  String get folderSizeUnknown;

  /// No description provided for @internalStorage.
  ///
  /// In en, this message translates to:
  /// **'Internal storage'**
  String get internalStorage;

  /// No description provided for @largeFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Large files'**
  String get largeFilesTitle;

  /// No description provided for @listEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here.'**
  String get listEmpty;

  /// No description provided for @listSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{formatted} files}} · {size}'**
  String listSummary(int count, String formatted, String size);

  /// No description provided for @measuring.
  ///
  /// In en, this message translates to:
  /// **'Measuring…'**
  String get measuring;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @pasteHere.
  ///
  /// In en, this message translates to:
  /// **'Paste here'**
  String get pasteHere;

  /// No description provided for @moveHere.
  ///
  /// In en, this message translates to:
  /// **'Move here'**
  String get moveHere;

  /// No description provided for @movedToTrashUndo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved 1 item to the trash.} other{Moved {formatted} items to the trash.}}'**
  String movedToTrashUndo(int count, String formatted);

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @newFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolderTitle;

  /// No description provided for @newFolderDefaultName.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolderDefaultName;

  /// No description provided for @noChatFoldersTitle.
  ///
  /// In en, this message translates to:
  /// **'No chat folders yet'**
  String get noChatFoldersTitle;

  /// No description provided for @noChatFoldersBody.
  ///
  /// In en, this message translates to:
  /// **'Chat Media Cleaner finds large, duplicate and old WhatsApp media. Find the folders on your phone, or add one with the button above.'**
  String get noChatFoldersBody;

  /// No description provided for @noChatFoldersFound.
  ///
  /// In en, this message translates to:
  /// **'No WhatsApp media folders were found. Add a folder with Add folder.'**
  String get noChatFoldersFound;

  /// No description provided for @noDuplicates.
  ///
  /// In en, this message translates to:
  /// **'No duplicate files found.'**
  String get noDuplicates;

  /// No description provided for @pasteFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item couldn\'t be done.} other{{count} items couldn\'t be done.}}'**
  String pasteFailed(int count);

  /// No description provided for @pasteIntoItself.
  ///
  /// In en, this message translates to:
  /// **'A folder can\'t go inside itself. Open another folder.'**
  String get pasteIntoItself;

  /// No description provided for @pasteProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String pasteProgress(int done, int total);

  /// No description provided for @pastedCopies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Copied 1 item.} other{Copied {formatted} items.}}'**
  String pastedCopies(int count, String formatted);

  /// No description provided for @pastedMoves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved 1 item.} other{Moved {formatted} items.}}'**
  String pastedMoves(int count, String formatted);

  /// No description provided for @placeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available: the app can\'t reach this folder any more.'**
  String get placeUnavailable;

  /// No description provided for @recentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent files'**
  String get recentTitle;

  /// No description provided for @recentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Files you open in the app show up here.'**
  String get recentEmpty;

  /// No description provided for @searchDeepHint.
  ///
  /// In en, this message translates to:
  /// **'Search here and in sub-folders'**
  String get searchDeepHint;

  /// No description provided for @searchSubfolders.
  ///
  /// In en, this message translates to:
  /// **'Search sub-folders too'**
  String get searchSubfolders;

  /// No description provided for @searchHereOnly.
  ///
  /// In en, this message translates to:
  /// **'Search this folder only'**
  String get searchHereOnly;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @showHiddenFiles.
  ///
  /// In en, this message translates to:
  /// **'Show hidden files'**
  String get showHiddenFiles;

  /// No description provided for @storageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageTitle;

  /// No description provided for @storageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s using space, large files and duplicates'**
  String get storageSubtitle;

  /// No description provided for @storageByType.
  ///
  /// In en, this message translates to:
  /// **'By kind of file · {size}'**
  String storageByType(String size);

  /// No description provided for @storageCleanUp.
  ///
  /// In en, this message translates to:
  /// **'Clean up'**
  String get storageCleanUp;

  /// No description provided for @storageScanTitle.
  ///
  /// In en, this message translates to:
  /// **'See what\'s using space'**
  String get storageScanTitle;

  /// No description provided for @storageScanBodyAll.
  ///
  /// In en, this message translates to:
  /// **'Scanning reads file names and sizes across your storage, then compares files of the same size to find duplicates. None of it leaves your phone.'**
  String get storageScanBodyAll;

  /// No description provided for @storageScanBodyFolders.
  ///
  /// In en, this message translates to:
  /// **'Scanning reads file names and sizes in the folders you chose. Allow access to all files to scan your whole phone.'**
  String get storageScanBodyFolders;

  /// No description provided for @storageScanning.
  ///
  /// In en, this message translates to:
  /// **'Looking through your storage…'**
  String get storageScanning;

  /// No description provided for @storageSkipped.
  ///
  /// In en, this message translates to:
  /// **'Some folders can\'t be read by any app (for example other apps\' private data) and are not included.'**
  String get storageSkipped;

  /// No description provided for @toolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsTitle;

  /// No description provided for @volumeUsage.
  ///
  /// In en, this message translates to:
  /// **'{used} of {total} used'**
  String volumeUsage(String used, String total);

  /// No description provided for @volumeFree.
  ///
  /// In en, this message translates to:
  /// **'{free} free'**
  String volumeFree(String free);

  /// No description provided for @promiseFilesStay.
  ///
  /// In en, this message translates to:
  /// **'Your files, their names and your chats never leave your phone.'**
  String get promiseFilesStay;

  /// No description provided for @allFilesBodyOnline.
  ///
  /// In en, this message translates to:
  /// **'Allow access to all files to use Chat Media Cleaner as a file manager: browse your whole phone and memory card, copy, move, compress and clean up anything. Files stay on your phone; the app never uploads them.'**
  String get allFilesBodyOnline;

  /// No description provided for @privacyBodyOnline.
  ///
  /// In en, this message translates to:
  /// **'No ads and no account. Your files, their names and your chats never leave your phone. The app goes online only to check for updates and announcements, to share anonymous statistics if you allow it, and to send feedback you write.'**
  String get privacyBodyOnline;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and feedback'**
  String get settingsPrivacy;

  /// No description provided for @usageSetting.
  ///
  /// In en, this message translates to:
  /// **'Share anonymous statistics'**
  String get usageSetting;

  /// No description provided for @usageSettingBody.
  ///
  /// In en, this message translates to:
  /// **'The app\'s version, your phone\'s language and the days you open the app. Never your files, folders or chats.'**
  String get usageSettingBody;

  /// No description provided for @usageAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Help improve the app?'**
  String get usageAskTitle;

  /// No description provided for @usageAskBody.
  ///
  /// In en, this message translates to:
  /// **'Share anonymous statistics: the app\'s version, your phone\'s language and the days you open the app. Never anything about your files, folders or chats. You can change this in Settings.'**
  String get usageAskBody;

  /// No description provided for @usageAskYes.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get usageAskYes;

  /// No description provided for @usageAskNo.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get usageAskNo;

  /// No description provided for @deleteDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete my statistics'**
  String get deleteDataTitle;

  /// No description provided for @deleteDataBody.
  ///
  /// In en, this message translates to:
  /// **'Deletes this install\'s record and any feedback you sent, and turns sharing off.'**
  String get deleteDataBody;

  /// No description provided for @deleteDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteDataConfirm;

  /// No description provided for @deleteDataDone.
  ///
  /// In en, this message translates to:
  /// **'Deleted. Sharing is now off.'**
  String get deleteDataDone;

  /// No description provided for @deleteDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete right now. Please try again when you\'re online.'**
  String get deleteDataFailed;

  /// No description provided for @versionLine.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String versionLine(String version, int build);

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackIdea;

  /// No description provided for @feedbackProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get feedbackProblem;

  /// No description provided for @feedbackPraise.
  ///
  /// In en, this message translates to:
  /// **'Praise'**
  String get feedbackPraise;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'What should the developer know?'**
  String get feedbackHint;

  /// No description provided for @feedbackDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Sent with the app\'s version and your phone\'s language. Nothing about your files is attached, so please describe the problem in your own words.'**
  String get feedbackDisclosure;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your feedback was sent.'**
  String get feedbackSent;

  /// No description provided for @feedbackOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Please try again when you\'re online.'**
  String get feedbackOffline;

  /// No description provided for @feedbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Please try again.'**
  String get feedbackFailed;

  /// No description provided for @updateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateAction;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'A newer version is available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'Get the latest fixes and features from Google Play.'**
  String get updateAvailableBody;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update needed'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This version of Chat Media Cleaner is no longer supported. Update it from Google Play to carry on. Your files and the app\'s trash are not affected.'**
  String get updateRequiredBody;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that. Please try again.'**
  String get linkFailed;

  /// No description provided for @noticeDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get noticeDismiss;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner console'**
  String get adminTitle;

  /// No description provided for @adminUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This build has no backend. Build it with the Firebase values to use the console (docs/ADMIN.md).'**
  String get adminUnavailable;

  /// No description provided for @adminSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the Google account that has admin access.'**
  String get adminSignInBody;

  /// No description provided for @adminSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get adminSignIn;

  /// No description provided for @adminTestSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Local emulators (debug build)'**
  String get adminTestSignInTitle;

  /// No description provided for @adminEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get adminEmail;

  /// No description provided for @adminPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get adminPassword;

  /// No description provided for @adminTestSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the emulator'**
  String get adminTestSignIn;

  /// No description provided for @adminNotAllowedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not an admin'**
  String get adminNotAllowedTitle;

  /// No description provided for @adminNotAllowedBody.
  ///
  /// In en, this message translates to:
  /// **'This account has no admin access yet. Grant it to the account below (docs/ADMIN.md), then check again.'**
  String get adminNotAllowedBody;

  /// No description provided for @adminAccountId.
  ///
  /// In en, this message translates to:
  /// **'Account id: {uid}'**
  String adminAccountId(String uid);

  /// No description provided for @adminCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get adminCheckAgain;

  /// No description provided for @adminSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get adminSignOut;

  /// No description provided for @adminRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get adminRefresh;

  /// No description provided for @adminTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminTabOverview;

  /// No description provided for @adminTabFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get adminTabFeedback;

  /// No description provided for @adminTabApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get adminTabApp;

  /// No description provided for @adminInstalls.
  ///
  /// In en, this message translates to:
  /// **'Installs'**
  String get adminInstalls;

  /// No description provided for @adminNewToday.
  ///
  /// In en, this message translates to:
  /// **'New today'**
  String get adminNewToday;

  /// No description provided for @adminNew7.
  ///
  /// In en, this message translates to:
  /// **'New, 7 days'**
  String get adminNew7;

  /// No description provided for @adminNew30.
  ///
  /// In en, this message translates to:
  /// **'New, 30 days'**
  String get adminNew30;

  /// No description provided for @adminActiveToday.
  ///
  /// In en, this message translates to:
  /// **'Active today'**
  String get adminActiveToday;

  /// No description provided for @adminActive7.
  ///
  /// In en, this message translates to:
  /// **'Active, 7 days'**
  String get adminActive7;

  /// No description provided for @adminActive30.
  ///
  /// In en, this message translates to:
  /// **'Active, 30 days'**
  String get adminActive30;

  /// No description provided for @adminAway30.
  ///
  /// In en, this message translates to:
  /// **'Not seen for 30+ days'**
  String get adminAway30;

  /// No description provided for @adminOpenedOnce.
  ///
  /// In en, this message translates to:
  /// **'Opened on one day only'**
  String get adminOpenedOnce;

  /// No description provided for @adminNewByDay.
  ///
  /// In en, this message translates to:
  /// **'New installs, last 14 days'**
  String get adminNewByDay;

  /// No description provided for @adminVersions.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get adminVersions;

  /// No description provided for @adminLanguages.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get adminLanguages;

  /// No description provided for @adminNoInstalls.
  ///
  /// In en, this message translates to:
  /// **'No install has reported yet.'**
  String get adminNoInstalls;

  /// No description provided for @adminOverviewNote.
  ///
  /// In en, this message translates to:
  /// **'Counts only installs that share statistics. Active means the app was opened that day.'**
  String get adminOverviewNote;

  /// No description provided for @adminFeedbackOpen.
  ///
  /// In en, this message translates to:
  /// **'Open ({count})'**
  String adminFeedbackOpen(int count);

  /// No description provided for @adminFeedbackDone.
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String adminFeedbackDone(int count);

  /// No description provided for @adminNoFeedback.
  ///
  /// In en, this message translates to:
  /// **'Nothing here.'**
  String get adminNoFeedback;

  /// No description provided for @adminFeedbackMeta.
  ///
  /// In en, this message translates to:
  /// **'{date} · {version} ({build}) · {lang}'**
  String adminFeedbackMeta(String date, String version, int build, String lang);

  /// No description provided for @adminNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get adminNote;

  /// No description provided for @adminNoteValue.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String adminNoteValue(String note);

  /// No description provided for @adminMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get adminMarkDone;

  /// No description provided for @adminReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get adminReopen;

  /// No description provided for @adminDeleteFeedback.
  ///
  /// In en, this message translates to:
  /// **'Delete feedback'**
  String get adminDeleteFeedback;

  /// No description provided for @adminDeleteFeedbackConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this feedback for good?'**
  String get adminDeleteFeedbackConfirm;

  /// No description provided for @adminActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Check the connection, and that this account is still an admin.'**
  String get adminActionFailed;

  /// No description provided for @adminThisBuild.
  ///
  /// In en, this message translates to:
  /// **'This phone runs build {build}.'**
  String adminThisBuild(int build);

  /// No description provided for @adminLatestBuild.
  ///
  /// In en, this message translates to:
  /// **'Build on Google Play'**
  String get adminLatestBuild;

  /// No description provided for @adminLatestBuildHelp.
  ///
  /// In en, this message translates to:
  /// **'Older builds are told a newer version is available. 0 turns this off.'**
  String get adminLatestBuildHelp;

  /// No description provided for @adminMinBuild.
  ///
  /// In en, this message translates to:
  /// **'Oldest build allowed'**
  String get adminMinBuild;

  /// No description provided for @adminMinBuildHelp.
  ///
  /// In en, this message translates to:
  /// **'Builds below this are blocked until they update. 0 blocks nothing.'**
  String get adminMinBuildHelp;

  /// No description provided for @adminAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get adminAnnouncement;

  /// No description provided for @adminAnnouncementHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on the home screen until closed. Leave the title empty for none.'**
  String get adminAnnouncementHelp;

  /// No description provided for @adminNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get adminNoticeTitle;

  /// No description provided for @adminNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get adminNoticeBody;

  /// No description provided for @adminNoticeLink.
  ///
  /// In en, this message translates to:
  /// **'Link (https, optional)'**
  String get adminNoticeLink;

  /// No description provided for @adminSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get adminSaved;

  /// No description provided for @adminProblemMinAboveLatest.
  ///
  /// In en, this message translates to:
  /// **'The oldest build allowed can\'t be above the build on Google Play.'**
  String get adminProblemMinAboveLatest;

  /// No description provided for @adminProblemNoTitle.
  ///
  /// In en, this message translates to:
  /// **'An announcement needs a title.'**
  String get adminProblemNoTitle;

  /// No description provided for @adminProblemBadLink.
  ///
  /// In en, this message translates to:
  /// **'The link must start with https://'**
  String get adminProblemBadLink;

  /// No description provided for @adminBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block older builds?'**
  String get adminBlockTitle;

  /// No description provided for @adminBlockBody.
  ///
  /// In en, this message translates to:
  /// **'Every install below build {build} will only see “Update needed” until it updates. Make sure build {build} or newer is live on Google Play for everyone first.'**
  String adminBlockBody(int build);

  /// No description provided for @adminBlockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Block them'**
  String get adminBlockConfirm;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
