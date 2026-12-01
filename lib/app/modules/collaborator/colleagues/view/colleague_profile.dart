import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/collaborator/colleague.model.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/colleague_follows.controller.dart';
import '../controller/colleague_profile.controller.dart';
import 'colleague_navigation.dart';
import 'components/colleague_avatar.component.dart';
import 'components/edit_bio.sheet.dart';
import 'components/follow_button.component.dart';
import 'components/ranking_card.component.dart';

/// Perfil de um colega, estilo Instagram. Argumento: userId (String) ou null
/// para o próprio perfil.
class ColleagueProfilePage extends StatefulWidget {
  const ColleagueProfilePage({super.key});

  @override
  State<ColleagueProfilePage> createState() => _ColleagueProfilePageState();
}

class _ColleagueProfilePageState extends State<ColleagueProfilePage> {
  final String _tag = ColleagueNavigation.nextTag('colleague-profile');
  late final ColleagueProfileController controller = Get.put(
    ColleagueProfileController(userId: Get.arguments as String?),
    tag: _tag,
  );

  @override
  void dispose() {
    Get.delete<ColleagueProfileController>(tag: _tag);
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
          child: Obx(
            () => ToolbarAppComponent(
              title: controller.profile.value?.me == true
                  ? 'Meu perfil'
                  : 'Perfil',
              showMenu: false,
              onPressedMenu: () {},
              onPressedBack: () => Get.back(),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          final profile = controller.profile.value;
          if (controller.loading.value && profile == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.pantone348C),
            );
          }
          if (profile == null) {
            return ErrorScreen(
              title: 'Não foi possível carregar o perfil.',
              tryAgainFunction: controller.load,
            );
          }
          return RefreshIndicator(
            color: AppColor.pantone348C,
            onRefresh: controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                _header(profile),
                const SizedBox(height: 16),
                _identity(profile),
                const SizedBox(height: 16),
                _actionButton(context, profile),
                const SizedBox(height: 24),
                RankingCardComponent(ranking: profile.ranking),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// Foto + contadores, como no topo do Instagram.
  Widget _header(ColleagueProfileModel profile) {
    return Row(
      children: [
        Obx(
          () =>
              ColleagueAvatarComponent(bytes: controller.photo.value, size: 88),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _counter(
                value: '${profile.ranking.position}º',
                label: 'no ranking',
              ),
              _counter(
                value: '${profile.followersCount}',
                label: 'seguidores',
                onTap: () => _openFollows(profile, followers: true),
              ),
              _counter(
                value: '${profile.followingCount}',
                label: 'seguindo',
                onTap: () => _openFollows(profile, followers: false),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _counter({
    required String value,
    required String label,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppFont.UnimedSlab,
                color: AppColor.pantone7722C,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontFamily: AppFont.UnimedSans,
                color: AppColor.neutral1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _identity(ColleagueProfileModel profile) {
    final bio = profile.bio;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          profile.name,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            fontFamily: AppFont.UnimedSlab,
            color: AppColor.pantone7722C,
          ),
        ),
        if ((profile.sector ?? '').isNotEmpty)
          Text(
            profile.sector!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFamily: AppFont.UnimedSans,
              color: AppColor.highlight9,
            ),
          ),
        if ((profile.position ?? '').isNotEmpty)
          Text(
            profile.position!,
            style: TextStyle(
              fontSize: 13,
              fontFamily: AppFont.UnimedSans,
              color: AppColor.neutral1,
            ),
          ),
        const SizedBox(height: 8),
        if (bio != null && bio.isNotEmpty)
          Text(
            bio,
            style: TextStyle(
              fontSize: 14,
              height: 1.35,
              fontFamily: AppFont.UnimedSans,
              color: AppColor.textColor,
            ),
          )
        else if (profile.me)
          Text(
            'Adicione uma bio para seus colegas te conhecerem melhor.',
            style: TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              fontFamily: AppFont.UnimedSans,
              color: AppColor.neutral1,
            ),
          ),
      ],
    );
  }

  Widget _actionButton(BuildContext context, ColleagueProfileModel profile) {
    if (profile.me) {
      return OutlinedButton.icon(
        onPressed: () => EditBioSheet.show(
          context,
          initial: profile.bio,
          onSave: controller.saveBio,
        ),
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: const Text('Editar bio'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 36),
          foregroundColor: AppColor.pantone7722C,
          side: const BorderSide(color: AppColor.neutral2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }

    return Obx(
      () => FollowButtonComponent(
        expanded: true,
        following: controller.profile.value?.following ?? false,
        loading: controller.followPending.value,
        onPressed: () async {
          final ok = await controller.toggleFollow();
          if (!ok && context.mounted) {
            SnackbarAppComponent.show(
              context,
              text: 'Não foi possível atualizar. Tente novamente.',
            );
          }
        },
      ),
    );
  }

  void _openFollows(ColleagueProfileModel profile, {required bool followers}) {
    ColleagueNavigation.openFollows(
      ColleagueFollowsArgs(
        userId: profile.userId,
        name: profile.name,
        followers: followers,
      ),
    );
  }
}
