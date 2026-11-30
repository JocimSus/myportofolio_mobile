import 'package:material_ui/material_ui.dart';
import 'package:portfolio_mobile/models/experience.dart';
import 'package:portfolio_mobile/services/api_client.dart';
import 'package:portfolio_mobile/widgets/experience_thumbnail.dart';
import 'package:provider/provider.dart';

class ExperienceDetailPage extends StatefulWidget {
  const ExperienceDetailPage({required this.experience, super.key});

  final Experience experience;

  @override
  State<ExperienceDetailPage> createState() => _ExperienceDetailPageState();
}

class _ExperienceDetailPageState extends State<ExperienceDetailPage> {
  late Future<Experience> _detail;

  Future<Experience> _fetch() {
    final id = widget.experience.id;
    return id == null
        ? Future.value(widget.experience)
        : context.read<ApiClient>().getExperience(id);
  }

  @override
  void initState() {
    super.initState();
    _detail = _fetch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.experience.title)),
      body: FutureBuilder<Experience>(
        future: _detail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat detail pengalaman.'),
                  TextButton(
                    onPressed: () {
                      final request = _fetch();
                      setState(() {
                        _detail = request;
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          final experience = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: ExperienceThumbnail(
                  url: experience.thumbnailUrl,
                  size: 96,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                experience.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('Kategori: ${experience.categoryLabel}'),
              Text('Periode: ${experience.periodLabel}'),
              const SizedBox(height: 12),
              Text(experience.description),
              if (experience.id case final id?) SelectableText('ID: $id'),
            ],
          );
        },
      ),
    );
  }
}
