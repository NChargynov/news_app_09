import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:news_app/feature/news/domain/entity/news_article_entity.dart';
import 'package:news_app/feature/news/ui/widgets/news_tile.dart';
import 'package:url_launcher/url_launcher.dart';

const _gutter = 30.0;
const _ink = Color(0xFF232323);
const _mutedLabel = TextStyle(
  color: Color(0xFF9F9F9F),
  fontSize: 12,
  fontWeight: FontWeight.w500,
);
const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

@RoutePage()
class NewsDetailsPage extends StatelessWidget {
  static const routePath = '/news/details';

  const NewsDetailsPage({
    super.key,
    required this.article,
    required this.coverTag,
  });

  final NewsArticleEntity article;
  final Object coverTag;

  Uri? get _sourceUrl {
    final url = Uri.tryParse(article.url);
    if (url == null ||
        !['http', 'https'].contains(url.scheme) ||
        url.host.isEmpty) {
      return null;
    }
    return url;
  }

  Future<void> _openSource(BuildContext context, Uri source) async {
    try {
      if (await launchUrl(source, mode: LaunchMode.externalApplication)) return;
    } on Exception {
      // Report an unavailable browser the same way as a rejected launch.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть ссылку')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final source = _sourceUrl;
    final date = DateTime.tryParse(article.publishedAt)?.toUtc();
    final paragraphs = <String>{
      article.description.trim(),
      article.content.trim(),
    }..removeWhere((text) => text.isEmpty);

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(fontFamily: 'Montserrat', letterSpacingFactor: 0),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFE3E3E3),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                label: 'Close details',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.router.maybePop(),
                  child: SizedBox(
                    height: 120,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: 120,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xCCDCDCDC),
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x59000000),
                      offset: Offset(0, -4),
                      blurRadius: 50,
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _gutter,
                      50,
                      _gutter,
                      30,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: SizedBox(
                            width: 200,
                            height: 300,
                            child: Hero(
                              tag: coverTag,
                              transitionOnUserGestures: true,
                              child: NewsCover(imageUrl: article.urlToImage),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Text(
                          article.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            height: 37 / 30,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          article.author,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.w300,
                            height: 27 / 22,
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFDCDCDC),
                        ),
                        const SizedBox(height: 20),
                        _ArticleMetadata(source: source, publishedAt: date),
                        const SizedBox(height: 50),
                        const Text('Synopsis', style: _mutedLabel),
                        const SizedBox(height: 22),
                        if (paragraphs.isNotEmpty)
                          Text(
                            paragraphs.join('\n\n'),
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 15,
                              height: 25 / 15,
                            ),
                          )
                        else
                          const Text('No description'),
                        if (source != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () => _openSource(context, source),
                              child: const Text(
                                'MORE',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 58),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            tooltip: 'Back',
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                            icon: SvgPicture.asset('assets/icons/back.svg'),
                            onPressed: () => context.router.maybePop(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleMetadata extends StatelessWidget {
  const _ArticleMetadata({required this.source, required this.publishedAt});

  final Uri? source;
  final DateTime? publishedAt;

  @override
  Widget build(BuildContext context) {
    final date = publishedAt;
    final hour = date?.hour.toString().padLeft(2, '0');
    final minute = date?.minute.toString().padLeft(2, '0');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 10,
          child: Padding(
            padding: const EdgeInsets.only(right: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Source', style: _mutedLabel),
                const SizedBox(height: 12),
                Text(
                  source?.host ?? '—',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: _DateColumn(
            label: 'Published',
            value: date?.year.toString() ?? '—',
            caption: date == null
                ? null
                : '${_months[date.month - 1]} ${date.day}',
          ),
        ),
        Expanded(
          flex: 5,
          child: _DateColumn(
            label: 'Time',
            value: date == null ? '—' : '$hour:$minute',
            caption: date == null ? null : 'UTC',
          ),
        ),
      ],
    );
  }
}

class _DateColumn extends StatelessWidget {
  const _DateColumn({required this.label, required this.value, this.caption});

  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _mutedLabel),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 26,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (caption case final caption?) ...[
            const SizedBox(height: 4),
            Text(caption, style: _mutedLabel.copyWith(color: Colors.black)),
          ],
        ],
      ),
    );
  }
}
