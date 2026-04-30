import 'package:flutter/material.dart';
import '../../models/study_material.dart';
import 'material_detail.dart';
import '../../services/firestore.dart';
import '../../widgets/credit_badge.dart';
import '../../models/course_data.dart';

class MarketplaceScreen extends StatefulWidget {
  final int credits;
  final Function(int) onCreditsChanged;
  final String userId;
  final VoidCallback? onRefresh;

  const MarketplaceScreen({
    super.key,
    required this.credits,
    required this.onCreditsChanged,
    required this.userId,
    this.onRefresh,
  });

  @override
  State<MarketplaceScreen> createState() => MarketplaceScreenState();
}

class MarketplaceScreenState extends State<MarketplaceScreen> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  List<StudyMaterial> allMaterials = [];
  bool isLoading = true;

  // Filtros
  String? selectedDegreeId;      // ex: 'leic'
  String? selectedSubjectName;   // ex: 'Programação'

  List<String> availableSubjects = []; // disciplinas disponíveis (após filtro de curso)

  @override
  void initState() {
    super.initState();
    _loadMaterials();
  }

  Future<void> _loadMaterials() async {
    setState(() => isLoading = true);
    final all = await FirestoreService.getMaterials();
    final unlockedIds = await FirestoreService.getUnlockedMaterialIds(widget.userId);
    final filtered = all.where((m) {
      if (m.authorId == widget.userId) return false;
      if (unlockedIds.contains(m.id)) return false;
      return true;
    }).toList();
    setState(() {
      allMaterials = filtered;
      _updateAvailableSubjects(); // recalcular disciplinas disponíveis
      isLoading = false;
    });
  }

  // Atualiza a lista de disciplinas com base no curso selecionado
  void _updateAvailableSubjects() {
    final filteredByDegree = selectedDegreeId == null
        ? allMaterials
        : allMaterials.where((m) => m.courseId == selectedDegreeId).toList();
    final subjects = filteredByDegree
        .map((m) => m.subjectName)
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
    setState(() {
      availableSubjects = subjects;
      // Se a disciplina selecionada já não estiver disponível, limpa o filtro
      if (selectedSubjectName != null && !availableSubjects.contains(selectedSubjectName)) {
        selectedSubjectName = null;
      }
    });
  }

  List<StudyMaterial> get filteredMaterials {
    var result = allMaterials;
    // Filtro por texto
    if (searchQuery.isNotEmpty) {
      result = result.where((m) => m.title.toLowerCase().contains(searchQuery.toLowerCase())).toList();
    }
    // Filtro por curso (grau)
    if (selectedDegreeId != null) {
      result = result.where((m) => m.courseId == selectedDegreeId).toList();
    }
    // Filtro por disciplina
    if (selectedSubjectName != null) {
      result = result.where((m) => m.subjectName == selectedSubjectName).toList();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F5F5),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildSearchBar(),
                  const SizedBox(height: 12),
                  _buildFilterRow(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator(color: Color(0xFFB22222)))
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
                            widget.onCreditsChanged(widget.credits - material.unlockCost);
                            widget.onRefresh?.call();
                          },
                          userId: widget.userId,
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

  // Linha com dois filtros (Curso e Disciplina)
  Widget _buildFilterRow() {
    return Row(
      children: [
        Expanded(
          child: _buildDegreeDropdown(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSubjectDropdown(),
        ),
      ],
    );
  }

  Widget _buildDegreeDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          hint: const Text('Curso'),
          value: selectedDegreeId,
          items: [
            const DropdownMenuItem(value: null, child: Text('Todos os cursos')),
            ...availableDegrees.map((degree) => DropdownMenuItem(
              value: degree.id,
              child: Text(degree.name),
            )),
          ],
          onChanged: (newValue) {
            setState(() {
              selectedDegreeId = newValue;
              selectedSubjectName = null; // reset disciplina quando muda curso
              _updateAvailableSubjects();
            });
          },
        ),
      ),
    );
  }

  Widget _buildSubjectDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          hint: const Text('Disciplina'),
          value: selectedSubjectName,
          items: [
            const DropdownMenuItem(value: null, child: Text('Todas as disciplinas')),
            ...availableSubjects.map((subject) => DropdownMenuItem(
              value: subject,
              child: Text(subject),
            )),
          ],
          onChanged: (newValue) {
            setState(() => selectedSubjectName = newValue);
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: const Color(0xFFB22222),
      padding: const EdgeInsets.only(top: 48, left: 16, right: 16, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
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
          ),
          CreditBadge(credits: widget.credits),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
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
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Procurar resumos...',
                prefixIcon: Icon(Icons.search, color: Color(0xFFB22222)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void refresh() {
    _loadMaterials();
  }
}

class _MaterialCard extends StatelessWidget {
  final StudyMaterial material;
  final int credits;
  final VoidCallback onUnlock;
  final VoidCallback? onRefresh;
  final String userId;

  const _MaterialCard({
    required this.material,
    required this.credits,
    required this.onUnlock,
    required this.userId,
    this.onRefresh,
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
              onUnlock: () {
                onUnlock();
                onRefresh?.call();
              },
              alreadyUnlocked: material.authorId == userId,
              currentUserId: userId,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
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
                        Text(material.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(
                          material.subjectName.isNotEmpty ? material.subjectName : material.courseName,
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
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
                    child: const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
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