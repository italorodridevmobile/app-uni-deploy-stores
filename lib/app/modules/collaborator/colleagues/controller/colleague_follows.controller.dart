import 'package:get/get.dart';

import 'colleague_list.controller.dart';

class ColleagueFollowsArgs {
  const ColleagueFollowsArgs({
    required this.userId,
    required this.name,
    required this.followers,
  });

  final String userId;
  final String name;

  final bool followers;
}

class ColleagueFollowsController extends ColleagueListController {
  ColleagueFollowsController({required this.args, super.repository});

  final ColleagueFollowsArgs args;

  String get title => args.followers ? 'Seguidores' : 'Seguindo';

  @override
  void onReady() {
    super.onReady();
    loadFirstPage();
  }

  @override
  Future<Response> fetchPage(int page) => repo.getFollows(
    args.userId,
    followers: args.followers,
    page: page,
    size: ColleagueListController.pageSize,
  );
}
