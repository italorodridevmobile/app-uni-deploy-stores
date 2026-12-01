import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/colleague_follows.controller.dart';
import 'colleague_navigation.dart';
import 'components/colleague_list_view.component.dart';

/// Seguidores ou seguindo de um colega. Argumento: [ColleagueFollowsArgs].
class ColleagueFollowsPage extends StatefulWidget {
  const ColleagueFollowsPage({super.key});

  @override
  State<ColleagueFollowsPage> createState() => _ColleagueFollowsPageState();
}

class _ColleagueFollowsPageState extends State<ColleagueFollowsPage> {
  final String _tag = ColleagueNavigation.nextTag('colleague-follows');
  late final ColleagueFollowsController controller = Get.put(
    ColleagueFollowsController(args: Get.arguments as ColleagueFollowsArgs),
    tag: _tag,
  );

  @override
  void dispose() {
    Get.delete<ColleagueFollowsController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: controller.title,
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: SafeArea(
        child: ColleagueListViewComponent(
          controller: controller,
          emptyMessage: controller.args.followers
              ? 'Ninguém segue ${_firstName(controller.args.name)} ainda.'
              : '${_firstName(controller.args.name)} ainda não segue ninguém.',
        ),
      ),
    );
  }

  String _firstName(String name) {
    final first = name.trim().split(' ').first;
    return first.isEmpty ? 'este colega' : first;
  }
}
