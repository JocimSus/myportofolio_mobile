import 'package:material_ui/material_ui.dart';
import 'package:portfolio_mobile/models/experience.dart';
import 'package:portfolio_mobile/screens/experience_detail.dart';
import 'package:portfolio_mobile/screens/experience_form.dart';
import 'package:portfolio_mobile/services/api_client.dart';
import 'package:portfolio_mobile/widgets/experience_thumbnail.dart';
import 'package:portfolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceListPage extends StatefulWidget {
  const ExperienceListPage({super.key});

  @override
  State<ExperienceListPage> createState() => _ExperienceListPageState();
}

class _ExperienceListPageState extends State<ExperienceListPage> {
  final _search = TextEditingController();
  String _title = '';
  late Future<List<Experience>> _experiences;

  @override
  void initState() {
    super.initState();
    _experiences = context.read<ApiClient>().getExperiences();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final request = context.read<ApiClient>().getExperiences(title: _title);
    setState(() {
      _experiences = request;
    });
    try {
      await request;
    } catch (_) {
      // FutureBuilder renders the error and Retry action.
    }
  }

  void _submitSearch(String value) {
    _title = value.trim();
    _reload();
  }

  Future<void> _addExperience() async {
    if (await ExperienceFormPage.open(context) && mounted) {
      _search.clear();
      _submitSearch('');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Experience List'),
        actions: [
          IconButton(
            tooltip: 'Tambah Pengalaman',
            onPressed: _addExperience,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                labelText: 'Cari judul pengalaman',
                prefixIcon: IconButton(
                  tooltip: 'Cari',
                  onPressed: () => _submitSearch(_search.text),
                  icon: const Icon(Icons.search),
                ),
                suffixIcon: IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: () {
                    _search.clear();
                    _submitSearch('');
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Experience>>(
              future: _experiences,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Gagal memuat pengalaman.'),
                        TextButton(
                          onPressed: _reload,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                final experiences = snapshot.data!;
                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      if (experiences.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _title.isEmpty
                                ? 'Belum ada pengalaman yang ditambahkan.'
                                : 'Tidak ada pengalaman yang cocok.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      for (final experience in experiences)
                        Card(
                          child: ListTile(
                            leading: ExperienceThumbnail(
                              url: experience.thumbnailUrl,
                            ),
                            title: Text(experience.title),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(experience.categoryLabel),
                                Text(experience.periodLabel),
                                Text(
                                  experience.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ExperienceDetailPage(
                                  experience: experience,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
