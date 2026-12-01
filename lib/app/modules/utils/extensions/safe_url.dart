import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Regras para abrir URLs que vêm de conteúdo dinâmico (backend/painel admin):
/// feed, notícias, eventos, stories, cards da home.
///
/// Sem isso, um link `intent://`, `file://`, `javascript:` ou um esquema de
/// outro app instalado num post do feed seria aberto direto pelo sistema.
class SafeUrl {
  SafeUrl._();

  /// Esquemas que podem ser repassados ao sistema operacional.
  static const _externalSchemes = {'https', 'http', 'tel', 'mailto', 'sms'};

  /// Esquemas de apps conhecidos usados nos conteúdos do Colabora.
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

  /// Abre o link fora do app (navegador/discador/e-mail) se o esquema for
  /// permitido. Retorna `false` e não faz nada caso contrário.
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

  /// Só páginas HTTPS são carregadas dentro da WebView do app.
  static bool isAllowedInWebView(String? raw) {
    final uri = _parse(raw);
    return uri != null && uri.scheme.toLowerCase() == 'https' && uri.host.isNotEmpty;
  }

  /// NavigationDelegate.onNavigationRequest: mantém HTTPS dentro da WebView,
  /// manda tel/mailto/whatsapp para fora e bloqueia todo o resto
  /// (intent://, file://, javascript:, http claro, esquemas de outros apps).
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
