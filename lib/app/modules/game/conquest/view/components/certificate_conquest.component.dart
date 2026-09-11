import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../../data/models/game/conquest.model.dart';
import '../../../../utils/extensions/convert.extencion.dart';
import '../../controller/conquest.controller.dart';
import 'list_menu_conquest.component.dart';
import 'view_conquest.component.dart';

class CertificateConquestComponent extends StatelessWidget {
  final ConquestController controller;
  final List<ConquestModel> listConquests;

  const CertificateConquestComponent({
    super.key,
    required this.controller,
    required this.listConquests,
  });

  Future<List<File?>> _convertAllIcons() async {
    final List<File?> files = [];

    for (var conquest in listConquests) {
      final file = await ConvertData.base64ToFile(
        conquest.photo,
        '${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      
      files.add(file);
    }

    return files;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: FutureBuilder<List<File?>>(
        future: _convertAllIcons(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Erro ao carregar ícones: ${snapshot.error}'),
            );
          }
          final icons = snapshot.data ?? [];

          return AnimatedCardsList(
            icons: icons,
            labels: listConquests.map((c) => c.title ?? '').toList(),
            onCardPressed: (int index) async {
              await showModalViewConquest(
                context,
                icons[index],
                listConquests[index],
              );
            },
          );
        },
      ),
    );
  }

  showModalViewConquest(BuildContext context, File? image, ConquestModel data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ViewConquestModal(image: image, data: data, controller: controller),
      ),
    );
  }
}
