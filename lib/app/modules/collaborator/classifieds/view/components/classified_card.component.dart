import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/classified.model.dart';
import '../../../../utils/components/text_app.component.dart';
import 'classified_photo.component.dart';
import 'classified_status_badge.component.dart';

class ClassifiedCardComponent extends StatelessWidget {
  final ClassifiedSummaryModel data;
  final VoidCallback onTap;

  /// Exibe o status (usado na aba "Meus anúncios").
  final bool showStatus;

  const ClassifiedCardComponent({
    super.key,
    required this.data,
    required this.onTap,
    this.showStatus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColor.highlight6.withAlpha(60),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 112,
              height: 112,
              child: ClassifiedPhotoComponent(url: data.coverPhotoUrl),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showStatus) ...[
                      ClassifiedStatusBadgeComponent(status: data.status),
                      const SizedBox(height: 6),
                    ],
                    TextAppComponent(
                      value: data.title ?? '',
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone7722C,
                      fontSize: 15,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    TextAppComponent(
                      value: data.categoryDescription ?? '',
                      fontSize: 12,
                      color: AppColor.pantone348C,
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 14,
                          color: AppColor.neutral1,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: TextAppComponent(
                            value: data.authorName ?? '',
                            fontSize: 12,
                            color: AppColor.neutral1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    TextAppComponent(
                      value: formatAdDate(data.createdAt),
                      fontSize: 11,
                      color: AppColor.neutral1,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String formatAdDate(String? iso) {
  final date = iso == null ? null : DateTime.tryParse(iso);
  if (date == null) return '';
  return 'Anunciado em ${DateFormat('dd/MM/yyyy').format(date)}';
}
