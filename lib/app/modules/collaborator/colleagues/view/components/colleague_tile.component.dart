import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/colleague.model.dart';
import 'colleague_avatar.component.dart';
import 'follow_button.component.dart';

/// Linha da busca / seguidores / seguindo: foto, nome, setor e botão seguir.
class ColleagueTileComponent extends StatelessWidget {
  const ColleagueTileComponent({
    super.key,
    required this.colleague,
    required this.onTap,
    required this.onToggleFollow,
    this.followPending = false,
  });

  final ColleagueSummaryModel colleague;
  final VoidCallback onTap;
  final VoidCallback onToggleFollow;
  final bool followPending;

  @override
  Widget build(BuildContext context) {
    final subtitle = [colleague.sector, colleague.position]
        .where((s) => s != null && s.trim().isNotEmpty)
        .join(' · ');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          spacing: 12,
          children: [
            ColleagueAvatarComponent(base64: colleague.photo, size: 50),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    colleague.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: AppFont.UnimedSlab,
                      fontWeight: FontWeight.w600,
                      color: AppColor.pantone7722C,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: AppFont.UnimedSans,
                        color: AppColor.neutral1,
                      ),
                    ),
                ],
              ),
            ),
            if (colleague.me)
              Text(
                'Você',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: AppFont.UnimedSans,
                  color: AppColor.neutral1,
                ),
              )
            else
              FollowButtonComponent(
                following: colleague.following,
                loading: followPending,
                onPressed: onToggleFollow,
              ),
          ],
        ),
      ),
    );
  }
}
