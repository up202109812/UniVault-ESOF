import 'package:flutter/material.dart';
import '../../models/material.dart';
import '../../services/database.dart';
import 'material_detail.dart';

class MarketplaceScreen extends StatefulWidget {
  final int credits;
  final Function(int) onCreditsChanged;

  const MarketplaceScreen({
    super.key,
    required this.credits,
    required this.onCreditsChanged,
  });

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  List<Material> allMaterials = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMaterials();
  }

  Future<void> _loadMaterials() async {
    final notes = await DatabaseService.getAllNotes();
    final materials = notes.map((note) => Material(
      id: note.keyword,
      title: note.title,
      description: note.preview,
      fileURL: '',
      type: MaterialType.pdf,
      unlockCost: note.price,
      likeCount: 0,
      authorId: note.author,
      courseId: note.course,
    )).toList();
    setState(() {
      allMaterials = materials;
      isLoading = false;
    });
  }

  List<Material> get filteredMaterials {
    if (searchQuery.isEmpty) return allMaterials;
    final query = searchQuery.toLowerCase();
    return allMaterials
        .where((material) => material.title.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          Container(
            color: const Color(0xFFB22222),
            padding: const EdgeInsets.only(top: 48, left: 16, right: 16, bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          'U',
                          style: TextStyle(
                            color: Color(0xFFB22222),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'UniVault',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.notifications_outlined, color: Colors.white, size: 28),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFB22222), width: 1.5),
                          ),
                          child: TextField(
                            key: const Key('searchField'),
                            controller: searchController,
                            onChanged: (value) {
                              setState(() {
                                searchQuery = value;
                              });
                            },
                            decoration: const InputDecoration(
                              hintText: 'Procurar resumos...',
                              prefixIcon: Icon(Icons.search, color: Color(0xFFB22222)),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Icon(Icons.tune, color: Colors.grey),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // TODO: Manel faz os filtros aqui

                  Expanded(
                    child: isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFB22222),
                            ),
                          )
                        : filteredMaterials.isEmpty
                            ? const Center(
                                child: Text(
                                  'Nenhum resumo encontrado.',
                                  key: Key('emptyResults'),
                                  style: TextStyle(color: Colors.grey, fontSize: 16),
                                ),
                              )
                            : ListView.builder(
                                itemCount: filteredMaterials.length,
                                itemBuilder: (context, index) {
                                  final material = filteredMaterials[index];
                                  return _MaterialCard(
                                    material: material,
                                    credits: widget.credits,
                                    onUnlock: () {
                                      widget.onCreditsChanged(
                                        widget.credits - material.unlockCost,
                                      );
                                    },
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  final Material material;
  final int credits;
  final VoidCallback onUnlock;

  const _MaterialCard({
    required this.material,
    required this.credits,
    required this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MaterialDetailScreen(
              material: material,
              credits: credits,
              onUnlock: onUnlock,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          material.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Autor ID: ${material.authorId}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}