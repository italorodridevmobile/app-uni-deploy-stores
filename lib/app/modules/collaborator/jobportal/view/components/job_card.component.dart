import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/jobportal/internal_job.model.dart';
import '../../../../utils/components/text_app.component.dart';

class JobCardComponent extends StatelessWidget {
  final InternalJobModel data;
  final VoidCallback onTap;

  const JobCardComponent({super.key, required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColor.highlight6.withAlpha(60),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextAppComponent(
                      value: data.cargo ?? '',
                      fontWeight: FontWeight.w800,
                      fontFamily: AppFont.UnimedSlab,
                      color: AppColor.pantone7722C,
                      fontSize: 16,
                    ),
                  ),
                  if (!data.aberta)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.neutral2,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextAppComponent(
                        value: 'Encerrada',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColor.neutral1,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              TextAppComponent(
                value: '${data.area ?? ''} • ${data.setor ?? ''}',
                fontSize: 13,
                color: AppColor.pantone348C,
                fontWeight: FontWeight.w600,
              ),
              const SizedBox(height: 8),
              TextAppComponent(
                value: data.descricaoResumida ?? '',
                fontSize: 13,
                color: AppColor.neutral1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildTag(icon: Icons.place_outlined, label: data.local ?? ''),
                  _buildTag(
                    icon: Icons.badge_outlined,
                    label: data.modalidade?.label ?? '',
                  ),
                  _buildTag(
                    icon: Icons.work_outline,
                    label: data.tipoVaga?.label ?? '',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag({required IconData icon, required String label}) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColor.neutral3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColor.pantone348C),
          const SizedBox(width: 4),
          TextAppComponent(
            value: label,
            fontSize: 11,
            color: AppColor.pantone7722C,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }
}
