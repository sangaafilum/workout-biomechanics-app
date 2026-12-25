import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/presentation/theme/app_theme.dart';

class KnowledgeScreen extends StatefulWidget {
  const KnowledgeScreen({super.key});

  @override
  State<KnowledgeScreen> createState() => _KnowledgeScreenState();
}

class _KnowledgeScreenState extends State<KnowledgeScreen> {
  String _searchQuery = '';
  String _selectedResearchTag = 'All';
  String _bioQuery = '';
  String _selectedBioTag = 'All';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Knowledge Base'),
          bottom: const TabBar(
            indicatorColor: AppTheme.primaryColor,
            labelColor: AppTheme.primaryColor,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Biomechanics & Bio'),
              Tab(text: 'Research Studies'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCoreScienceTab(),
            _buildResearchTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildCoreScienceTab() {
    final articles = [
      (
        tag: 'HYPERTROPHY',
        title: 'Muscle Growth: Mechanical Tension & mTOR',
        summary: 'Muscles grow when high mechanical tension is applied close to failure, signaling fibers to adapt.',
        geek: '1. Mechanical Tension: When a muscle contracts against heavy resistance, mechanosensors on the sarcolemma (integrins and focal adhesion kinase, FAK) convert physical force into chemical signals.\n\n'
            '2. mTORC1 Pathway: This mechanical signal activates the mTORC1 (mechanistic Target of Rapamycin Complex 1) pathway, which directly upregulates ribosomal biogenesis and muscle protein synthesis (MPS) for 24-48 hours.\n\n'
            '3. Practical Takeaway: Train within 1-3 reps of failure (RIR 1-3) on 10-20 weekly sets per muscle group. Chasing "the burn" with light weights is far less effective than progressive overload.',
      ),
      (
        tag: 'DIGESTION',
        title: 'Protein & Carb Digestion Biochemistry',
        summary: 'How food turns into muscle fuel: amino acids rebuild tissue while glucose refills glycogen.',
        geek: '1. Protein Breakdown: Digestion starts in the stomach where hydrochloric acid denatures proteins and pepsin cleaves them into polypeptides. In the small intestine, trypsin and chymotrypsin break them down into di/tripeptides and free amino acids.\n\n'
            '2. The Leucine Trigger: Leucine (~2.5-3g per meal, roughly 30-40g of complete protein) acts as the key that turns on MPS.\n\n'
            '3. Carbohydrates & Insulin: Starches break down into glucose, raising blood insulin. Insulin is strongly anti-catabolic: it inhibits muscle protein breakdown (MPB) and drives glucose into muscle glycogen stores.',
      ),
      (
        tag: 'BIOMECHANICS',
        title: 'Leverage, Moment Arm & Resistance Profile',
        summary: 'Changing bench angle or grip width shifts torque to different muscle fibers.',
        geek: '1. Torque Formula: Torque = Force x Moment Arm. Maximum mechanical tension on a muscle occurs when the line of force is perpendicular (90 deg) to the lever arm.\n\n'
            '2. Stretch-Mediated Hypertrophy: Training a muscle at long sarcomere lengths (the stretched bottom position of incline curls, RDLs, or overhead triceps extensions) stimulates longitudinal sarcomere addition.\n\n'
            '3. Joint Safety: Keep shoulder abduction at 45-60 deg during pressing to protect the anterior glenohumeral capsule and labrum.',
      ),
      (
        tag: 'FAT LOSS',
        title: 'Lipolysis & Preserving Muscle in a Deficit',
        summary: 'A 300-500 kcal deficit with 1.8-2.2 g/kg protein forces the body to burn fat instead of muscle.',
        geek: '1. Lipolysis: A caloric deficit lowers baseline insulin and elevates catecholamines (epinephrine/norepinephrine), activating hormone-sensitive lipase (HSL) to mobilize triglycerides from fat cells.\n\n'
            '2. Beta-Oxidation: Free fatty acids are transported via carnitine into mitochondria to be oxidized for ATP.\n\n'
            '3. Muscle Preservation: Keeping protein at 1.8-2.2 g/kg and maintaining heavy resistance training signals the body that muscle tissue is essential, preventing lean mass loss.',
      ),
    ];

    return FutureBuilder<String>(
      future: rootBundle.loadString('assets/data/science_articles.json'),
      builder: (context, snapshot) {
        final List<({String tag, String title, String summary, String geek})> combined = [...articles];
        if (snapshot.hasData) {
          final decoded = jsonDecode(snapshot.data!) as Map<String, dynamic>;
          final extra = (decoded['resultList']?['result'] as List<dynamic>? ?? []);
          for (final item in extra) {
            final m = item as Map<String, dynamic>;
            final title = m['title'] as String? ?? 'Article';
            final year = m['pubYear'] as String? ?? '';
            final journal = m['journalInfo']?['journal']?['title'] as String? ?? 'Biomechanics & Bio';
            final rawAbs = m['abstractText'] as String? ?? '';
            final cleanAbs = rawAbs.replaceAll(RegExp(r'<[^>]*>'), '').trim();
            if (cleanAbs.isNotEmpty) {
              combined.add((
                tag: 'BIO  |  $year',
                title: title,
                summary: journal,
                geek: cleanAbs,
              ));
            }
          }
        }

        final filtered = combined.where((item) {
          final matchesTag = _selectedBioTag == 'All' ||
              item.tag.toLowerCase().contains(_selectedBioTag.toLowerCase()) ||
              item.title.toLowerCase().contains(_selectedBioTag.toLowerCase()) ||
              item.geek.toLowerCase().contains(_selectedBioTag.toLowerCase());
          final matchesQuery = _bioQuery.isEmpty ||
              item.title.toLowerCase().contains(_bioQuery.toLowerCase()) ||
              item.geek.toLowerCase().contains(_bioQuery.toLowerCase());
          return matchesTag && matchesQuery;
        }).toList();

        const tags = ['All', 'Hypertrophy', 'Biomechanics', 'Nutrition', 'Fat Loss', 'Metabolism'];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search ${combined.length} bio articles...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppTheme.darkCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _bioQuery = v),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: tags.map((tag) {
                  final selected = _selectedBioTag == tag;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.25),
                      onSelected: (_) => setState(() => _selectedBioTag = tag),
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Showing ${filtered.length} of ${combined.length} articles',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  return _ArticleCard(
                    tag: item.tag,
                    title: item.title,
                    summary: item.summary,
                    geek: item.geek,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildResearchTab() {
    return FutureBuilder<String>(
      future: rootBundle.loadString('assets/data/research_articles.json'),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
        }
        final decoded = jsonDecode(snapshot.data!) as Map<String, dynamic>;
        final allResults = (decoded['resultList']?['result'] as List<dynamic>? ?? []);
        final results = allResults.where((item) {
          final m = item as Map<String, dynamic>;
          final t = (m['title'] as String? ?? '').toLowerCase();
          final a = (m['abstractText'] as String? ?? '').toLowerCase();
          final matchesTag = _selectedResearchTag == 'All' ||
              t.contains(_selectedResearchTag.toLowerCase()) ||
              a.contains(_selectedResearchTag.toLowerCase());
          final q = _searchQuery.toLowerCase();
          final matchesQuery = _searchQuery.isEmpty || t.contains(q) || a.contains(q);
          return matchesTag && matchesQuery;
        }).toList();

        const researchTags = ['All', 'Hypertrophy', 'Biomechanics', 'Protein', 'Resistance', 'Fat Loss'];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search ${allResults.length} studies (e.g. mTOR, squat, protein)...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppTheme.darkCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: researchTags.map((tag) {
                  final selected = _selectedResearchTag == tag;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.25),
                      onSelected: (_) => setState(() => _selectedResearchTag = tag),
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Showing ${results.length} of ${allResults.length} peer-reviewed studies',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: results.length,
                itemBuilder: (context, index) {
            final item = results[index] as Map<String, dynamic>;
            final title = item['title'] as String? ?? 'Untitled Study';
            final year = item['pubYear'] as String? ?? '';
            final journal = item['journalInfo']?['journal']?['title'] as String? ?? 'PubMed / EuropePMC';
            final authors = item['authorString'] as String? ?? '';
            final rawAbstract = item['abstractText'] as String? ?? '';
            final cleanAbstract = rawAbstract.replaceAll(RegExp(r'<[^>]*>'), '').trim();

            return _ArticleCard(
              tag: 'STUDY  |  $year',
              title: title,
              summary: journal,
              geek: cleanAbstract.isNotEmpty
                  ? '$cleanAbstract\n\nAuthors: $authors'
                  : 'Authors: $authors',
            );
          },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final String tag;
  final String title;
  final String summary;
  final String geek;

  const _ArticleCard({
    required this.tag,
    required this.title,
    required this.summary,
    required this.geek,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                tag,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
              ),
            ),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(summary, style: TextStyle(color: Colors.grey[300])),
            const SizedBox(height: 8),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text(
                'Deep Dive (Biochemistry / Physics)',
                style: TextStyle(fontSize: 13, color: AppTheme.secondaryColor),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(geek, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
