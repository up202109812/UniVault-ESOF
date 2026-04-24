import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../models/study_material.dart';
import '../../models/material_type.dart' as mt;
import '../../services/database.dart';
import '../../services/firestore.dart';

// ─── FEUP degree + course data ────────────────────────────────────────────────

class _Degree {
  final String id;
  final String name;
  final String code;
  const _Degree(this.id, this.name, this.code);
}

class _Course {
  final String id;
  final String name;
  final String code;
  final String degreeId;
  final int year;
  final int semester;
  const _Course(this.id, this.name, this.code, this.degreeId, this.year, this.semester);
}

const _degrees = [
  _Degree('leic',  'L.EIC — Eng. Informática e Computação',    'L.EIC'),
  _Degree('lec',   'L.EC — Eng. Civil',                         'L.EC'),
  _Degree('lem',   'L.EM — Eng. Mecânica',                      'L.EM'),
  _Degree('lee',   'L.EE — Eng. Electrotécnica e Computadores', 'L.EE'),
  _Degree('leq',   'L.EQ — Eng. Química',                       'L.EQ'),
  _Degree('leb',   'L.EB — Bioengenharia',                      'L.EB'),
  _Degree('lemat', 'L.EMat — Eng. de Materiais',                'L.EMat'),
  _Degree('legi',  'L.EGI — Eng. e Gestão Industrial',          'L.EGI'),
  _Degree('leea',  'L.EEA — Eng. Aeroespacial',                 'L.EEA'),
];

const _courses = [
  // L.EIC — Year 1
  _Course('leic_prog',  'Programação',                              'PROG',  'leic', 1, 1),
  _Course('leic_fis1',  'Física I',                                 'FIS1',  'leic', 1, 1),
  _Course('leic_am1',   'Análise Matemática I',                     'AM1',   'leic', 1, 1),
  _Course('leic_alg',   'Álgebra Linear',                           'ALG',   'leic', 1, 1),
  _Course('leic_fcom',  'Fundamentos de Comunicações',              'FC',    'leic', 1, 2),
  _Course('leic_lcom',  'Lógica Computacional',                     'LCOM',  'leic', 1, 2),
  _Course('leic_am2',   'Análise Matemática II',                    'AM2',   'leic', 1, 2),
  _Course('leic_md',    'Matemática Discreta',                      'MD',    'leic', 1, 2),
  // L.EIC — Year 2
  _Course('leic_aed',   'Algoritmos e Estruturas de Dados',         'AED',   'leic', 2, 1),
  _Course('leic_ldts',  'Lab. Design de Tecnologia e Serviços',     'LDTS',  'leic', 2, 1),
  _Course('leic_fsi',   'Fundamentos de Segurança Informática',     'FSI',   'leic', 2, 1),
  _Course('leic_pfl',   'Programação Funcional e em Lógica',        'PFL',   'leic', 2, 1),
  _Course('leic_lbaw',  'Lab. Bases de Dados e Aplicações Web',     'LBAW',  'leic', 2, 2),
  _Course('leic_bd',    'Bases de Dados',                           'BD',    'leic', 2, 2),
  _Course('leic_comp',  'Compiladores',                             'COM',   'leic', 2, 2),
  _Course('leic_es',    'Engenharia de Software',                   'ES',    'leic', 2, 2),
  _Course('leic_so',    'Sistemas Operativos',                      'SO',    'leic', 2, 2),
  // L.EIC — Year 3
  _Course('leic_rcom',  'Redes de Computadores',                    'RCOM',  'leic', 3, 1),
  _Course('leic_cgra',  'Computação Gráfica',                       'CGRA',  'leic', 3, 1),
  _Course('leic_ia',    'Inteligência Artificial',                  'IA',    'leic', 3, 1),
  _Course('leic_sdis',  'Sistemas Distribuídos',                    'SDIS',  'leic', 3, 2),
  _Course('leic_lpoo',  'Ling. e Paradigmas Orientadas a Objetos',  'LPOO',  'leic', 3, 2),
  // L.EM
  _Course('lem_mec1',   'Mecânica I',                               'MEC1',  'lem', 1, 1),
  _Course('lem_am1',    'Análise Matemática I',                     'AM1',   'lem', 1, 1),
  _Course('lem_termo',  'Termodinâmica',                            'TERM',  'lem', 1, 2),
  _Course('lem_mdf',    'Mecânica dos Fluidos',                     'MDF',   'lem', 2, 1),
  _Course('lem_rmat',   'Resistência dos Materiais',                'RMAT',  'lem', 2, 2),
  // L.EC
  _Course('lec_const1', 'Construção I',                             'CONS1', 'lec', 1, 1),
  _Course('lec_estru',  'Estruturas',                               'EST',   'lec', 2, 1),
  _Course('lec_hidro',  'Hidráulica',                               'HID',   'lec', 2, 2),
  // L.EE
  _Course('lee_circ1',  'Circuitos I',                              'CIRC1', 'lee', 1, 1),
  _Course('lee_elect',  'Electrónica',                              'ELET',  'lee', 2, 1),
  _Course('lee_sist',   'Sistemas de Controlo',                     'SC',    'lee', 2, 2),
];

// ─────────────────────────────────────────────────────────────────────────────

class UploadScreen extends StatefulWidget {
  final String userId;
  final VoidCallback? onUploadSuccess;

  const UploadScreen({
    super.key,
    required this.userId,
    this.onUploadSuccess,
  });

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();

  _Degree?  _selectedDegree;
  int?      _selectedYear;
  int?      _selectedSemester;
  _Course?  _selectedCourse;
  mt.MaterialType _selectedType = mt.MaterialType.pdf;

  // File picking
  PlatformFile? _pickedFile;

  bool _isUploading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ─── Filtering helpers ────────────────────────────────────────────────────

  List<_Course> get _filteredCourses {
    if (_selectedDegree == null) return [];
    return _courses.where((c) {
      if (c.degreeId != _selectedDegree!.id) return false;
      if (_selectedYear != null && c.year != _selectedYear) return false;
      if (_selectedSemester != null && c.semester != _selectedSemester) return false;
      return true;
    }).toList();
  }

  List<int> get _availableYears {
    if (_selectedDegree == null) return [];
    return _courses
        .where((c) => c.degreeId == _selectedDegree!.id)
        .map((c) => c.year)
        .toSet()
        .toList()
      ..sort();
  }

  List<int> get _availableSemesters {
    if (_selectedDegree == null) return [];
    return _courses
        .where((c) =>
    c.degreeId == _selectedDegree!.id &&
        (_selectedYear == null || c.year == _selectedYear))
        .map((c) => c.semester)
        .toSet()
        .toList()
      ..sort();
  }

  void _onDegreeChanged(_Degree? d) {
    setState(() {
      _selectedDegree   = d;
      _selectedYear     = null;
      _selectedSemester = null;
      _selectedCourse   = null;
    });
  }

  // ─── File picking ─────────────────────────────────────────────────────────

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'pptx'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _pickedFile = result.files.first;
        // Auto-select type from extension
        final ext = _pickedFile!.extension?.toLowerCase();
        if (ext == 'pdf')  _selectedType = mt.MaterialType.pdf;
        if (ext == 'docx') _selectedType = mt.MaterialType.docx;
        if (ext == 'pptx') _selectedType = mt.MaterialType.slides;
      });
    }
  }

  // ─── Submit ───────────────────────────────────────────────────────────────

  Future<void> _upload() async {
    final title = _titleCtrl.text.trim();
    final desc  = _descCtrl.text.trim();

    if (title.isEmpty) { _snack('Adiciona um título.'); return; }
    if (_selectedCourse == null) { _snack('Seleciona uma disciplina.'); return; }
    if (_pickedFile == null) { _snack('Seleciona um ficheiro.'); return; }

    setState(() => _isUploading = true);

    try {
      final courseId = await DatabaseService.findOrCreateCourse(
        _selectedCourse!.name,
        code:     _selectedCourse!.code,
        degreeId: _selectedDegree!.id,
        year:     _selectedYear ?? _selectedCourse!.year,
        semester: _selectedSemester ?? _selectedCourse!.semester,
      );

      // No Firebase Storage — use empty URL for now
      const downloadUrl = '';

      final material = StudyMaterial(
        id:          'mat_${DateTime.now().millisecondsSinceEpoch}',
        title:       title,
        description: desc,
        fileURL:     downloadUrl,
        type:        _selectedType,
        unlockCost:  5,
        likeCount:   0,
        authorId:    widget.userId,
        courseId:    courseId,
      );

      // Save to Firestore so ALL users see it
      await FirestoreService.saveMaterial(material);

      // Save locally too
      await DatabaseService.insertMaterial(material);

      // Give the uploader 5 credits
      await DatabaseService.addCredits(widget.userId, 5);

      if (mounted) {
        _snack('Resumo submetido com sucesso!', color: const Color(0xFF2E7D32));
        _titleCtrl.clear();
        _descCtrl.clear();
        setState(() {
          _selectedDegree   = null;
          _selectedYear     = null;
          _selectedSemester = null;
          _selectedCourse   = null;
          _selectedType     = mt.MaterialType.pdf;
          _pickedFile       = null;
        });
        widget.onUploadSuccess?.call();
      }
    } catch (e, stack) {
      print('UPLOAD ERROR: $e');
      print('STACK: $stack');
      if (mounted) _snack('Erro: $e', color: Colors.red);
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _snack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // ✅ No Scaffold here — RootScreen's Scaffold is the host.
    // Removing the nested Scaffold fixes the "can't type in text fields" bug
    // that happens when UploadScreen is inside an IndexedStack.
    return Container(
      color: const Color(0xFFF5F5F5),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Partilhar Resumo',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  // ── Title + Description ───────────────────────────────────
                  _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _field(
                        key: const Key('titleField'),
                        ctrl: _titleCtrl,
                        label: 'Título *',
                        icon: Icons.title,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Escreve tags e descreve o conteúdo do teu material para ser mais facilmente encontrado',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _field(
                        key: const Key('descriptionField'),
                        ctrl: _descCtrl,
                        label: 'Descrição / Tags',
                        icon: Icons.label_outline,
                        maxLines: 4,
                      ),
                    ],
                  )),

                  const SizedBox(height: 16),

                  // ── Degree / Course ───────────────────────────────────────
                  _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Curso e Disciplina',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 14),

                      _dropdown<_Degree>(
                        key: const Key('degreeDropdown'),
                        label: 'Licenciatura *',
                        icon: Icons.school_outlined,
                        value: _selectedDegree,
                        items: _degrees,
                        itemLabel: (d) => d.name,
                        onChanged: _onDegreeChanged,
                      ),

                      if (_selectedDegree != null) ...[
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(
                            child: _dropdown<int>(
                              label: 'Ano',
                              icon: Icons.calendar_today_outlined,
                              value: _selectedYear,
                              items: _availableYears,
                              itemLabel: (y) => '${y}º ano',
                              onChanged: (y) => setState(() {
                                _selectedYear     = y;
                                _selectedSemester = null;
                                _selectedCourse   = null;
                              }),
                              nullable: true,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _dropdown<int>(
                              label: 'Semestre',
                              icon: Icons.access_time_outlined,
                              value: _selectedSemester,
                              items: _availableSemesters,
                              itemLabel: (s) => '${s}º sem.',
                              onChanged: (s) => setState(() {
                                _selectedSemester = s;
                                _selectedCourse   = null;
                              }),
                              nullable: true,
                            ),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        _filteredCourses.isEmpty
                            ? Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: const Row(children: [
                            Icon(Icons.info_outline, color: Colors.grey, size: 18),
                            SizedBox(width: 8),
                            Text('Nenhuma disciplina encontrada.',
                                style: TextStyle(color: Colors.grey)),
                          ]),
                        )
                            : _dropdown<_Course>(
                          key: const Key('courseDropdown'),
                          label: 'Disciplina *',
                          icon: Icons.menu_book_outlined,
                          value: _selectedCourse,
                          items: _filteredCourses,
                          itemLabel: (c) => '${c.code} — ${c.name}',
                          onChanged: (c) => setState(() => _selectedCourse = c),
                        ),
                      ],

                      if (_selectedCourse != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFB22222).withOpacity(0.07),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(children: [
                            const Icon(Icons.check_circle_outline,
                                color: Color(0xFFB22222), size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '${_selectedDegree!.code}  ·  ${_selectedCourse!.year}º ano  ·  ${_selectedCourse!.semester}º semestre',
                              style: const TextStyle(
                                  color: Color(0xFFB22222), fontSize: 13),
                            ),
                          ]),
                        ),
                      ],
                    ],
                  )),

                  const SizedBox(height: 16),

                  // ── File picker ───────────────────────────────────────────
                  _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ficheiro',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _pickFile,
                        child: Container(
                          key: const Key('filePicker'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _pickedFile != null
                                  ? const Color(0xFFB22222)
                                  : Colors.grey.shade300,
                              width: _pickedFile != null ? 2 : 1,
                            ),
                          ),
                          child: _pickedFile == null
                              ? Column(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.upload_file,
                                size: 36, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            const Text('Clica para selecionar ficheiro',
                                style: TextStyle(color: Colors.grey, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text('PDF, DOCX ou PPTX',
                                style: TextStyle(
                                    color: Colors.grey.shade400, fontSize: 12)),
                          ])
                              : Row(children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFB22222).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.insert_drive_file,
                                  color: Color(0xFFB22222)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_pickedFile!.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14),
                                        overflow: TextOverflow.ellipsis),
                                    Text(
                                      '${(_pickedFile!.size / 1024).toStringAsFixed(1)} KB · ${_pickedFile!.extension?.toUpperCase()}',
                                      style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 12),
                                    ),
                                  ]),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.grey),
                              onPressed: () => setState(() => _pickedFile = null),
                            ),
                          ]),
                        ),
                      ),
                    ],
                  )),

                  const SizedBox(height: 16),

                  // ── Type selector ─────────────────────────────────────────
                  _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tipo de material',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 12),
                      Row(
                        children: mt.MaterialType.values.map((t) {
                          final selected = _selectedType == t;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedType = t),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFFB22222)
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFFB22222)
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    t.displayName,
                                    style: TextStyle(
                                      color: selected ? Colors.white : Colors.grey,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  )),

                  const SizedBox(height: 24),

                  // ── Submit ────────────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('uploadButton'),
                      onPressed: _isUploading ? null : _upload,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB22222),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: _isUploading
                          ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        _isUploading ? 'A enviar...' : 'Partilhar Resumo',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      color: const Color(0xFFB22222),
      padding: const EdgeInsets.only(top: 48, left: 16, right: 16, bottom: 16),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: const Center(
            child: Text('U',
                style: TextStyle(color: Color(0xFFB22222),
                    fontWeight: FontWeight.bold, fontSize: 18)),
          ),
        ),
        const SizedBox(width: 10),
        const Text('UniVault',
            style: TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _card(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.07),
              blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: child,
    );
  }

  Widget _field({
    Key? key,
    required TextEditingController ctrl,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      key: key,
      controller: ctrl,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFB22222)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFB22222), width: 2),
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    Key? key,
    required String label,
    required IconData icon,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required void Function(T?) onChanged,
    bool nullable = false,
  }) {
    return DropdownButtonFormField<T>(
      key: key,
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFB22222)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFB22222), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      hint: Text(label.replaceAll(' *', ''),
          style: const TextStyle(color: Colors.grey)),
      items: [
        if (nullable)
          DropdownMenuItem<T>(
              value: null,
              child: const Text('Todos', style: TextStyle(color: Colors.grey))),
        ...items.map((item) => DropdownMenuItem<T>(
          value: item,
          child: Text(itemLabel(item),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14)),
        )),
      ],
      onChanged: onChanged,
    );
  }
}