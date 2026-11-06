import 'dart:typed_data';

import '../../provider/api.provider.dart';

class UniClubRepository {
  ApiProvider api = ApiProvider();

  Future<Uint8List?> getClubPdf() async {
    return await api.sendGetBytes(router: '/enterprise-club/pdf');
  }
}
