import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';

class ClassifiedsRepository {
  ApiProvider api = ApiProvider();

  Future<Response> getCategories() async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/classificados/categorias', skipLoading: true),
    );
  }

  Future<Response> getClassifieds({
    required int page,
    int size = 10,
    String? category,
    String? search,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/classificados',
        query: {
          'page': '$page',
          'size': '$size',
          if (category != null && category.isNotEmpty) 'categoria': category,
          if (search != null && search.trim().isNotEmpty) 'busca': search.trim(),
        },
        skipLoading: skipLoading,
      ),
    );
  }

  Future<Response> getMyClassifieds({
    required int page,
    int size = 10,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/classificados/meus',
        query: {'page': '$page', 'size': '$size'},
        skipLoading: skipLoading,
      ),
    );
  }

  Future<Response> getClassified(int id) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/classificados/$id'),
    );
  }

  Future<Uint8List?> getPhoto(String url) {
    return api.sendGetBytes(router: url);
  }

  /// Cria ([id] nulo) ou edita um anúncio. O backend recebe multipart com a
  /// parte `dados` (JSON) e a parte `fotos` (arquivos novos).
  Future<Response> saveClassified({
    int? id,
    required Map<String, dynamic> data,
    required List<File> photos,
  }) async {
    final form = FormData({
      'dados': MultipartFile(
        utf8.encode(jsonEncode(data)),
        filename: 'dados.json',
        contentType: 'application/json',
      ),
      'fotos': [
        for (final photo in photos)
          MultipartFile(
            await photo.readAsBytes(),
            filename: photo.path.split(Platform.pathSeparator).last,
            contentType: _contentType(photo.path),
          ),
      ],
    });

    // Sem AsyncExtension.retry: repetir um POST de criação duplicaria o anúncio.
    return id == null
        ? api.sendPostMultipart(router: '/classificados', body: form)
        : api.sendPutMultipart(router: '/classificados/$id', body: form);
  }

  Future<Response> closeClassified(int id) async {
    return await AsyncExtension.retry(
      () => api.sendPatch(router: '/classificados/$id/encerrar'),
    );
  }

  Future<Response> deleteClassified(int id) async {
    return await AsyncExtension.retry(
      () => api.sendDelete(router: '/classificados/$id'),
    );
  }

  String _contentType(String path) {
    return path.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
  }
}
