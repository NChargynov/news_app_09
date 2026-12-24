import 'package:flutter/material.dart';
import 'package:news_app/feature/news/domain/entity/news_article_entity.dart';

class NewsTile extends StatelessWidget {
  const NewsTile({
    super.key,
    required this.article,
    required this.coverTag,
    required this.featured,
    required this.onTap,
  });

  final NewsArticleEntity article;
  final Object coverTag;
  final bool featured;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: featured ? 140 : 100,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Semantics(
          button: true,
          label: featured ? article.title : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: featured ? 220 : 160,
                width: double.infinity,
                child: Hero(
                  tag: coverTag,
                  transitionOnUserGestures: true,
                  child: NewsCover(imageUrl: article.urlToImage),
                ),
              ),
              if (!featured) ...[
                const SizedBox(height: 15),
                Text(
                  article.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 15 / 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  article.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 11,
                    fontWeight: FontWeight.w300,
                    height: 13 / 11,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class NewsCover extends StatelessWidget {
  const NewsCover({super.key, required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(4));
    const placeholder = ColoredBox(
      color: Color(0xFFEDEDED),
      child: Center(
        child: Icon(Icons.image_outlined, color: Color(0xFF9F9F9F)),
      ),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(0, 4),
            blurRadius: 15,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: imageUrl.isEmpty
            ? placeholder
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
