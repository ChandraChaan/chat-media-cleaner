// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Chat Media Cleaner';

  @override
  String get appWhatsApp => 'WhatsApp';

  @override
  String get appWhatsAppBusiness => 'WhatsApp Business';

  @override
  String get appOtherFolder => 'Chat media folder';

  @override
  String get accessTitle => 'Choose your chat media folder';

  @override
  String get accessBody =>
      'Android keeps WhatsApp photos, videos and voice notes in a folder that other apps can only open if you choose it. Choose it once, and Chat Media Cleaner can show you what\'s taking up space.';

  @override
  String get accessStep1 => 'Tap Choose WhatsApp folder below.';

  @override
  String get accessStep2 =>
      'Android\'s file picker opens at Android › media › com.whatsapp › WhatsApp › Media.';

  @override
  String get accessStep3 => 'Tap Use this folder, then Allow.';

  @override
  String get promiseOnlyFolder =>
      'A folder you choose is the only one the app can open, unless you allow all files.';

  @override
  String get promiseOffline =>
      'No internet permission: nothing ever leaves your phone.';

  @override
  String get promiseReview =>
      'Nothing is deleted until you select files and confirm.';

  @override
  String get promiseTrash =>
      'Deleted files wait in the app\'s trash first, so you can restore them.';

  @override
  String get chooseWhatsAppFolder => 'Choose WhatsApp folder';

  @override
  String get chooseBusinessFolder => 'Choose WhatsApp Business folder';

  @override
  String get accessLegacyHint =>
      'On Android 10 or older, the folder is WhatsApp › Media at the top of your phone\'s storage.';

  @override
  String get notAffiliatedTitle => 'Not affiliated';

  @override
  String get notAffiliated =>
      'Chat Media Cleaner is an independent app. It is not made by, affiliated with or endorsed by WhatsApp or Meta.';

  @override
  String get addFolderTitle => 'Add a folder';

  @override
  String get addFolder => 'Add folder';

  @override
  String folderAdded(String names) {
    return 'Added $names.';
  }

  @override
  String get folderNotChatMedia =>
      'That folder doesn\'t contain WhatsApp media. Choose the Media folder inside WhatsApp, or use Choose another folder.';

  @override
  String get folderPickFailed =>
      'Couldn\'t open the folder picker. Please try again.';

  @override
  String get trashTitle => 'Trash';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get scanPromptTitle => 'Find what\'s taking up space';

  @override
  String get scanPromptBody =>
      'Scanning reads file names, sizes and dates. Nothing is opened, changed or uploaded.';

  @override
  String get scanNow => 'Scan now';

  @override
  String get rescan => 'Scan again';

  @override
  String get scanListing => 'Looking through your media…';

  @override
  String scanHashing(int done, int total) {
    return 'Comparing files… $done of $total';
  }

  @override
  String scanFound(int count, String formattedCount, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formattedCount files',
      one: '1 file',
    );
    return '$_temp0 · $size so far';
  }

  @override
  String get scanNoAccess =>
      'Can\'t open the folder any more. Access may have been removed in system settings, or WhatsApp moved its files. Choose the folder again.';

  @override
  String get scanFailed => 'The scan didn\'t finish. Please try again.';

  @override
  String get scanPartial =>
      'Some folders couldn\'t be read and are not included.';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Try again';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String totalFiles(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted files',
      one: '1 file',
    );
    return 'in $_temp0';
  }

  @override
  String fileCount(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get cleanUpTitle => 'Clean up';

  @override
  String get groupLargest => 'Largest files';

  @override
  String get groupLargestDescription => 'The biggest files, 1 MB and up.';

  @override
  String get groupOldForwards => 'Old forwards and memes';

  @override
  String groupOldForwardsDescription(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return 'Received photos, GIFs and short videos older than $_temp0.';
  }

  @override
  String get groupSentCopies => 'Sent media copies';

  @override
  String get groupSentCopiesDescription =>
      'Copies of media you sent. The originals usually stay in your gallery.';

  @override
  String get groupEmpty => 'Nothing here';

  @override
  String get typeVideos => 'Videos';

  @override
  String get typeImages => 'Images';

  @override
  String get typeVoiceNotes => 'Voice notes';

  @override
  String get typeAudio => 'Audio';

  @override
  String get typeDocuments => 'Documents';

  @override
  String get typeStickers => 'Stickers';

  @override
  String get typeGifs => 'GIFs';

  @override
  String get typeStatuses => 'Statuses';

  @override
  String get typeOther => 'Other';

  @override
  String get reviewHint => 'Tap to select. Touch and hold to open.';

  @override
  String get reviewEmpty => 'Nothing left here.';

  @override
  String get previewHint => 'preview';

  @override
  String get selectAll => 'Select all';

  @override
  String get clearSelection => 'Clear selection';

  @override
  String get sortTooltip => 'Sort';

  @override
  String get sortLargest => 'Largest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortNewest => 'Newest first';

  @override
  String selectedSummary(int count, String formatted, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted selected',
      one: '1 selected',
    );
    return '$_temp0 · $size';
  }

  @override
  String get moveToTrash => 'Move to trash';

  @override
  String moveConfirmTitle(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted files',
      one: '1 file',
    );
    return 'Move $_temp0 to the trash?';
  }

  @override
  String moveConfirmBody(String size, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$size goes to the app\'s trash. You can restore anything from there for $_temp0. The space is freed when the trash is emptied.';
  }

  @override
  String movingProgress(int done, int total) {
    return 'Moving to the trash… $done of $total';
  }

  @override
  String moveFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The files couldn\'t be moved.',
      one: 'The file couldn\'t be moved.',
    );
    return '$_temp0 Try scanning again.';
  }

  @override
  String movedTitle(int count, String formatted, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted files',
      one: '1 file',
    );
    return 'Moved $_temp0 ($size) to the trash';
  }

  @override
  String movedBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Delete them now to free the space, or keep them in the trash for $_temp0 in case you change your mind.';
  }

  @override
  String someNotMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files couldn\'t be moved and were left where they were.',
      one: '1 file couldn\'t be moved and was left where it was.',
    );
    return '$_temp0';
  }

  @override
  String keepInTrash(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Keep for $_temp0';
  }

  @override
  String get deleteNow => 'Delete now';

  @override
  String freed(String size) {
    return 'Freed $size';
  }

  @override
  String freedSoFar(String size) {
    return 'Freed so far: $size';
  }

  @override
  String get detailFolder => 'Folder';

  @override
  String get detailSize => 'Size';

  @override
  String get detailDate => 'Date';

  @override
  String get detailType => 'Type';

  @override
  String get openWith => 'Open with…';

  @override
  String get select => 'Select';

  @override
  String get selected => 'Selected';

  @override
  String get noAppToOpen => 'No app on this phone can open this file.';

  @override
  String get emptyTrash => 'Empty trash';

  @override
  String get trashEmpty => 'The trash is empty';

  @override
  String trashInfo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Files here are deleted for good after $_temp0. Restore puts them back where they were.';
  }

  @override
  String trashCardTitle(String size) {
    return 'In the trash: $size';
  }

  @override
  String trashCardBody(int count, String formatted, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted files',
      one: '1 file',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0, deleted for good after $_temp1';
  }

  @override
  String deletedForGoodIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Deleted for good in $days days',
      one: 'Deleted for good in 1 day',
      zero: 'Deleted for good today',
    );
    return '$_temp0';
  }

  @override
  String get deleteForever => 'Delete for good';

  @override
  String deleteConfirmTitle(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted files',
      one: '1 file',
    );
    return 'Delete $_temp0 for good?';
  }

  @override
  String deleteConfirmBody(String size) {
    return 'This frees $size. You can\'t undo this.';
  }

  @override
  String deleteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files couldn\'t be deleted.',
      one: '1 file couldn\'t be deleted.',
    );
    return '$_temp0';
  }

  @override
  String restoreCount(int count) {
    return 'Restore ($count)';
  }

  @override
  String restored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restored $count files.',
      one: 'Restored 1 file.',
    );
    return '$_temp0';
  }

  @override
  String restoreFolderGone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files stayed in the trash because their folder no longer exists.',
      one: '1 file stayed in the trash because its folder no longer exists.',
    );
    return '$_temp0';
  }

  @override
  String restoreFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files couldn\'t be restored.',
      one: '1 file couldn\'t be restored.',
    );
    return '$_temp0';
  }

  @override
  String get settingsTrash => 'Trash';

  @override
  String get trashDaysSetting => 'Keep deleted files for';

  @override
  String get settingsGroups => 'Smart groups';

  @override
  String get oldMonthsSetting => 'Old means older than';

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
  String get settingsFolders => 'Folders';

  @override
  String get removeAccess => 'Remove access';

  @override
  String removeAccessTitle(String app) {
    return 'Remove access to $app?';
  }

  @override
  String get removeAccessBody =>
      'Files from this folder that are in the trash are deleted for good first. Nothing else is changed.';

  @override
  String get settingsAbout => 'About';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyBody =>
      'No internet permission, no analytics, no ads. Everything happens on your phone.';

  @override
  String get aboutAndLicenses => 'About and licenses';

  @override
  String get legalese => 'Open source under the MIT license.';

  @override
  String get chooseFolderAgain => 'Choose folder again';

  @override
  String get byTypeTitle => 'By type';

  @override
  String get groupDuplicates => 'Exact duplicates';

  @override
  String get groupDuplicatesDescription =>
      'Extra copies of identical files. The oldest copy of each is kept and never listed here.';

  @override
  String trashTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trash, $count files',
      one: 'Trash, 1 file',
      zero: 'Trash',
    );
    return '$_temp0';
  }

  @override
  String get tabClean => 'Clean up';

  @override
  String get tabFiles => 'Files';

  @override
  String get filesTitle => 'Files';

  @override
  String get filesIntro =>
      'Browse the folders you chose, open anything right here, and copy, move, rename, compress or delete files.';

  @override
  String get chooseOtherFolder => 'Choose another folder';

  @override
  String get accessOtherHint =>
      'Other folders work too, for example Telegram, Download or Camera: tap Choose another folder and pick one.';

  @override
  String folderStats(int count, String formatted, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted files',
      one: '1 file',
    );
    return '$_temp0 · $size';
  }

  @override
  String get folderEmpty => 'This folder is empty';

  @override
  String get folderLoadFailed =>
      'Couldn\'t open this folder. It may have been moved or deleted.';

  @override
  String get searchHint => 'Search in this folder';

  @override
  String get searchTooltip => 'Search';

  @override
  String get searchClose => 'Close search';

  @override
  String searchNoResults(String query) {
    return 'Nothing here matches \"$query\".';
  }

  @override
  String get viewAsGrid => 'Show as grid';

  @override
  String get viewAsList => 'Show as list';

  @override
  String get sortName => 'Name';

  @override
  String get sortSmallest => 'Smallest first';

  @override
  String selectedCount(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get cancelSelection => 'Cancel selection';

  @override
  String fileMenuTooltip(String name) {
    return 'More actions for $name';
  }

  @override
  String get actionOpen => 'Open';

  @override
  String get actionShare => 'Share';

  @override
  String get actionRename => 'Rename';

  @override
  String get actionDetails => 'Details';

  @override
  String get actionMore => 'More';

  @override
  String get actionSave => 'Save';

  @override
  String get actionClose => 'Close';

  @override
  String shareTooMany(int max) {
    return 'Share up to $max files at a time.';
  }

  @override
  String get renameTitle => 'Rename file';

  @override
  String get renameLabel => 'File name';

  @override
  String get renameWarning =>
      'A chat app may no longer show a file after it is renamed.';

  @override
  String get renameEmpty => 'Type a name.';

  @override
  String get renameBadCharacter => 'A name can\'t contain / \\ : * ? \" < > |';

  @override
  String get renameReserved => 'That name can\'t be used.';

  @override
  String get renameTooLong => 'That name is too long.';

  @override
  String get renameTaken => 'This folder already has a file with that name.';

  @override
  String get renameFailed => 'Couldn\'t rename the file.';

  @override
  String renamed(String name) {
    return 'Renamed to $name.';
  }

  @override
  String get detailName => 'Name';

  @override
  String get detailDimensions => 'Dimensions';

  @override
  String get detailDuration => 'Length';

  @override
  String dimensions(int width, int height) {
    return '$width × $height';
  }

  @override
  String viewerPosition(int index, int total) {
    return '$index of $total';
  }

  @override
  String get viewerNoPreview => 'This kind of file can\'t be shown here.';

  @override
  String get viewerCantPlay => 'This file can\'t be played here.';

  @override
  String get viewerCantShow =>
      'This file couldn\'t be opened. It may be damaged.';

  @override
  String get viewerPdfLocked =>
      'This PDF needs a password. Open it with another app.';

  @override
  String get viewerTextTruncated => 'Only the beginning of this file is shown.';

  @override
  String pdfPage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerReplay => 'Play again';

  @override
  String get playerMute => 'Mute';

  @override
  String get playerUnmute => 'Unmute';

  @override
  String get playerSpeed => 'Playback speed';

  @override
  String get playerSpeedNormal => 'Normal';

  @override
  String get playerLoopOn => 'Repeat is on';

  @override
  String get playerLoopOff => 'Repeat is off';

  @override
  String get playerFullscreen => 'Full screen';

  @override
  String get playerExitFullscreen => 'Exit full screen';

  @override
  String playerBack(int seconds) {
    return 'Back $seconds seconds';
  }

  @override
  String playerForward(int seconds) {
    return 'Forward $seconds seconds';
  }

  @override
  String playerSkipped(int seconds) {
    return '$seconds s';
  }

  @override
  String get playerPosition => 'Position';

  @override
  String get openHint => 'open';

  @override
  String get browseHint => 'Tap to open. Touch and hold to select.';

  @override
  String get viewerToggleControls => 'Show or hide the controls';

  @override
  String get playerLock => 'Lock the controls';

  @override
  String get playerUnlock => 'Unlock';

  @override
  String get playerLocked => 'Locked';

  @override
  String get playerFitFit => 'Fit to screen';

  @override
  String get playerFitCrop => 'Crop to fill';

  @override
  String get playerFitStretch => 'Stretch';

  @override
  String playerAspect(String mode) {
    return 'Picture size: $mode';
  }

  @override
  String get playerPrevious => 'Previous file';

  @override
  String get playerNext => 'Next file';

  @override
  String get playerRepeat => 'Repeat';

  @override
  String get playerSleepTimer => 'Sleep timer';

  @override
  String playerSleepTimerSet(int minutes) {
    return 'Sleep timer · $minutes min';
  }

  @override
  String get sleepOff => 'Off';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String sleepIn(int minutes) {
    return 'Pauses in $minutes min';
  }

  @override
  String get sleepTimerOff => 'Sleep timer off';

  @override
  String get playerSaveFrame => 'Save this frame as a photo';

  @override
  String frameSaved(String name) {
    return 'Saved $name';
  }

  @override
  String get frameSaveFailed => 'Couldn\'t save this frame';

  @override
  String resumedFrom(String time) {
    return 'Carrying on from $time';
  }

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String get accessFolderOption => 'Or choose one folder';

  @override
  String get actionCompress => 'Compress';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionCreate => 'Create';

  @override
  String get actionExtract => 'Extract here';

  @override
  String get actionMove => 'Move';

  @override
  String get actionUndo => 'Undo';

  @override
  String get addFavourite => 'Add to favourites';

  @override
  String get removeFavourite => 'Remove from favourites';

  @override
  String get allFilesTitle => 'Browse all your files';

  @override
  String get allFilesBody =>
      'Allow access to all files to use Chat Media Cleaner as a file manager: browse your whole phone and memory card, copy, move, compress and clean up anything. Files stay on your phone; the app has no internet permission.';

  @override
  String get allFilesAccessBody =>
      'Use the app as a full file manager for your phone and memory card. Your chat apps\' media folders are then found for you, with no folder picking. Your files never leave your phone.';

  @override
  String get allFilesWithout =>
      'Without it, the app works in the folders you choose.';

  @override
  String get allowAllFiles => 'Allow access to all files';

  @override
  String get allFilesOn => 'All files access is on.';

  @override
  String get allFilesDeclined =>
      'All files access is off. You can still work in the folders you choose.';

  @override
  String get allFilesGranted =>
      'All files access is on. Your storage is in the Files tab.';

  @override
  String get allFilesSetting => 'All files access';

  @override
  String get allFilesSettingOn =>
      'On. To turn it off, use Android\'s settings for this app.';

  @override
  String get allFilesSettingOff =>
      'Off. Tap to allow it and browse your whole phone.';

  @override
  String get archiveDefaultName => 'Archive';

  @override
  String get categoriesTitle => 'Kinds of files';

  @override
  String get categoryImages => 'Images';

  @override
  String get categoryVideos => 'Videos';

  @override
  String get categoryAudio => 'Audio';

  @override
  String get categoryDocuments => 'Documents';

  @override
  String get categoryArchives => 'Archives';

  @override
  String get categoryApps => 'Apps (APK)';

  @override
  String get categoryOther => 'Other';

  @override
  String get chosenFoldersTitle => 'Your folders';

  @override
  String get clearRecent => 'Clear recent files';

  @override
  String clipboardCopyHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items to copy.',
      one: '1 item to copy.',
    );
    return '$_temp0 Open a folder and tap Paste here.';
  }

  @override
  String clipboardMoveHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items to move.',
      one: '1 item to move.',
    );
    return '$_temp0 Open a folder and tap Move here.';
  }

  @override
  String clipboardCopyCount(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted items to copy',
      one: '1 item to copy',
    );
    return '$_temp0';
  }

  @override
  String clipboardMoveCount(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted items to move',
      one: '1 item to move',
    );
    return '$_temp0';
  }

  @override
  String compressTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compress $count items',
      one: 'Compress 1 item',
    );
    return '$_temp0';
  }

  @override
  String compressed(String name) {
    return 'Saved $name.';
  }

  @override
  String get detailContains => 'Contains';

  @override
  String get detailTypeFolder => 'Folder';

  @override
  String get duplicateFilesTitle => 'Duplicate files';

  @override
  String duplicatesSummary(int count, String formatted, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted extra copies · $size',
      one: '1 extra copy · $size',
      zero: 'No extra copies',
    );
    return '$_temp0';
  }

  @override
  String get extracting => 'Extracting…';

  @override
  String extracted(String name) {
    return 'Extracted into $name.';
  }

  @override
  String get extractFailed =>
      'Couldn\'t extract that archive. It may be damaged or protected by a password.';

  @override
  String favouriteAdded(String name) {
    return 'Added $name to favourites.';
  }

  @override
  String favouriteRemoved(String name) {
    return 'Removed $name from favourites.';
  }

  @override
  String get favouritesTitle => 'Favourites';

  @override
  String get filterAll => 'All';

  @override
  String get findChatFolders => 'Find chat folders';

  @override
  String folderContents(
    int files,
    String filesFormatted,
    int folders,
    String foldersFormatted,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$filesFormatted files',
      one: '1 file',
    );
    String _temp1 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$foldersFormatted folders',
      one: '1 folder',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String folderCreated(String name) {
    return 'Created $name.';
  }

  @override
  String get folderSizeUnknown => 'Couldn\'t be measured';

  @override
  String get internalStorage => 'Internal storage';

  @override
  String get largeFilesTitle => 'Large files';

  @override
  String get listEmpty => 'Nothing here.';

  @override
  String listSummary(int count, String formatted, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted files',
      one: '1 file',
    );
    return '$_temp0 · $size';
  }

  @override
  String get measuring => 'Measuring…';

  @override
  String get moreActions => 'More';

  @override
  String get pasteHere => 'Paste here';

  @override
  String get moveHere => 'Move here';

  @override
  String movedToTrashUndo(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $formatted items to the trash.',
      one: 'Moved 1 item to the trash.',
    );
    return '$_temp0';
  }

  @override
  String get nameLabel => 'Name';

  @override
  String get newFolderTitle => 'New folder';

  @override
  String get newFolderDefaultName => 'New folder';

  @override
  String get noChatFoldersTitle => 'No chat folders yet';

  @override
  String get noChatFoldersBody =>
      'Chat Media Cleaner finds large, duplicate and old WhatsApp media. Find the folders on your phone, or add one with the button above.';

  @override
  String get noChatFoldersFound =>
      'No WhatsApp media folders were found. Add a folder with Add folder.';

  @override
  String get noDuplicates => 'No duplicate files found.';

  @override
  String pasteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items couldn\'t be done.',
      one: '1 item couldn\'t be done.',
    );
    return '$_temp0';
  }

  @override
  String get pasteIntoItself =>
      'A folder can\'t go inside itself. Open another folder.';

  @override
  String pasteProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String pastedCopies(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied $formatted items.',
      one: 'Copied 1 item.',
    );
    return '$_temp0';
  }

  @override
  String pastedMoves(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $formatted items.',
      one: 'Moved 1 item.',
    );
    return '$_temp0';
  }

  @override
  String get placeUnavailable =>
      'Not available: the app can\'t reach this folder any more.';

  @override
  String get recentTitle => 'Recent files';

  @override
  String get recentEmpty => 'Files you open in the app show up here.';

  @override
  String get searchDeepHint => 'Search here and in sub-folders';

  @override
  String get searchSubfolders => 'Search sub-folders too';

  @override
  String get searchHereOnly => 'Search this folder only';

  @override
  String get seeAll => 'See all';

  @override
  String get showHiddenFiles => 'Show hidden files';

  @override
  String get storageTitle => 'Storage';

  @override
  String get storageSubtitle =>
      'What\'s using space, large files and duplicates';

  @override
  String storageByType(String size) {
    return 'By kind of file · $size';
  }

  @override
  String get storageCleanUp => 'Clean up';

  @override
  String get storageScanTitle => 'See what\'s using space';

  @override
  String get storageScanBodyAll =>
      'Scanning reads file names and sizes across your storage, then compares files of the same size to find duplicates. None of it leaves your phone.';

  @override
  String get storageScanBodyFolders =>
      'Scanning reads file names and sizes in the folders you chose. Allow access to all files to scan your whole phone.';

  @override
  String get storageScanning => 'Looking through your storage…';

  @override
  String get storageSkipped =>
      'Some folders can\'t be read by any app (for example other apps\' private data) and are not included.';

  @override
  String get toolsTitle => 'Tools';

  @override
  String volumeUsage(String used, String total) {
    return '$used of $total used';
  }

  @override
  String volumeFree(String free) {
    return '$free free';
  }

  @override
  String get promiseFilesStay =>
      'Your files, their names and your chats never leave your phone.';

  @override
  String get allFilesBodyOnline =>
      'Allow access to all files to use Chat Media Cleaner as a file manager: browse your whole phone and memory card, copy, move, compress and clean up anything. Files stay on your phone; the app never uploads them.';

  @override
  String get privacyBodyOnline =>
      'No ads and no account. Your files, their names and your chats never leave your phone. The app goes online only to check for updates and announcements, to share anonymous statistics if you allow it, and to send feedback you write.';

  @override
  String get settingsPrivacy => 'Privacy and feedback';

  @override
  String get usageSetting => 'Share anonymous statistics';

  @override
  String get usageSettingBody =>
      'The app\'s version, your phone\'s language and the days you open the app. Never your files, folders or chats.';

  @override
  String get usageAskTitle => 'Help improve the app?';

  @override
  String get usageAskBody =>
      'Share anonymous statistics: the app\'s version, your phone\'s language and the days you open the app. Never anything about your files, folders or chats. You can change this in Settings.';

  @override
  String get usageAskYes => 'Share';

  @override
  String get usageAskNo => 'No thanks';

  @override
  String get deleteDataTitle => 'Delete my statistics';

  @override
  String get deleteDataBody =>
      'Deletes this install\'s record and any feedback you sent, and turns sharing off.';

  @override
  String get deleteDataConfirm => 'Delete';

  @override
  String get deleteDataDone => 'Deleted. Sharing is now off.';

  @override
  String get deleteDataFailed =>
      'Couldn\'t delete right now. Please try again when you\'re online.';

  @override
  String versionLine(String version, int build) {
    return 'Version $version ($build)';
  }

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackIdea => 'Idea';

  @override
  String get feedbackProblem => 'Problem';

  @override
  String get feedbackPraise => 'Praise';

  @override
  String get feedbackHint => 'What should the developer know?';

  @override
  String get feedbackDisclosure =>
      'Sent with the app\'s version and your phone\'s language. Nothing about your files is attached, so please describe the problem in your own words.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSent => 'Thank you. Your feedback was sent.';

  @override
  String get feedbackOffline =>
      'No connection. Please try again when you\'re online.';

  @override
  String get feedbackFailed => 'Couldn\'t send. Please try again.';

  @override
  String get updateAction => 'Update';

  @override
  String get updateAvailableTitle => 'A newer version is available';

  @override
  String get updateAvailableBody =>
      'Get the latest fixes and features from Google Play.';

  @override
  String get updateRequiredTitle => 'Update needed';

  @override
  String get updateRequiredBody =>
      'This version of Chat Media Cleaner is no longer supported. Update it from Google Play to carry on. Your files and the app\'s trash are not affected.';

  @override
  String get linkFailed => 'Couldn\'t open that. Please try again.';

  @override
  String get noticeDismiss => 'Dismiss';

  @override
  String get adminTitle => 'Owner console';

  @override
  String get adminUnavailable =>
      'This build has no backend. Build it with the Firebase values to use the console (docs/ADMIN.md).';

  @override
  String get adminSignInBody =>
      'Sign in with the Google account that has admin access.';

  @override
  String get adminSignIn => 'Sign in with Google';

  @override
  String get adminTestSignInTitle => 'Local emulators (debug build)';

  @override
  String get adminEmail => 'Email';

  @override
  String get adminPassword => 'Password';

  @override
  String get adminTestSignIn => 'Sign in to the emulator';

  @override
  String get adminNotAllowedTitle => 'Not an admin';

  @override
  String get adminNotAllowedBody =>
      'This account has no admin access yet. Grant it to the account below (docs/ADMIN.md), then check again.';

  @override
  String adminAccountId(String uid) {
    return 'Account id: $uid';
  }

  @override
  String get adminCheckAgain => 'Check again';

  @override
  String get adminSignOut => 'Sign out';

  @override
  String get adminRefresh => 'Refresh';

  @override
  String get adminTabOverview => 'Overview';

  @override
  String get adminTabFeedback => 'Feedback';

  @override
  String get adminTabApp => 'App';

  @override
  String get adminInstalls => 'Installs';

  @override
  String get adminNewToday => 'New today';

  @override
  String get adminNew7 => 'New, 7 days';

  @override
  String get adminNew30 => 'New, 30 days';

  @override
  String get adminActiveToday => 'Active today';

  @override
  String get adminActive7 => 'Active, 7 days';

  @override
  String get adminActive30 => 'Active, 30 days';

  @override
  String get adminAway30 => 'Not seen for 30+ days';

  @override
  String get adminOpenedOnce => 'Opened on one day only';

  @override
  String get adminNewByDay => 'New installs, last 14 days';

  @override
  String get adminVersions => 'App version';

  @override
  String get adminLanguages => 'Phone language';

  @override
  String get adminNoInstalls => 'No install has reported yet.';

  @override
  String get adminOverviewNote =>
      'Counts only installs that share statistics. Active means the app was opened that day.';

  @override
  String adminFeedbackOpen(int count) {
    return 'Open ($count)';
  }

  @override
  String adminFeedbackDone(int count) {
    return 'Done ($count)';
  }

  @override
  String get adminNoFeedback => 'Nothing here.';

  @override
  String adminFeedbackMeta(
    String date,
    String version,
    int build,
    String lang,
  ) {
    return '$date · $version ($build) · $lang';
  }

  @override
  String get adminNote => 'Note';

  @override
  String adminNoteValue(String note) {
    return 'Note: $note';
  }

  @override
  String get adminMarkDone => 'Mark done';

  @override
  String get adminReopen => 'Reopen';

  @override
  String get adminDeleteFeedback => 'Delete feedback';

  @override
  String get adminDeleteFeedbackConfirm => 'Delete this feedback for good?';

  @override
  String get adminActionFailed =>
      'That didn\'t work. Check the connection, and that this account is still an admin.';

  @override
  String adminThisBuild(int build) {
    return 'This phone runs build $build.';
  }

  @override
  String get adminLatestBuild => 'Build on Google Play';

  @override
  String get adminLatestBuildHelp =>
      'Older builds are told a newer version is available. 0 turns this off.';

  @override
  String get adminMinBuild => 'Oldest build allowed';

  @override
  String get adminMinBuildHelp =>
      'Builds below this are blocked until they update. 0 blocks nothing.';

  @override
  String get adminAnnouncement => 'Announcement';

  @override
  String get adminAnnouncementHelp =>
      'Shown on the home screen until closed. Leave the title empty for none.';

  @override
  String get adminNoticeTitle => 'Title';

  @override
  String get adminNoticeBody => 'Message';

  @override
  String get adminNoticeLink => 'Link (https, optional)';

  @override
  String get adminSaved => 'Saved.';

  @override
  String get adminProblemMinAboveLatest =>
      'The oldest build allowed can\'t be above the build on Google Play.';

  @override
  String get adminProblemNoTitle => 'An announcement needs a title.';

  @override
  String get adminProblemBadLink => 'The link must start with https://';

  @override
  String get adminBlockTitle => 'Block older builds?';

  @override
  String adminBlockBody(int build) {
    return 'Every install below build $build will only see “Update needed” until it updates. Make sure build $build or newer is live on Google Play for everyone first.';
  }

  @override
  String get adminBlockConfirm => 'Block them';
}
