import 'dart:typed_data';

import '../../provider/api.provider.dart';

class UniClubRepository {
  ApiProvider api = ApiProvider();

  /// PDF vigente do clube de benefícios (`GET /enterprise-club/pdf`).
  /// Retorna `null` quando não há PDF cadastrado (404) ou em falha de rede.
  Future<Uint8List?> getClubPdf() async {
    return await api.sendGetBytes(router: '/enterprise-club/pdf');
  }
}
