import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/comment_feed.model.dart';
import '../../../../../data/models/collaborator/post_feed.model.dart';
import '../../../../utils/components/alerts/popup_double_app.component.dart';
import '../../controller/feed.controller.dart';

/// Bottom sheet de comentários de uma publicação do Feed.
///
/// - `isScrollControlled` + `Padding(viewInsets.bottom)` mantêm o campo de
///   escrever sempre acima do teclado, sem quebrar o layout.
/// - A lista é paginada por rolagem (mesma ideia do feed de posts): ao chegar
///   perto do fim carrega a próxima página via [onFetchPage].
class FeedCommentsSheet extends StatefulWidget {
  const FeedCommentsSheet({
    super.key,
    required this.post,
    required this.initialCount,
    required this.onFetchPage,
    this.onSubmit,
    this.onDelete,
    this.canDelete,
    this.onCountChanged,
  });

  final PostFeedModel post;
  final int initialCount;

  /// Carrega a página [page] de comentários (0-based).
  final Future<CommentsPage> Function(PostFeedModel post, int page) onFetchPage;

  /// Envia um novo comentário e devolve o criado (ou `null` em falha).
  final Future<CommentPostModel?> Function(PostFeedModel post, String content)?
      onSubmit;

  /// Apaga um comentário. Devolve `true` quando removido.
  final Future<bool> Function(PostFeedModel post, CommentPostModel comment)?
      onDelete;

  /// Habilita o botão de apagar para o comentário informado.
  final bool Function(CommentPostModel comment)? canDelete;

  /// Notifica o card com o total atualizado de comentários.
  final void Function(int count)? onCountChanged;

  /// Abre a sheet. Retorna o total de comentários no momento do fechamento.
  static Future<int?> show(
    BuildContext context, {
    required PostFeedModel post,
    required int initialCount,
    required Future<CommentsPage> Function(PostFeedModel post, int page)
        onFetchPage,
    Future<CommentPostModel?> Function(PostFeedModel post, String content)?
        onSubmit,
    Future<bool> Function(PostFeedModel post, CommentPostModel comment)? onDelete,
    bool Function(CommentPostModel comment)? canDelete,
    void Function(int count)? onCountChanged,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FeedCommentsSheet(
        post: post,
        initialCount: initialCount,
        onFetchPage: onFetchPage,
        onSubmit: onSubmit,
        onDelete: onDelete,
        canDelete: canDelete,
        onCountChanged: onCountChanged,
      ),
    );
  }

  @override
  State<FeedCommentsSheet> createState() => _FeedCommentsSheetState();
}

class _FeedCommentsSheetState extends State<FeedCommentsSheet> {
  final List<CommentPostModel> _comments = [];
  final ScrollController _scrollCtrl = ScrollController();
  final TextEditingController _inputCtrl = TextEditingController();
  final FocusNode _inputFocus = FocusNode();

  int _page = 0;
  bool _isLast = false;
  bool _loadingFirst = true;
  bool _loadingMore = false;
  bool _sending = false;
  late int _total = widget.initialCount;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollCtrl
      ..removeListener(_onScroll)
      ..dispose();
    _inputCtrl.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      _loadMore();
    }
  }

  Future<void> _loadFirstPage() async {
    final result = await widget.onFetchPage(widget.post, 0);
    if (!mounted) return;
    setState(() {
      _comments
        ..clear()
        ..addAll(result.items);
      _page = result.page;
      _isLast = result.isLast;
      _total = result.total;
      _loadingFirst = false;
    });
    widget.onCountChanged?.call(_total);
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _isLast || _loadingFirst) return;
    setState(() => _loadingMore = true);

    final result = await widget.onFetchPage(widget.post, _page + 1);
    if (!mounted) return;

    final existing = _comments.map((c) => c.id).toSet();
    setState(() {
      _comments.addAll(
        result.items.where((c) => c.id == null || !existing.contains(c.id)),
      );
      _page = result.page;
      _isLast = result.isLast;
      if (result.total > 0) _total = result.total;
      _loadingMore = false;
    });
  }

  Future<void> _submit() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty || _sending || widget.onSubmit == null) return;

    setState(() => _sending = true);
    final created = await widget.onSubmit!.call(widget.post, text);
    if (!mounted) return;

    setState(() {
      _sending = false;
      if (created != null) {
        _comments.insert(0, created);
        _total += 1;
        _inputCtrl.clear();
      }
    });

    if (created != null) {
      _inputFocus.unfocus();
      widget.onCountChanged?.call(_total);
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    }
  }

  Future<void> _confirmDelete(CommentPostModel comment) async {
    await PopupDoubleAppComponent.show(
      context,
      imageUrl: '',
      titleText: 'Apagar comentário',
      contentText: 'Deseja realmente apagar este comentário?',
      titleButton1: 'Cancelar',
      titleButton2: 'Apagar',
      colorTitle: AppColor.neutral1,
      colorText: AppColor.neutral1,
      fontSizeTitle: 18,
      borderColorBtn2: AppColor.danger,
      backgroundColorBtn2: AppColor.danger,
      textColorBtn2: Colors.white,
      onPressedBtn2: () => _delete(comment),
    );
  }

  Future<void> _delete(CommentPostModel comment) async {
    final ok = await widget.onDelete?.call(widget.post, comment) ?? false;
    if (!ok || !mounted) return;
    setState(() {
      _comments.removeWhere((c) => c.id == comment.id);
      _total = _total > 0 ? _total - 1 : 0;
    });
    widget.onCountChanged?.call(_total);
  }

  @override
  Widget build(BuildContext context) {
    // O Padding com viewInsets.bottom encolhe a sheet junto com o teclado, então
    // o FractionallySizedBox e o campo de escrever ficam sempre visíveis.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  const Text(
                    'Comentários',
                    style: TextStyle(
                      color: AppColor.neutral1,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_total > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      '$_total',
                      style: const TextStyle(
                        color: AppColor.neutral1,
                        fontSize: 14,
                      ),
                    ),
                  ],
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(_total),
                    icon: const Icon(Icons.close, color: AppColor.neutral1),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColor.neutral3),
            Expanded(child: _buildList()),
            if (widget.onSubmit != null) _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_loadingFirst) {
      return const Center(
        child: SizedBox(
          height: 24,
          width: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (_comments.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Seja o primeiro a comentar.',
            style: TextStyle(color: AppColor.neutral1, fontSize: 13),
          ),
        ),
      );
    }

    return ListView.separated(
      controller: _scrollCtrl,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      itemCount: _comments.length + (_loadingMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        if (index >= _comments.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final comment = _comments[index];
        return _CommentTile(
          comment: comment,
          canDelete: widget.canDelete?.call(comment) ?? false,
          onDelete: () => _confirmDelete(comment),
        );
      },
    );
  }

  Widget _buildInputBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: const BoxDecoration(
          color: AppColor.neutral5,
          border: Border(top: BorderSide(color: AppColor.neutral3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _inputCtrl,
                focusNode: _inputFocus,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submit(),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Escreva um comentário...',
                  hintStyle:
                      const TextStyle(color: AppColor.neutral1, fontSize: 13),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  filled: true,
                  fillColor: AppColor.neutral4,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _sending
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    onPressed: _submit,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.send_rounded,
                      color: AppColor.pantone348C,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.canDelete,
    required this.onDelete,
  });

  final CommentPostModel comment;
  final bool canDelete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final name = (comment.author?.name ?? '').trim().isNotEmpty
        ? comment.author!.name!.trim().split(' ')[0]
        : 'Colaborador';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final time = _timeAgo(comment.createdAt);
    final status = (comment.status ?? '').toUpperCase();
    final statusLabel = status == 'PENDENTE'
        ? 'em análise'
        : status == 'VIOLACAO'
            ? 'removido pela moderação'
            : null;

    // Só comentários aprovados exibem o texto. Enquanto estiver pendente ou
    // marcado como violação, o conteúdo fica ofuscado.
    final isApproved = status.isEmpty || status == 'APROVADO';
    final displayContent =
        isApproved ? (comment.content ?? '') : _maskContent(comment.content);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: AppColor.pantoneCFE2BC,
            child: Text(
              initial,
              style: const TextStyle(
                color: AppColor.pantone7722C,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColor.neutral1,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (time != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '· $time',
                        style: const TextStyle(
                          color: AppColor.neutral1,
                          fontSize: 11,
                        ),
                      ),
                    ],
                    if (statusLabel != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '· $statusLabel',
                        style: const TextStyle(
                          color: AppColor.pantone348C,
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  displayContent,
                  style: TextStyle(
                    color: AppColor.neutral1,
                    fontSize: 13,
                    height: 1.35,
                    fontStyle: isApproved ? FontStyle.normal : FontStyle.italic,
                    letterSpacing: isApproved ? 0 : 1.5,
                  ),
                ),
              ],
            ),
          ),
          if (canDelete)
            InkWell(
              onTap: onDelete,
              borderRadius: BorderRadius.circular(16),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColor.neutral1,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ofusca o conteúdo de um comentário ainda não aprovado, preservando apenas a
/// separação entre palavras (ex.: "boa noite" -> "**** *****").
String _maskContent(String? content) {
  final text = (content ?? '').trim();
  if (text.isEmpty) return '****';
  return text
      .split(RegExp(r'\s+'))
      .map((w) => '*' * w.length.clamp(3, 8))
      .join(' ');
}

String? _timeAgo(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  final date = DateTime.tryParse(iso);
  if (date == null) return null;

  final now = DateTime.now();
  final diff = now.difference(date);
  if (diff.isNegative) return 'agora';
  if (diff.inSeconds < 60) return 'agora';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min';
  if (diff.inHours < 24) return '${diff.inHours} h';
  if (diff.inDays < 7) return '${diff.inDays} d';

  final dd = date.day.toString().padLeft(2, '0');
  final mm = date.month.toString().padLeft(2, '0');
  return date.year == now.year ? '$dd/$mm' : '$dd/$mm/${date.year}';
}
