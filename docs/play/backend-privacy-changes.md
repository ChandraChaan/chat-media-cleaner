# Privacy policy and Data safety changes for a backend-enabled release

**Drafts. Nothing here is published.** They apply only if a build made with the Firebase values
(docs/ADMIN.md) is released. While the offline build ships, the current policy and Data safety answers
stay correct and must not change.

## 1. Privacy policy

Replaces `playstore-builds/app-policies/chat-media-cleaner/privacy.html`. Set the effective date to
the day it is published, and publish it **before** the release reaches users.

```html
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Chat Media Cleaner – Privacy Policy</title><link rel="stylesheet" href="../style.css"></head><body>
<h1>Privacy Policy – Chat Media Cleaner</h1>
<p>Effective date: [DATE OF PUBLICATION]</p>
<p>Chat Media Cleaner (package <code>dev.chandra.chat_media_cleaner</code>) by ChandraChaan Apps is a file manager that also helps you find and remove large, duplicate and old media files saved by chat apps on your phone.</p>
<h2>Your files stay on your phone</h2>
<p>The app never uploads your files, their names, their sizes, the names of your folders, thumbnails, or anything from your chats. Scanning, finding duplicates, previews, the trash and every file operation happen on your phone only.</p>
<h2>Information we collect</h2>
<p>From version [VERSION] the app can go online for three things:</p>
<ul>
<li><strong>App settings from the developer.</strong> When the app opens it downloads a small settings file that says whether a newer version is available and may carry a short announcement. Nothing about you or your phone is sent to get it, apart from what any internet connection reveals (your IP address, which we do not store).</li>
<li><strong>Anonymous statistics, only if you agree.</strong> The app asks once. If you tap Share, it sends, at most once a day: the app's version and build number, your phone's language (for example "en"), and the dates the app was first and last opened. These are stored under a random id created for this install. The id is not linked to your name, e-mail address, phone number, Google account or advertising id. You can turn this off at any time in Settings &rsaquo; Privacy and feedback.</li>
<li><strong>Feedback you choose to send.</strong> If you write to us from Settings &rsaquo; Send feedback, we receive the text you typed, the kind of feedback you picked, the app's version and your phone's language, under the same random id. Please do not put personal information in the text.</li>
</ul>
<p>There are no ads, no advertising or analytics SDKs, no crash reporting and no user accounts.</p>
<h2>Why we collect it</h2>
<p>To know how many people use each version and in which languages, so we can decide what to fix and translate; to read and answer feedback; and to tell you when an update is needed.</p>
<h2>Who processes it</h2>
<p>The data is stored with Google Firebase (Firebase Authentication and Cloud Firestore, Google LLC and Google Ireland Limited), which processes it for us. We do not sell it and do not share it with anyone else.</p>
<h2>How long we keep it, and how to delete it</h2>
<p>In the app, Settings &rsaquo; Privacy and feedback &rsaquo; Delete my statistics deletes this install's record, the feedback it sent and its random id from our servers, and turns sharing off. Install records not updated for 24 months are deleted. You can also write to the address below; because the data is anonymous, tell us the date and text of your feedback so we can find it.</p>
<h2>How the app uses your files</h2>
<p>With "All files access" the app can browse, open, copy, move, rename, compress and delete the files you choose, anywhere on your storage. Without it, the app works only in folders you pick with Android's folder picker. A scan reads file names, sizes and dates, and compares file contents on the phone to find exact duplicates. Files are moved to the trash or deleted only when you choose them. None of this leaves your phone.</p>
<h2>Information stored on your device</h2>
<p>Settings, favourites, recent files, where you stopped each video and the list of files in the app's trash are kept in the app's private storage. Uninstalling the app removes them.</p>
<h2>Children</h2>
<p>The app is not directed at children and does not knowingly collect personal information from them.</p>
<h2>Changes</h2>
<p>Earlier versions of this app (up to [LAST OFFLINE VERSION]) had no internet permission and collected nothing. If this policy changes again, the new version will be posted here with a new date.</p>
<h2>Contact</h2>
<p><a href="mailto:chandrachaan.apps@gmail.com">chandrachaan.apps@gmail.com</a></p>
</body></html>
```

Notes for you:

- "Install records not updated for 24 months are deleted" is a promise the backend does not keep by
  itself. Either delete old records by hand once a year, set a Firestore TTL policy (needs Blaze and a
  dedicated timestamp field), or remove the sentence.
- If statistics become on-by-default (docs/ADMIN.md, decision 5), reword the second bullet: "unless
  you turn it off" instead of "only if you agree".

## 2. Play Console › App content › Data safety

Today: "No data collected", "No data shared". For a backend-enabled release:

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (Firebase uses TLS) |
| Do you provide a way for users to request that their data is deleted? | **Yes** (in-app: Settings › Privacy and feedback › Delete my statistics; and by e-mail) |

Data types to declare (everything else: not collected):

| Category › type | Collected | Shared | Processed ephemerally | Required or optional | Purposes |
|---|---|---|---|---|---|
| App activity › **Other user-generated content** (the feedback text) | Yes | No | No | Optional | App functionality, Developer communications |
| App activity › **App interactions** (first and last day the app was opened) | Yes | No | No | Optional (user can decline / turn off) | Analytics |
| App info and performance › **Diagnostics**: not collected (no crash logs or performance data) | No | | | | |
| Device or other IDs › **Device or other IDs** (the random per-install id from Firebase Authentication) | Yes | No | No | Optional | Analytics, App functionality |

Not collected, and worth double-checking you leave them unticked: Files and docs, Photos and videos,
Audio files, Messages, Contacts, Location, Personal info, Financial info.

"Shared" stays **No**: Google Firebase is a service provider processing the data on your behalf,
which Play's definition does not count as sharing.

Whether an app version and a language code under a random id are "user data" at all is arguable; the
answers above take the cautious reading, which is the one that cannot be called a misdeclaration.

## 3. Other Play texts that become wrong

Not edited in this change; they must be corrected together with a backend-enabled release:

- **Store listing** (`docs/play/store-listing.md`, full description, first paragraph): "the app has no
  internet permission, no account and no ads" → for example "your files never leave your phone; no
  account and no ads".
- **All files access declaration** (`docs/play/all-files-access-declaration.md`): "The app has no
  internet permission: file names and contents never leave the device." → "The app never uploads
  files, file names or file contents; its only network use is an update check, optional anonymous
  version statistics and feedback the user writes." Expect reviewers to look harder at an app that
  holds both All files access and the internet permission.
- **README** privacy section and the `privacyBody` string are already build-aware (the in-app text
  switches by itself); the README says which build has no internet permission.
