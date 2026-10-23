import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/collaborator/classified.model.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../controller/classifieds.controller.dart';
import 'classified_card.component.dart';
import 'classified_photo.component.dart';
import 'classified_status_badge.component.dart';

/// Modal com o detalhe do anúncio: carrossel de fotos, descrição e contato.
/// Para o autor, mostra o status e as ações de editar, encerrar e excluir.
class ClassifiedDetailSheet extends StatefulWidget {
  final ClassifiedModel data;
  final ClassifiedsController controller;

  const ClassifiedDetailSheet({
    super.key,
    required this.data,
    required this.controller,
  });

  @override
  State<ClassifiedDetailSheet> createState() => _ClassifiedDetailSheetState();
}

class _ClassifiedDetailSheetState extends State<ClassifiedDetailSheet> {
  int _currentPhoto = 0;

  ClassifiedModel get data => widget.data;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          // useSafeArea do showModalBottomSheet não protege a borda inferior:
          // sem isto os botões do fim ficam sob a barra de gestos/navegação.
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                _handle(),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: [
                      _carousel(),
                      const SizedBox(height: 16),
                      if (data.isAuthor) ...[
                        _authorStatus(),
                        const SizedBox(height: 12),
                      ],
                      TextAppComponent(
                        value: data.title ?? '',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        fontFamily: AppFont.UnimedSlab,
                        color: AppColor.pantone7722C,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _tag(
                            Icons.sell_outlined,
                            data.categoryDescription ?? '',
                          ),
                          _tag(Icons.person_outline, data.authorName ?? ''),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextAppComponent(
                        value: formatAdDate(data.createdAt),
                        fontSize: 12,
                        color: AppColor.neutral1,
                      ),
                      const SizedBox(height: 16),
                      _sectionTitle('Descrição'),
                      const SizedBox(height: 6),
                      TextAppComponent(
                        value: data.description ?? '',
                        fontSize: 14,
                        color: AppColor.dark,
                        height: 1.5,
                      ),
                      const SizedBox(height: 20),
                      _contact(),
                      const SizedBox(height: 16),
                      _notice(),
                      if (data.isAuthor) ...[
                        const SizedBox(height: 20),
                        _authorActions(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _handle() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const SizedBox(width: 48),
          Expanded(
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColor.neutral2,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _carousel() {
    final photos = data.photos;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: photos.isEmpty
            ? const ClassifiedPhotoComponent(url: null, iconSize: 48)
            : Stack(
                children: [
                  PageView.builder(
                    itemCount: photos.length,
                    onPageChanged: (i) => setState(() => _currentPhoto = i),
                    itemBuilder: (_, i) => Container(
                      color: AppColor.neutral4,
                      child: ClassifiedPhotoComponent(
                        url: photos[i].url,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  if (photos.length > 1)
                    Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < photos.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _currentPhoto ? 18 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == _currentPhoto
                                    ? AppColor.pantone348C
                                    : Colors.white.withAlpha(200),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _authorStatus() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.neutral4,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TextAppComponent(
                value: 'Status do seu anúncio: ',
                fontSize: 13,
                color: AppColor.pantone7722C,
                fontWeight: FontWeight.w600,
              ),
              ClassifiedStatusBadgeComponent(status: data.status),
            ],
          ),
          if (data.status == 'PENDENTE') ...[
            const SizedBox(height: 6),
            TextAppComponent(
              value:
                  'Seu anúncio será exibido para os colegas após a aprovação.',
              fontSize: 12,
              color: AppColor.neutral1,
            ),
          ],
          if (data.status == 'REPROVADO' &&
              (data.rejectionReason ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            TextAppComponent(
              value: 'Motivo: ${data.rejectionReason}',
              fontSize: 12,
              color: Colors.red.shade700,
            ),
            const SizedBox(height: 4),
            TextAppComponent(
              value: 'Edite o anúncio para enviá-lo novamente para análise.',
              fontSize: 12,
              color: AppColor.neutral1,
            ),
          ],
        ],
      ),
    );
  }

  Widget _contact() {
    final phone = data.contact ?? '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.highlight8,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Contato'),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.phone_outlined,
                size: 18,
                color: AppColor.pantone348C,
              ),
              const SizedBox(width: 6),
              TextAppComponent(
                value: _formatPhone(phone),
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColor.pantone7722C,
              ),
            ],
          ),
          if (!data.isAuthor && phone.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ButtonOutlineAppComponent(
                    label: 'Ligar',
                    outlineColor: AppColor.pantone348C,
                    textColor: AppColor.pantone348C,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    onPressed: () => launchUrl(Uri.parse('tel:$phone')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ButtonAppComponent(
                    label: 'WhatsApp',
                    color: AppColor.pantone348C,
                    textColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    onPressed: () => launchUrl(
                      Uri.parse('https://wa.me/55$phone'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _notice() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, size: 16, color: AppColor.neutral1),
        const SizedBox(width: 6),
        Expanded(
          child: TextAppComponent(
            value:
                'As comercializações não podem ser feitas dentro da Unimed João '
                'Pessoa, que também não se responsabiliza por qualquer transação '
                'realizada através deste serviço.',
            fontSize: 11,
            color: AppColor.neutral1,
          ),
        ),
      ],
    );
  }

  Widget _authorActions() {
    final closed = data.status == 'ENCERRADO';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!closed) ...[
          ButtonAppComponent(
            label: 'Editar anúncio',
            color: AppColor.pantone348C,
            textColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onPressed: () {
              Navigator.pop(context);
              widget.controller.editAd(data);
            },
          ),
          const SizedBox(height: 10),
          ButtonOutlineAppComponent(
            label: 'Marcar como vendido / encerrar',
            outlineColor: AppColor.pantone7722C,
            textColor: AppColor.pantone7722C,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onPressed: () => widget.controller.closeAd(data),
          ),
          const SizedBox(height: 10),
        ],
        TextButton.icon(
          onPressed: () => widget.controller.deleteAd(data),
          icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
          label: Text(
            'Excluir anúncio',
            style: TextStyle(color: Colors.red.shade700),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return TextAppComponent(
      value: text,
      fontSize: 15,
      fontWeight: FontWeight.w800,
      fontFamily: AppFont.UnimedSlab,
      color: AppColor.pantone348C,
    );
  }

  Widget _tag(IconData icon, String label) {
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
            fontSize: 12,
            color: AppColor.pantone7722C,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }

  String _formatPhone(String digits) {
    if (digits.length == 11) {
      return '(${digits.substring(0, 2)}) ${digits.substring(2, 7)}-${digits.substring(7)}';
    }
    if (digits.length == 10) {
      return '(${digits.substring(0, 2)}) ${digits.substring(2, 6)}-${digits.substring(6)}';
    }
    return digits;
  }
}
