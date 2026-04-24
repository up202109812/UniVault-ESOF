import 'package:flutter/material.dart';
import '../../models/study_material.dart';
import '../../services/database.dart';
import '../marketplace/material_detail.dart';

class UnlockedScreen extends StatefulWidget {
  final String userId;
  final int credits;

  const UnlockedScreen({
    super.key,
    required this.userId,
    required this.credits,
  });

  @override
  State<UnlockedScreen> createState() => _UnlockedScreenState();
}

class _UnlockedScreenState extends State<UnlockedScreen> {
  List<StudyMaterial> unlockedMaterials = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final materials = await DatabaseService.getUnlockedMaterials(widget.userId);
    setState(() {
      unlockedMaterials = materials;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Header
          Container(
            color: const Color(0xFFB22222),
            padding: const EdgeInsets.only(top: 48, left: 16, right: 16, bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Center(child: Text('U', style: TextStyle(color: Color(0xFFB22222), fontWeight: FontWeight.bold, fontSize: 18))),
                    ),
                    const SizedBox(width: 10),
                    const Text('UniVault', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
                // Credit chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text('${widget.credits}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Os meus materiais',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Resumos que desbloqueaste',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator(color: Color(0xFFB22222)))
                        : unlockedMaterials.isEmpty
                        ? _buildEmpty()
                        : ListView.builder(
                      itemCount: unlockedMaterials.length,
                      itemBuilder: (context, index) {
                        return _UnlockedCard(
                          material: unlockedMaterials[index],
                          credits: widget.credits,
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

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_open_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'Ainda não desbloqueaste nenhum resumo',
            style: TextStyle(color: Colors.grey, fontSize: 15),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Vai ao Pesquisar e encontra materiais da tua disciplina',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _UnlockedCard extends StatelessWidget {
  final StudyMaterial material;
  final int credits;

  const _UnlockedCard({required this.material, required this.credits});

  IconData get _typeIcon {
    switch (material.type.name) {
      case 'pdf': return Icons.picture_as_pdf_outlined;
      case 'docx': return Icons.description_outlined;
      case 'slides': return Icons.slideshow_outlined;
      default: return Icons.insert_drive_file_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MaterialDetailScreen(
            material: material,
            credits: credits,
            onUnlock: () {}, // already unlocked
            alreadyUnlocked: true,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFB22222).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_typeIcon, color: const Color(0xFFB22222), size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(material.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(material.courseId, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}