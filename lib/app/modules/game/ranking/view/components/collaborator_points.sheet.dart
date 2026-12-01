import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../../data/models/game/historic_points.model.dart';
import '../../../../../data/models/game/ranking.model.dart';
import '../../../../../data/repository/game/points.repository.dart';
import '../../../../../data/utils/statuscode_validator.dart';
import '../../../../collaborator/colleagues/view/colleague_navigation.dart';
import '../../../points/enums/level_ranking.enum.dart';
import '../../../points/view/components/list_points.component.dart';

class CollaboratorPointsSheet extends StatefulWidget {
  const CollaboratorPointsSheet({super.key, required this.collaborator});

  final PositionRankingIndividualModel collaborator;

  static Future<void> show(
    BuildContext context, {
    required PositionRankingIndividualModel collaborator,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => CollaboratorPointsSheet(collaborator: collaborator),
    );
  }

  @override
  State<CollaboratorPointsSheet> createState() =>
      _CollaboratorPointsSheetState();
}

class _CollaboratorPointsSheetState extends State<CollaboratorPointsSheet> {
  static const int _pageSize = 10;

  final PointsRepository _repo = PointsRepository();
  final List<HistoricPointsModel> _points = [];

  int _page = 0;
  bool _isLast = false;
  bool _loadingFirst = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPage(0);
  }

  Future<void> _loadPage(int page) async {
    final isFirstPage = page == 0;
    if (isFirstPage) {
      setState(() {
        _loadingFirst = true;
        _error = null;
      });
    } else {
      if (_loadingMore || _isLast || _loadingFirst) return;
      setState(() => _loadingMore = true);
    }

    try {
      final res = await _repo.getHistoricPointsByUser(
        userId: widget.collaborator.userId,
        page: page,
        size: _pageSize,
        skipLoading: true,
      );
      if (!mounted) return;

      await AuthStatusCode.getStatus(
        res,
        (message) {
          final novos = ((res.body['content'] ?? []) as List)
              .map((i) => HistoricPointsModel.fromJson(i))
              .toList();
          final number = res.body['number'] ?? page;
          final totalPages = res.body['totalPages'] ?? 0;

          setState(() {
            if (isFirstPage) _points.clear();
            _points.addAll(novos);
            _page = page;
            _isLast = (number + 1) >= totalPages;
          });
        },
        (error) {
          if (isFirstPage) setState(() => _error = error.toString());
        },
      );
    } catch (_) {
      if (mounted && isFirstPage) {
        setState(() {
          _error = 'Ocorreu um erro ao carregar o histórico de pontos';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loadingFirst = false;
          _loadingMore = false;
        });
      }
    }
  }

  void _loadMoreIfNearEnd(ScrollMetrics metrics) {
    if (metrics.axis == Axis.vertical &&
        metrics.pixels >= metrics.maxScrollExtent - 200) {
      _loadPage(_page + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColor.neutral3,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          _buildHeader(),
          const Divider(height: 1, color: AppColor.neutral3),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final collaborator = widget.collaborator;
    final photo = collaborator.photo;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        spacing: 12,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: photo == null
                ? Image.asset("assets/images/avatar.png", width: 50, height: 50)
                : Image.memory(base64Decode(photo), width: 50, height: 50),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  collaborator.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: AppFont.UnimedSlab,
                    color: AppColor.pantone7722C,
                  ),
                ),
                Text(
                  collaborator.sector,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: AppFont.UnimedSlab,
                    fontWeight: FontWeight.w600,
                    color: AppColor.highlight9,
                  ),
                ),
                Text(
                  '${collaborator.position}º · ${collaborator.score} pontos · '
                  '${LevelRankingEnum.fromPoints(collaborator.score).label}',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: AppFont.UnimedSans,
                    color: AppColor.highlight10,
                  ),
                ),
              ],
            ),
          ),
          if (collaborator.userId != null)
            IconButton(
              tooltip: 'Ver perfil',
              onPressed: () {
                Navigator.of(context).maybePop();
                ColleagueNavigation.openProfile(collaborator.userId);
              },
              icon: const Icon(
                Icons.person_search_outlined,
                color: AppColor.pantone348C,
              ),
            ),
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close, color: AppColor.neutral1),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loadingFirst) {
      return const Center(
        child: CircularProgressIndicator(color: AppColor.pantone348C),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColor.textColor,
                  fontSize: 13,
                  fontFamily: AppFont.UnimedSans,
                ),
              ),
              TextButton(
                onPressed: () => _loadPage(0),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (_points.isEmpty) {
      return Center(
        child: Text(
          'Nenhum ponto registrado até o momento',
          style: TextStyle(
            color: AppColor.textColor,
            fontSize: 13,
            fontFamily: AppFont.UnimedSans,
          ),
        ),
      );
    }

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (metricsInfo) {
        _loadMoreIfNearEnd(metricsInfo.metrics);
        return false;
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (scrollInfo) {
          _loadMoreIfNearEnd(scrollInfo.metrics);
          return false;
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: CardsListPoints(
            points: _points,
            numberItems: _points.length,
            paginated: true,
            isLoadingMore: _loadingMore,
          ),
        ),
      ),
    );
  }
}
