import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SafeUrl {
  SafeUrl._();

  static const _externalSchemes = {'https', 'http', 'tel', 'mailto', 'sms'};

  static const _appSchemes = {'whatsapp'};

  static Uri? _parse(String? raw) {
    if (raw == null) return null;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme.isEmpty) return null;
    return uri;
  }

  static bool isAllowedExternal(String? raw) {
    final uri = _parse(raw);
    if (uri == null) return false;
    final scheme = uri.scheme.toLowerCase();
    return _externalSchemes.contains(scheme) || _appSchemes.contains(scheme);
  }

  static Future<bool> openExternal(String? raw) async {
    final uri = _parse(raw);
    if (uri == null || !isAllowedExternal(raw)) {
      if (kDebugMode) debugPrint('[SafeUrl] link bloqueado: $raw');
      return false;
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static bool isAllowedInWebView(String? raw) {
    final uri = _parse(raw);
    return uri != null && uri.scheme.toLowerCase() == 'https' && uri.host.isNotEmpty;
  }

  static NavigationDecision webViewDecision(NavigationRequest request) {
    if (isAllowedInWebView(request.url)) return NavigationDecision.navigate;

    final scheme = _parse(request.url)?.scheme.toLowerCase();
    if (scheme != null && scheme != 'http' && scheme != 'https') {
      openExternal(request.url);
    } else if (kDebugMode) {
      debugPrint('[SafeUrl] navegação bloqueada na WebView: ${request.url}');
    }
    return NavigationDecision.prevent;
  }
}
