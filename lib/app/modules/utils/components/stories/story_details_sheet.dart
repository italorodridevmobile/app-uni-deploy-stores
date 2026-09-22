import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/colors/colors.dart';
import 'story.model.dart';
import 'story_image.dart';

/// Modal (bottom sheet) com os detalhes completos de um Story: o Story em
/// tela cheia não mostra mais a descrição inline — só o botão "Ver
/// detalhes" no rodapé (ver [StoryMetaFooter]), que abre esta sheet.
class StoryDetailsSheet extends StatelessWidget {
  final Story story;

  const StoryDetailsSheet({super.key, required this.story});

  static Future<void> show(BuildContext context, {required Story story}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StoryDetailsSheet(story: story),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = story.title?.trim() ?? '';
    final category = story.category?.trim() ?? '';
    final description = story.description?.trim() ?? '';
    final imageSource = story.bg?.trim().isNotEmpty == true
        ? story.bg
        : story.url;
    final hasImage = (imageSource ?? '').trim().isNotEmpty;

    return FractionallySizedBox(
      heightFactor: 0.75,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColor.neutral3,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title.isNotEmpty ? title : 'Detalhes',
                    style: const TextStyle(
                      color: AppColor.neutral1,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close, color: AppColor.neutral1),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColor.neutral3),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasImage) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: StoryImage(source: imageSource),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (category.isNotEmpty) ...[
                    Text(
                      category.toUpperCase(),
                      style: const TextStyle(
                        color: AppColor.pantone348C,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (description.isNotEmpty)
                    Html(
                      data: description,
                      onLinkTap: (url, attributes, element) async {
                        if (url == null) return;
                        try {
                          await launchUrl(Uri.parse(url));
                        } catch (_) {}
                      },
                    )
                  else
                    const Text(
                      'Sem descrição disponível.',
                      style: TextStyle(color: AppColor.neutral1, fontSize: 13),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
