import 'package:app_colabora_unimedjp/app/modules/utils/extensions/safe_url.dart';
import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/progress_app.component.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../utils/components/toolbars/toolbar_app.component.dart';

class WebViewComponent extends StatefulWidget {
  String url;
  WebViewComponent({super.key, required this.url});

  @override
  State<WebViewComponent> createState() => _WebViewComponentState();
}

class _WebViewComponentState extends State<WebViewComponent> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setBackgroundColor(AppColor.background)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onNavigationRequest: SafeUrl.webViewDecision,
        ),
      );

    if (SafeUrl.isAllowedInWebView(widget.url)) {
      _controller.loadRequest(Uri.parse(widget.url));
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await SafeUrl.openExternal(widget.url);
        if (mounted) Navigator.of(context).maybePop();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Vagas solides',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading) const Center(child: ProgressAppComponent()),
          ],
        ),
      ),
    );
  }
}
