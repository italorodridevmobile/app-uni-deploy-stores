import 'dart:math';

import 'package:get/get.dart';

import '../../../../data/models/collaborator/food_donation.model.dart';
import '../../../../data/repository/collaborator/food_donations.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';

class DonateController extends GetxController {
  final FoodDonationsRepository repo = FoodDonationsRepository();

  static const int maxItems = 30;
  static const int maxPackages = 999;

  int? campaignId;

  final Rxn<FoodCampaignModel> campaign = Rxn<FoodCampaignModel>();
  final RxBool isLoading = false.obs;
  final RxBool error = false.obs;

  final RxList<FoodVariantModel> variants = <FoodVariantModel>[].obs;
  final RxBool isLoadingVariants = false.obs;
  final RxList<DonationCartItem> cart = <DonationCartItem>[].obs;
  final RxBool isSubmitting = false.obs;
  String notes = '';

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

  Future<String?> loadVariants() async {
    if (variants.isNotEmpty) return null;
    if (isLoadingVariants.value) return '';
    isLoadingVariants.value = true;
    String? message;
    try {
      final Response res = await repo.getCampaignVariants(campaignId!);
      if (res.statusCode == 200 && res.body is List) {
        variants.value = (res.body as List)
            .whereType<Map>()
            .map((e) => FoodVariantModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else if (res.statusCode == 1502) {
        message = 'Sua sessão expirou, por favor realize o login novamente!';
      } else {
        final body = res.body;
        message = body is Map && body['message'] != null
            ? 'Erro: ${body['message']}'
            : 'Não foi possível carregar os produtos. Tente novamente.';
      }
    } catch (_) {
      message = 'Não foi possível carregar os produtos. Tente novamente.';
    } finally {
      isLoadingVariants.value = false;
    }
    if (message == null && variants.isEmpty) {
      message = 'Nenhum produto cadastrado para esta campanha. '
          'Use a leitura do código de barras.';
    }
    return message;
  }

  Future<String?> addByBarcode(String barcode) async {
    final code = barcode.replaceAll(RegExp(r'\D'), '');
    if (code.isEmpty) return 'Informe o código de barras.';

    final Response res = await repo.lookupBarcode(code, campaignId!);
    String? message;
    await AuthStatusCode.getStatus(
      res,
      (_) {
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
      },
      (e) => message = res.statusCode == 404
          ? 'Produto não encontrado. Tente escolher pela lista.'
          : '$e',
    );
    return message;
  }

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
