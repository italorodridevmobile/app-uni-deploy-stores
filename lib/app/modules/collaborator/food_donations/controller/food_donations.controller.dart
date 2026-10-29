import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/collaborator/food_donation.model.dart';
import '../../../../data/repository/collaborator/food_donations.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/popup_double_app.component.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../view/components/donation_detail.sheet.dart';

/// Campanhas ativas ("Campanhas") e doações do próprio usuário
/// ("Minhas doações"), com o resumo de moedas ganhas com doações.
class FoodDonationsController extends GetxController {
  final FoodDonationsRepository repo = FoodDonationsRepository();

  static const int _pageSize = 10;

  final RxInt tabIndex = 0.obs;
  final Rxn<DonationPointsSummaryModel> points =
      Rxn<DonationPointsSummaryModel>();

  final RxList<FoodCampaignSummaryModel> campaigns =
      <FoodCampaignSummaryModel>[].obs;
  final RxBool isLoadingCampaigns = false.obs;
  final RxBool isLoadingMoreCampaigns = false.obs;
  final RxBool errorCampaigns = false.obs;
  int _pageCampaigns = 0;
  bool _lastCampaigns = false;

  final RxList<DonationModel> donations = <DonationModel>[].obs;
  final RxBool isLoadingDonations = false.obs;
  final RxBool isLoadingMoreDonations = false.obs;
  final RxBool errorDonations = false.obs;
  int _pageDonations = 0;
  bool _lastDonations = false;

  @override
  void onInit() {
    super.onInit();
    loadPoints();
    loadCampaigns();
    loadDonations();
  }

  Future<void> loadPoints() async {
    final Response res = await repo.getPointsSummary();
    await AuthStatusCode.getStatus(res, (_) {
      if (res.body is Map) {
        points.value = DonationPointsSummaryModel.fromJson(
          Map<String, dynamic>.from(res.body),
        );
      }
    }, (_) {}); // sem resumo, a tela só não exibe o cabeçalho de moedas
  }

  // ---------------------------------------------------------------- campanhas

  Future<void> loadCampaigns() => _loadCampaignsPage(0);

  Future<void> loadMoreCampaigns() async {
    if (_lastCampaigns ||
        isLoadingCampaigns.value ||
        isLoadingMoreCampaigns.value) {
      return;
    }
    await _loadCampaignsPage(_pageCampaigns + 1);
  }

  Future<void> _loadCampaignsPage(int page) async {
    final first = page == 0;
    first
        ? isLoadingCampaigns.value = true
        : isLoadingMoreCampaigns.value = true;
    if (first) errorCampaigns.value = false;

    try {
      final Response res = await repo.getCampaigns(
        page: page,
        size: _pageSize,
        skipLoading: true,
      );
      await AuthStatusCode.getStatus(
        res,
        (_) {
          final items = _parsePage(
            res.body,
            FoodCampaignSummaryModel.fromJson,
          );
          first ? campaigns.value = items : campaigns.addAll(items);
          _pageCampaigns = page;
          _lastCampaigns = _isLast(res.body, page);
        },
        (e) {
          if (first) errorCampaigns.value = true;
        },
      );
    } catch (e) {
      if (first) errorCampaigns.value = true;
    } finally {
      isLoadingCampaigns.value = false;
      isLoadingMoreCampaigns.value = false;
    }
  }

  Future<void> openCampaign(FoodCampaignSummaryModel campaign) async {
    final donated = await Get.toNamed(
      RoutesApp.FOOD_DONATIONS_DONATE,
      arguments: campaign.id,
    );
    if (donated == true) {
      tabIndex.value = 1;
      _snack(
        'Doação registrada! Entregue os alimentos no ponto de coleta. '
        'As moedas são creditadas quando a entrega for confirmada.',
      );
      _reload();
    }
  }

  // ---------------------------------------------------------------- doações

  Future<void> loadDonations() => _loadDonationsPage(0);

  Future<void> loadMoreDonations() async {
    if (_lastDonations ||
        isLoadingDonations.value ||
        isLoadingMoreDonations.value) {
      return;
    }
    await _loadDonationsPage(_pageDonations + 1);
  }

  Future<void> _loadDonationsPage(int page) async {
    final first = page == 0;
    first
        ? isLoadingDonations.value = true
        : isLoadingMoreDonations.value = true;
    if (first) errorDonations.value = false;

    try {
      final Response res = await repo.getMyDonations(
        page: page,
        size: _pageSize,
        skipLoading: true,
      );
      await AuthStatusCode.getStatus(
        res,
        (_) {
          final items = _parsePage(res.body, DonationModel.fromJson);
          first ? donations.value = items : donations.addAll(items);
          _pageDonations = page;
          _lastDonations = _isLast(res.body, page);
        },
        (e) {
          if (first) errorDonations.value = true;
        },
      );
    } catch (e) {
      if (first) errorDonations.value = true;
    } finally {
      isLoadingDonations.value = false;
      isLoadingMoreDonations.value = false;
    }
  }

  /// Carrega o detalhe e abre o modal da doação.
  Future<void> openDonation(int id) async {
    final Response res = await repo.getDonation(id);
    DonationModel? detail;
    await AuthStatusCode.getStatus(res, (_) {
      detail = DonationModel.fromJson(Map<String, dynamic>.from(res.body));
    }, (e) => _snack('$e'));

    if (detail == null) return;
    await showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DonationDetailSheet(data: detail!, controller: this),
    );
  }

  Future<void> cancelDonation(DonationModel data) async {
    var confirmed = false;
    await PopupDoubleAppComponent.show(
      Get.context!,
      imageUrl: '',
      titleText: 'Cancelar doação',
      contentText:
          'Tem certeza que deseja cancelar a doação para "${data.campaignName}"? '
          'Faça isso apenas se não for mais entregar os alimentos.',
      titleButton1: 'Voltar',
      titleButton2: 'Cancelar doação',
      colorTitle: AppColor.pantone348C,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      textColorBtn1: AppColor.pantone348C,
      borderColorBtn1: AppColor.pantone348C,
      borderColorBtn2: AppColor.danger,
      backgroundColorBtn2: AppColor.danger,
      textColorBtn2: Colors.white,
      onPressedBtn2: () => confirmed = true,
    );
    if (!confirmed) return;

    final Response res = await repo.cancelDonation(data.id!);
    await AuthStatusCode.getStatus(res, (_) {
      Get.back();
      _snack('Doação cancelada.');
      _reload();
    }, (e) => _snack('$e'));
  }

  // ---------------------------------------------------------------- helpers

  void _reload() {
    loadPoints();
    loadCampaigns();
    loadDonations();
  }

  void _snack(String text) {
    SnackbarAppComponent.show(Get.context!, text: text);
  }

  List<T> _parsePage<T>(
    dynamic body,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = body is Map ? body['content'] : null;
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  bool _isLast(dynamic body, int page) {
    if (body is! Map) return true;
    final totalPages = body['totalPages'];
    return totalPages is! int || page + 1 >= totalPages;
  }
}
