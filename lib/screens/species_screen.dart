// lib/screens/species_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/seaweed_data.dart';

class SpeciesScreen extends StatelessWidget {
  const SpeciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final names = SEAWEED_DATA.keys.toList()..sort();
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final bottomPadding = 28 + kBottomNavigationBarHeight + 90 + bottomInset;

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
      itemCount: names.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, idx) {
        final name = names[idx];
        final data = SEAWEED_DATA[name]!;

        return Card(
          elevation: 6,
          shadowColor: Colors.teal.withOpacity(0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) =>
                      SpeciesDetailScreen(name: name, data: data),
                  transitionsBuilder: (_, a, __, c) =>
                      FadeTransition(opacity: a, child: c),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      data['image'] ?? 'assets/images/placeholder_seaweed.png',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.teal.shade100,
                        child: const Icon(
                          Icons.eco,
                          color: Colors.teal,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF064e3b),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data['common_name'] ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.teal,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class SpeciesDetailScreen extends StatefulWidget {
  final String name;
  final Map<String, String> data;

  const SpeciesDetailScreen({
    super.key,
    required this.name,
    required this.data,
  });

  @override
  State<SpeciesDetailScreen> createState() => _SpeciesDetailScreenState();
}

class _SpeciesDetailScreenState extends State<SpeciesDetailScreen> {
  List<File> _savedImages = [];
  Set<int> _selectedForDelete = {};
  bool _deleteMode = false;
  late Directory _speciesDir;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initSavedImages();
  }

  Future<void> _initSavedImages() async {
    final docDir = await getApplicationDocumentsDirectory();
    final safeName = widget.name.replaceAll(RegExp(r'[^\w\-]'), '_');
    _speciesDir = Directory(p.join(docDir.path, 'saved_seaweed', safeName));
    if (!await _speciesDir.exists()) await _speciesDir.create(recursive: true);

    final files = _speciesDir
        .listSync()
        .whereType<File>()
        .where(
          (f) => [
            '.jpg',
            '.jpeg',
            '.png',
          ].contains(p.extension(f.path).toLowerCase()),
        )
        .toList();

    setState(() {
      _savedImages = files;
      _loading = false;
    });
  }

  void _confirmDelete() {
    if (_selectedForDelete.isEmpty) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete selected scans?'),
        content: Text(
          'Delete ${_selectedForDelete.length} image(s)? Cannot undo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final sorted = _selectedForDelete.toList()..sort();
              for (final i in sorted.reversed) {
                _savedImages[i].deleteSync();
              }
              setState(() {
                _savedImages.removeWhere(
                  (f) => _selectedForDelete.contains(_savedImages.indexOf(f)),
                );
                _selectedForDelete.clear();
                _deleteMode = false;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding =
        MediaQuery.of(context).padding.bottom +
        kBottomNavigationBarHeight +
        100;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      widget.data['image'] ??
                          'assets/images/placeholder_seaweed.png',
                      height: 240,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 240,
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.eco,
                          size: 80,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3 Chips — NOW WITH PERFECT WRAPPING
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildChip(
                        text: widget.data['edibility'] ?? 'Unknown',
                        color:
                            widget.data['edibility']?.contains('EDIBLE') == true
                            ? Colors.green
                            : Colors.orange,
                      ),
                      if (widget.data['color'] != null)
                        _buildChip(
                          text: 'Color: ${widget.data['color']}',
                          color: Colors.blue,
                        ),
                      if (widget.data['size'] != null)
                        _buildChip(
                          text: 'Size: ${widget.data['size']}',
                          color: Colors.purple,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // All your info sections (same as before)
                  _buildSection('Overview', widget.data['description']),
                  _buildSection('Habitat & Notes', widget.data['habitat']),
                  if (widget.data['nutritional_value'] != null)
                    _buildSection(
                      'Nutritional Value',
                      widget.data['nutritional_value'],
                    ),
                  if (widget.data['uses'] != null)
                    _buildSection('Uses & Applications', widget.data['uses']),
                  if (widget.data['scientific_name'] != null)
                    _buildSection(
                      'Scientific Name',
                      widget.data['scientific_name'],
                      italic: true,
                    ),
                  if (widget.data['season'] != null)
                    _buildSection('Best Season', widget.data['season']),
                  if (widget.data['benefits'] != null)
                    _buildSection('Health Benefits', widget.data['benefits']),
                  if (widget.data['texture'] != null)
                    _buildSection('Texture', widget.data['texture']),
                  if (widget.data['origin'] != null)
                    _buildSection('Geographic Origin', widget.data['origin']),

                  const Divider(height: 40),
                  const SizedBox(height: 12),

                  // Saved Scans Section (unchanged)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Saved scans',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_savedImages.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => setState(() {
                            _deleteMode = !_deleteMode;
                            _selectedForDelete.clear();
                          }),
                          icon: Icon(
                            _deleteMode ? Icons.done : Icons.delete_outline,
                          ),
                          label: Text(_deleteMode ? 'Done' : 'Delete'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _savedImages.isEmpty
                      ? const Text(
                          'No saved scans yet.',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                          itemCount: _savedImages.length,
                          itemBuilder: (_, i) {
                            final f = _savedImages[i];
                            final selected = _selectedForDelete.contains(i);
                            return GestureDetector(
                              onTap: _deleteMode
                                  ? () => setState(
                                      () => selected
                                          ? _selectedForDelete.remove(i)
                                          : _selectedForDelete.add(i),
                                    )
                                  : () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ImagePreviewScreen(file: f),
                                      ),
                                    ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.file(f, fit: BoxFit.cover),
                                    if (_deleteMode)
                                      Container(
                                        color: selected
                                            ? Colors.black54
                                            : Colors.transparent,
                                        child: selected
                                            ? const Icon(
                                                Icons.check_circle,
                                                color: Colors.white,
                                                size: 40,
                                              )
                                            : null,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                  if (_deleteMode && _selectedForDelete.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _confirmDelete,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.all(16),
                          ),
                          icon: const Icon(Icons.delete_forever),
                          label: Text(
                            'Delete ${_selectedForDelete.length} image(s)',
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildChip({required String text, required MaterialColor color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.shade400),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color.shade800,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildSection(String title, String? content, {bool italic = false}) {
    if (content == null || content.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            fontSize: 15,
            fontStyle: italic ? FontStyle.italic : null,
          ),
        ),
      ],
    );
  }
}

class ImagePreviewScreen extends StatelessWidget {
  final File file;
  const ImagePreviewScreen({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black),
      body: Center(child: Image.file(file)),
    );
  }
}
