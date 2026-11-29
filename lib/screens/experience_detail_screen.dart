import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final thumbnail = experience.thumbnail.trim();

    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (thumbnail.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  thumbnail,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 220,
                    width: double.infinity,
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image_outlined, size: 48),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            _detail(context, 'ID', experience.id ?? 'Not provided'),
            _detail(context, 'Title', experience.title),
            _detail(context, 'Description', experience.description),
            _detail(context, 'Category', _displayCategory(experience.category)),
            _detail(
              context,
              'Thumbnail URL',
              thumbnail.isEmpty ? 'Not provided' : thumbnail,
            ),
            _detail(context, 'Start date', _formatDate(experience.startedAt)),
            _detail(
              context,
              'End date',
              experience.endedAt == null
                  ? 'Not provided (ongoing)'
                  : _formatDate(experience.endedAt!),
            ),
            _detail(context, 'Ongoing', experience.isOngoing.toString()),
            _detail(context, 'Star count', experience.starCount.toString()),
            _detail(context, 'Starred', experience.isStarred.toString()),
          ],
        ),
      ),
    );
  }

  Widget _detail(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          SelectableText(value),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) => date.toIso8601String().split('T').first;

  String _displayCategory(String category) => category
      .split('-')
      .map(
        (part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}',
      )
      .join('-');
}
