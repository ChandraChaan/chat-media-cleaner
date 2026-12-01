import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] in the app that handles it (Google Play, or a browser).
/// False when nothing could.
Future<bool> openExternally(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    return false;
  }
}
