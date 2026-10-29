import 'dart:math';

import 'package:get/get.dart';

import '../../../../data/models/collaborator/food_donation.model.dart';
import '../../../../data/repository/collaborator/food_donations.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';

/// Detalhe de uma campanha e montagem da doação: o usuário adiciona produtos
/// lendo o código de barras ou escolhendo da lista e informa as embalagens.
/// A doação fica pendente até a entrega ser conferida pela equipe.
class DonateController extends GetxController {
  final FoodDonationsRepository repo = FoodDonationsRepository();

  static const int maxItems = 30;
  static const int maxPackages = 999;

  /// Lido uma única vez: `Get.arguments` é sobrescrito (com null) quando um
  /// bottom sheet ou diálogo é aberto por cima da tela.
  int? campaignId;

  final Rxn<FoodCampaignModel> campaign = Rxn<FoodCampaignModel>();
  final RxBool isLoading = false.obs;
  final RxBool error = false.obs;

  final RxList<FoodVariantModel> variants = <FoodVariantModel>[].obs;
  final RxList<DonationCartItem> cart = <DonationCartItem>[].obs;
  final RxBool isSubmitting = false.obs;
  String notes = '';

  /// Gerada uma vez por carrinho: reenviar após uma falha de rede não duplica
  /// a doação. Muda sempre que o conteúdo do carrinho muda.
  String _idempotencyKey = _newKey();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    campaignId = args is int ? args : null;
    load();
  }

  Future<void> load() async {
    final id = campaignId;
    if (id == null) {
      error.value = true;
      return;
    }
    isLoading.value = true;
    error.value = false;
    try {
      final Response res = await repo.getCampaign(id);
      await AuthStatusCode.getStatus(res, (_) {
        campaign.value = FoodCampaignModel.fromJson(
          Map<String, dynamic>.from(res.body),
        );
      }, (e) => error.value = true);
    } catch (e) {
      error.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Produtos aceitos na campanha para escolha manual (carregados sob demanda).
  Future<void> loadVariants() async {
    if (variants.isNotEmpty) return;
    final Response res = await repo.getCampaignVariants(campaignId!);
    await AuthStatusCode.getStatus(res, (_) {
      if (res.body is List) {
        variants.value = (res.body as List)
            .whereType<Map>()
            .map((e) => FoodVariantModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }, (e) => _snack('$e'));
  }

  /// Identifica o produto pelo código lido ou digitado e o adiciona ao carrinho.
  /// Retorna a mensagem de erro, ou null se deu certo.
  Future<String?> addByBarcode(String barcode) async {
    final code = barcode.replaceAll(RegExp(r'\D'), '');
    if (code.isEmpty) return 'Informe o código de barras.';

    final Response res = await repo.lookupBarcode(code, campaignId!);
    String? message;
    await AuthStatusCode.getStatus(res, (_) {
      final lookup = BarcodeLookupModel.fromJson(
        Map<String, dynamic>.from(res.body),
      );
      if (lookup.variant == null || !lookup.partOfCampaign) {
        message = 'Este produto não faz parte da cesta desta campanha.';
        return;
      }
      message = addVariant(
        lookup.variant!,
        estimatedPointsPerPackage: lookup.estimatedPointsPerPackage,
      );
    }, (e) => message = res.statusCode == 404
        ? 'Produto não encontrado. Tente escolher pela lista.'
        : '$e');
    return message;
  }

  /// Retorna a mensagem de erro, ou null se o produto foi adicionado.
  String? addVariant(
    FoodVariantModel variant, {
    int? estimatedPointsPerPackage,
  }) {
    final existing = cart.firstWhereOrNull((e) => e.variant.id == variant.id);
    if (existing != null) {
      changePackages(existing, existing.packages + 1);
      return null;
    }
    if (cart.length >= maxItems) {
      return 'A doação pode ter no máximo $maxItems produtos diferentes.';
    }
    cart.add(
      DonationCartItem(
        variant: variant,
        estimatedPointsPerPackage: estimatedPointsPerPackage,
      ),
    );
    _cartChanged();
    return null;
  }

  void changePackages(DonationCartItem item, int packages) {
    if (packages < 1) {
      removeItem(item);
      return;
    }
    item.packages = min(packages, maxPackages);
    cart.refresh();
    _cartChanged();
  }

  void removeItem(DonationCartItem item) {
    cart.remove(item);
    _cartChanged();
  }

  /// Estimativa de moedas, só para os produtos lidos pelo código de barras
  /// (o valor final depende do que for aceito na entrega).
  int get estimatedPoints => cart.fold(
    0,
    (sum, e) => sum + (e.estimatedPointsPerPackage ?? 0) * e.packages,
  );

  Future<void> submit() async {
    if (cart.isEmpty || isSubmitting.value) return;
    isSubmitting.value = true;
    try {
      final Response res = await repo.donate(
        campaignId: campaignId!,
        idempotencyKey: _idempotencyKey,
        data: {
          'items': [
            for (final item in cart)
              {'variantId': item.variant.id, 'packages': item.packages},
          ],
          if (notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      await AuthStatusCode.getStatus(
        res,
        (_) => Get.back(result: true),
        (e) => _snack('$e'),
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void _cartChanged() => _idempotencyKey = _newKey();

  static String _newKey() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  void _snack(String text) {
    SnackbarAppComponent.show(Get.context!, text: text);
  }
}
