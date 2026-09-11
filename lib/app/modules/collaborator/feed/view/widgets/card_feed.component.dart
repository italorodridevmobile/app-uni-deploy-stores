import 'dart:io';

import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/comment_feed.model.dart';
import '../../../../../data/models/collaborator/post_feed.model.dart';
import '../../../../../routers/app_routers.dart';
import '../../../../utils/components/carrousel_image_app.component.dart';
import '../../controller/feed.controller.dart';
import '../../enums/type_post.enum.dart';
import 'feed_comments.sheet.dart';

class CardFeedComponent extends StatefulWidget {
  final PostFeedModel data;

  final Future<LikeToggleResult> Function(PostFeedModel post, bool liked)?
  onToggleLike;

  final Future<CommentsPage> Function(PostFeedModel post, int page)?
  onFetchCommentsPage;

  final Future<CommentPostModel?> Function(PostFeedModel post, String content)?
  onSubmitComment;

  final Future<bool> Function(PostFeedModel post, CommentPostModel comment)?
  onDeleteComment;

  final bool Function(CommentPostModel comment)? canDeleteComment;

  final void Function(int index)? onImageTap;

  const CardFeedComponent({
    super.key,
    required this.data,
    this.onToggleLike,
    this.onFetchCommentsPage,
    this.onSubmitComment,
    this.onDeleteComment,
    this.canDeleteComment,
    this.onImageTap,
  });

  @override
  State<CardFeedComponent> createState() => _CardFeedComponentState();
}

class _CardFeedComponentState extends State<CardFeedComponent> {
  late bool _liked;
  late int _likeCount;
  late int _commentCount;

  ValueNotifier<bool> showMoreEvent = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _liked = widget.data.likedByCurrentUser ?? false;
    _likeCount = widget.data.likeCount ?? 0;
    _commentCount = widget.data.commentCount ?? 0;
  }

  Future<void> _handleToggleLike() async {
    final desired = !_liked;
    _applyLike(desired); 

    final result = await widget.onToggleLike?.call(widget.data, desired);
    if (!mounted || result == null) return;

    if (!result.ok) {
      _applyLike(!desired); 
      return;
    }

    _setLikeState(liked: result.liked, count: result.likeCount);
  }

  void _applyLike(bool liked) {
    _setLikeState(
      liked: liked,
      count: (_likeCount + (liked ? 1 : -1)).clamp(0, 1 << 30),
    );
  }

  void _setLikeState({required bool liked, required int count}) {
    setState(() {
      _liked = liked;
      _likeCount = count < 0 ? 0 : count;
    });
    widget.data.likedByCurrentUser = _liked;
    widget.data.likeCount = _likeCount;
  }

  Future<void> _openCommentsSheet() async {
    if (widget.onFetchCommentsPage == null) return;

    await FeedCommentsSheet.show(
      context,
      post: widget.data,
      initialCount: _commentCount,
      onFetchPage: widget.onFetchCommentsPage!,
      onSubmit: widget.onSubmitComment,
      onDelete: widget.onDeleteComment,
      canDelete: widget.canDeleteComment,
      onCountChanged: (count) {
        if (!mounted) return;
        setState(() => _commentCount = count < 0 ? 0 : count);
        widget.data.commentCount = _commentCount;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.data;
    final images = (post.images ?? [])
        .where((e) => e != null && '$e'.isNotEmpty)
        .toList();
    final time = _timeAgo(post.publishedAt);

    return Container(
      decoration: const BoxDecoration(
        color: AppColor.neutral5,
        border: Border(bottom: BorderSide(color: AppColor.neutral2, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(180),
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColor.pantone348C),
                    borderRadius: BorderRadius.circular(180),
                  ),
                  child: Image.asset(
                    'assets/images/logo_unimed_profile_feed.png',
                    width: 45,
                    height: 45,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Flexible(
                          child: Text(
                            'Unimed JP',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColor.neutral1,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified,
                          size: 15,
                          color: AppColor.pantone348C,
                        ),
                        if (time != null) ...[
                          const Text(
                            '  ·  ',
                            style: TextStyle(color: AppColor.neutral1),
                          ),
                          Text(
                            time,
                            style: const TextStyle(
                              color: AppColor.neutral1,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if ((post.category ?? '').isNotEmpty)
                      Text(
                        post.category!,
                        style: const TextStyle(
                          color: AppColor.neutral1,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if ((post.title ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                post.title!,
                style: const TextStyle(
                  color: AppColor.neutral1,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
          if ((post.text ?? '').isNotEmpty)
            ValueListenableBuilder(
              valueListenable: showMoreEvent,
              builder: (context, showMore, child) {
                return buildText(post.text.toString(), showMore);
              },
            ),
          ValueListenableBuilder(
            valueListenable: showMoreEvent,
            builder: (context, showMore, child) {
              return TextButton(
                onPressed: () {
                  showMoreEvent.value = !showMoreEvent.value;
                },
                child: TextAppComponent(
                  value: showMore == false ? 'Ver mais' : 'Ver menos',
                  color: AppColor.neutral2,
                ),
              );
            },
          ),
          SizedBox(height: 6),
          if (post.type == TypePost.NOTICIA) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                fit: BoxFit.cover,
                width: double.infinity,
                'https://intranet.unimedjp.com.br/arquivos/fotos/${post.thumbnail}',
              ),
            ),
          ],
          if (images.isNotEmpty && post.type == TypePost.GALERIA) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CarrouselImageAppComponent(
                heightBox: 260,
                imageUrls: images.map((img) {
                  final path = '$img'.replaceFirst(RegExp(r'^/+'), '');
                  return 'https://intranet.unimedjp.com.br/arquivos/galeria/${post.id}/$path';
                }).toList(),
                titles: images.map((el) => '').toList(),
                onClick: (i) => widget.onImageTap?.call(i),
              ),
            ),
          ],
          const SizedBox(height: 4),
          _ActionsBar(
            data: post,
            liked: _liked,
            likeCount: _likeCount,
            commentCount: _commentCount,
            onLike: _handleToggleLike,
            onComment: _openCommentsSheet,
          ),
        ],
      ),
    );
  }

  buildText(String text, bool showMore) {
    return Html(
      data: showMore ? text : '${text.toString().substring(0, 130)}...',
      extensions: [],
      onLinkTap: (url, attributes, element) async {
        if (url != null) {
          try {
            if (Platform.isIOS) {
              await launchUrl(Uri.parse(url));
            } else {
              await launchUrl(Uri.parse(url));
            }
          } catch (_) {}
        }
      },
    );
  }
}

class _ActionsBar extends StatelessWidget {
  final PostFeedModel data;
  final bool liked;
  final int likeCount;
  final int commentCount;
  final VoidCallback onLike;
  final VoidCallback onComment;

  const _ActionsBar({
    required this.liked,
    required this.likeCount,
    required this.commentCount,
    required this.onLike,
    required this.onComment,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            _ActionChip(
              icon: Icons.chat_bubble_outline,
              label: commentCount > 0 ? '$commentCount' : '',
              active: false,
              activeColor: AppColor.pantone348C,
              onTap: onComment,
            ),
            const SizedBox(width: 28),
            _ActionChip(
              icon: liked ? Icons.favorite : Icons.favorite_border,
              label: likeCount > 0 ? '$likeCount' : '',
              active: liked,
              activeColor: Colors.pinkAccent,
              onTap: onLike,
            ),
          ],
        ),
        _ActionChip(
          icon: Icons.info_outline,
          label: 'Ver detalhes',
          active: true,
          activeColor: AppColor.pantone348C,
          onTap: () {
            if (data.type == TypePost.GALERIA) {
              Get.toNamed(
                RoutesApp.DETALHES_GALERIAS,
                arguments: {"idGallery": int.parse(data.id.toString())},
              );
            } else if (data.type == TypePost.NOTICIA) {
              Get.toNamed(
                RoutesApp.DETALHES_NOTICIA,
                arguments: {"idNotice": int.parse(data.id.toString())},
              );
            }
          },
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : AppColor.neutral1;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: color, fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }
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
