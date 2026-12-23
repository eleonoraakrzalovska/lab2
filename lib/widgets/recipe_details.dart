import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/recipe.dart';
import 'app_network_image.dart';

class RecipeDetails extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetails({super.key, required this.recipe});

  Future<void> _openYoutube(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the video.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final youtubeUrl = recipe.youtubeUrl;

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: AppNetworkImage(recipe.imageUrl),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.name, style: textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      [
                        recipe.category,
                        recipe.area,
                      ].where((s) => s.isNotEmpty).join(' • '),
                    ),
                    if (youtubeUrl != null) ...[
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => _openYoutube(context, youtubeUrl),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Watch on YouTube'),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text('Ingredients', style: textTheme.titleLarge),
                    const SizedBox(height: 8),
                    for (final ingredient in recipe.ingredients)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: Text(ingredient.name)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                ingredient.measure,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                    Text('Instructions', style: textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      recipe.instructions,
                      style: textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
