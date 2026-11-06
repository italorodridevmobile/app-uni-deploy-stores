import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UnitsComponent extends StatelessWidget {
  const UnitsComponent({super.key});

  static const List<_Unit> unidades = [
    _Unit('Unimed JP | Sede', -7.122350363084891, -34.86734098429644),
    _Unit('Saúde Ocupacional | SOU', -7.1225691779071205, -34.867464554050436),
    _Unit('Hospital | HAUW', -7.129518288476849, -34.85782367949644),
    _Unit('Hospital Pediátrico', -7.129128914465781, -34.85855426988693),
    _Unit('Hospital Medical', -7.122268224487126, -34.85971137588207),
    _Unit(
      'Centro Médico Pediátrico Bessa',
      -7.086329179122509,
      -34.83461372211016,
    ),
    _Unit(
      'Centro Médico Unimed Zona Sul',
      -7.151473640238302,
      -34.83907530420762,
    ),
    _Unit('Clínica Unintegra - Torre', -7.151473640238302, -34.83907530420762),
    _Unit('Unimed Federação Paraiba', -7.123017195319744, -34.86801130616878),
    _Unit('Unimed Dia a Dia', -7.122742853944944, -34.86922868157436),
    _Unit(
      'Unimed | Unidade de Oncologia',
      -7.129814130300561,
      -34.85773878931497,
    ),
    _Unit('Unimed Guarabira', -6.851990385688513, -35.489513911742016),
    _Unit('Espaço Vida', -7.122742853944944, -34.86922868157436),
  ];

  Future<void> _abrirMapa(double lat, double lng) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=$lat,$lng'
      '&travelmode=driving',
    );

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: const Icon(Icons.location_on_outlined, color: Colors.green),
        title: const Text(
          'Unidades',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('Selecione uma unidade para ver a rota'),
        children: unidades.map((unidade) {
          return ListTile(
            leading: const Icon(Icons.map_outlined, size: 21),
            title: Text(unidade.nome),
            trailing: const Icon(Icons.directions, size: 20),
            onTap: () => _abrirMapa(unidade.lat, unidade.lng),
          );
        }).toList(),
      ),
    );
  }
}

class _Unit {
  final String nome;
  final double lat;
  final double lng;

  const _Unit(this.nome, this.lat, this.lng);
}
