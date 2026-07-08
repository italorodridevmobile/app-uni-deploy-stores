import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/collaborator/media.model.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../mentalmed/detail-post/view/detail_post.dart';
import '../controller/projects.controller.dart';
import 'components/card_project.dart';

class ProjectsPage extends GetView<ProjectsController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            title: "Projetos",
            showMenu: false,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            TextAppComponent(
              value: 'Projetos da Unimed JP',
              color: AppColor.pantone348C,
              fontSize: 24,
              fontFamily: AppFont.UnimedSlab,
              fontWeight: FontWeight.w300,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            TextAppComponent(
              fontWeight: FontWeight.w400,
              fontSize: 16,
              textAlign: TextAlign.center,
              fontFamily: AppFont.UnimedSans,
              color: AppColor.pantone7722C,
              value: 'Conheça os projetos da Unimed João Pessoa',
            ),
            SizedBox(height: 20),
            Divider(height: 1, color: AppColor.medium),

            Expanded(
              child: ValueListenableBuilder(
                valueListenable: controller.listProjects,
                builder: (context, List<MediaModel> list, child) {
                  if (list.isNotEmpty) {
                    return ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final data = list[index];
                        return CardProject(
                          data: data,
                          onPressed: () {
                            showDetailPostModal(context, data);
                          },
                        );
                      },
                    );
                  } else {
                    return Obx(() {
                      return controller.isLoading.value
                          ? Padding(
                              padding: EdgeInsets.symmetric(vertical: 200),
                              child: ProgressAppComponent(),
                            )
                          : InfoListClearAppComponent(
                              message: 'Nenhum projeto encontrado.',
                            );
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showDetailPostModal(BuildContext context, MediaModel data) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailPostModal(data: data)),
    );
  }
}
