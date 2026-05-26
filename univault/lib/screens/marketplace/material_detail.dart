import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/study_material.dart';
import '../../services/firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class MaterialDetailScreen extends StatefulWidget {
  final StudyMaterial material;
  final int credits;
  final VoidCallback onUnlock;
  final bool alreadyUnlocked;
  final String? currentUserId;
  final VoidCallback? onDelete;

  const MaterialDetailScreen({
    super.key,
    required this.material,
    required this.credits,
    required this.onUnlock,
    this.alreadyUnlocked = false,
    this.currentUserId,
    this.onDelete,
  });

  @override
  State<MaterialDetailScreen> createState() => _MaterialDetailScreenState();
}

class _MaterialDetailScreenState extends State<MaterialDetailScreen> {
  late bool unlocked;
  late int likeCount;
  late bool isLiked;
  bool _isUnlocking = false;
  bool _isChecking = true;
  bool _isLiking = false;

  String? _localPdfPath;
  bool _isPdfLoading = false;

  // Derived type helpers
  bool get _isPdf =>
      widget.material.type.name == 'pdf' ||
          widget.material.fileURL.toLowerCase().contains('.pdf');

  bool get _isDocx =>
      widget.material.type.name == 'docx' ||
          widget.material.fileURL.toLowerCase().contains('.docx');

  bool get _isSlides =>
      widget.material.type.name == 'slides' ||
          widget.material.fileURL.toLowerCase().contains('.pptx');

  /// Google Docs Viewer URL — works for DOCX and PPTX stored on Firebase Storage.
  String get _googleDocsViewerUrl =>
      'https://docs.google.com/viewer?url=${Uri.encodeComponent(widget.material.fileURL)}&embedded=true';

  @override
  void initState() {
    super.initState();
    likeCount = widget.material.likeCount;
    isLiked = widget.material.likedBy.contains(widget.currentUserId);
    _checkIfAlreadyUnlocked();
  }

  Future<void> _downloadPdf() async {
    if (_localPdfPath != null || _isPdfLoading) return;
    setState(() => _isPdfLoading = true);
    try {
      final response = await http.get(Uri.parse(widget.material.fileURL));
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${widget.material.id}.pdf');
      await file.writeAsBytes(response.bodyBytes);
      if (mounted) setState(() => _localPdfPath = file.path);
    } catch (e) {
      debugPrint('Erro ao baixar PDF: $e');
    } finally {
      if (mounted) setState(() => _isPdfLoading = false);
    }
  }

  Future<void> _checkIfAlreadyUnlocked() async {
    if (widget.currentUserId == null) {
      setState(() {
        unlocked = false;
        _isChecking = false;
      });
      return;
    }

    if (widget.currentUserId == widget.material.authorId) {
      setState(() {
        unlocked = true;
        _isChecking = false;
      });
      return;
    }

    try {
      final query = await FirebaseFirestore.instance
          .collection('transactions')
          .where('studentId', isEqualTo: widget.currentUserId)
          .where('materialId', isEqualTo: widget.material.id)
          .where('type', isEqualTo: 2)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        setState(() => unlocked = true);
      } else {
        setState(() => unlocked = widget.alreadyUnlocked);
      }
    } catch (e) {
      debugPrint('Erro ao verificar desbloqueio: $e');
      setState(() => unlocked = widget.alreadyUnlocked);
    } finally {
      setState(() => _isChecking = false);
      if (_isPdf) _downloadPdf(); // only PDFs need local download for flutter_pdfview
    }
  }

  Future<void> _handleUnlock() async {
    if (_isUnlocking || widget.currentUserId == null) return;
    if (widget.credits < widget.material.unlockCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Créditos insuficientes!'), backgroundColor: Color(0xFFB22222)),
      );
      return;
    }

    setState(() => _isUnlocking = true);
    try {
      await FirestoreService.recordUnlock(
        studentId: widget.currentUserId!,
        materialId: widget.material.id,
        cost: widget.material.unlockCost,
      );
      widget.onUnlock();
      if (mounted) {
        setState(() => unlocked = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Material desbloqueado com sucesso!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao desbloquear: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isUnlocking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPreviewCard(),
                  const SizedBox(height: 16),
                  _infoCard(),
                  const SizedBox(height: 16),
                  _descriptionCard(),
                  const SizedBox(height: 16),
                  if (unlocked) _fileButton() else _unlockButton(),
                  const SizedBox(height: 16),
                  if (widget.currentUserId == widget.material.authorId)
                    _deleteButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: const Color(0xFFB22222),
      padding: const EdgeInsets.only(top: 48, left: 8, right: 16, bottom: 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              widget.material.title,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top bar ────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: Colors.grey.shade50,
              child: Row(
                children: [
                  Icon(_typeIcon, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.material.title,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    unlocked ? Icons.lock_open : Icons.lock,
                    size: 15,
                    color: unlocked ? Colors.green : Colors.grey,
                  ),
                ],
              ),
            ),

            // ── Preview area (340 px tall) ─────────────────────────────────
            SizedBox(
              height: 340,
              child: Stack(
                children: [
                  // Content: PDF viewer or non-PDF placeholder
                  if (_isPdf)
                    _buildPdfPreview()
                  else
                    _buildNonPdfPreview(),

                  // Gradient fade overlay when locked
                  if (!unlocked)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withOpacity(0.0),
                                Colors.white.withOpacity(0.5),
                                Colors.white.withOpacity(0.95),
                              ],
                              stops: const [0.3, 0.65, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Lock message when locked
                  if (!unlocked)
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lock, size: 14, color: Color(0xFFB22222)),
                              const SizedBox(width: 6),
                              Text(
                                'Desbloqueia para ver o documento completo',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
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

  // ── PDF inline preview (flutter_pdfview) ─────────────────────────────────

  Widget _buildPdfPreview() {
    if (_isPdfLoading || _localPdfPath == null) {
      return Container(
        color: Colors.grey.shade100,
        child: Center(
          child: _isPdfLoading
              ? const CircularProgressIndicator(color: Color(0xFFB22222))
              : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.picture_as_pdf_outlined, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text('A carregar pré-visualização...',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
            ],
          ),
        ),
      );
    }
    return PDFView(
      filePath: _localPdfPath!,
      enableSwipe: unlocked,
      swipeHorizontal: false,
      autoSpacing: false,
      pageFling: false,
      pageSnap: false,
      defaultPage: 0,
      fitPolicy: FitPolicy.WIDTH,
      preventLinkNavigation: true,
    );
  }

  // ── Non-PDF preview: styled card for DOCX / PPTX ────────────────────────
  //
  // Native rendering of Word/PowerPoint files is not supported on Flutter
  // without a native plugin. We show a polished placeholder with file info
  // and — when unlocked — a button to open via Google Docs Viewer in the
  // system browser, which renders both DOCX and PPTX correctly.

  Widget _buildNonPdfPreview() {
    final isDocx = _isDocx;
    final Color accentColor = isDocx ? const Color(0xFF1565C0) : const Color(0xFFE65100);
    final Color bgColor = isDocx
        ? const Color(0xFFE3F2FD)
        : const Color(0xFFFFF3E0);
    final IconData fileIcon = isDocx
        ? Icons.description_outlined
        : Icons.slideshow_outlined;
    final String typeLabel = isDocx ? 'Word Document' : 'PowerPoint Slides';
    final String typeTag = isDocx ? 'DOCX' : 'PPTX';

    return Container(
      color: Colors.grey.shade50,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // File type badge
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(fileIcon, size: 52, color: accentColor),
            ),
            const SizedBox(height: 16),

            // Type tag pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                typeTag,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 10),

            Text(
              typeLabel,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                unlocked
                    ? 'Usa o botão abaixo para abrir\no ficheiro no Google Docs'
                    : 'Desbloqueia para aceder ao ficheiro completo',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
            ),

            // Quick-open button when already unlocked (inside preview area)
            if (unlocked) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _openWithGoogleDocs,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.open_in_browser, size: 18),
                label: const Text('Abrir no Google Docs'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  IconData get _typeIcon {
    if (_isPdf) return Icons.picture_as_pdf_outlined;
    if (_isDocx) return Icons.description_outlined;
    if (_isSlides) return Icons.slideshow_outlined;
    return Icons.insert_drive_file_outlined;
  }

  Future<void> _openWithGoogleDocs() async {
    final uri = Uri.parse(_googleDocsViewerUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível abrir o ficheiro.')),
        );
      }
    }
  }

  Widget _infoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow(Icons.person_outline, 'Autor: ${widget.material.authorName}'),
          const SizedBox(height: 8),
          _infoRow(Icons.book_outlined, 'Cadeira: ${widget.material.subjectName}'),
          const SizedBox(height: 8),
          _infoRow(Icons.school_outlined, 'Curso: ${widget.material.courseName}'),
          const SizedBox(height: 8),
          _infoRow(Icons.monetization_on_outlined, '${widget.material.unlockCost} créditos'),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.red : Colors.grey,
                ),
                onPressed: (_isLiking || !unlocked || widget.currentUserId == null)
                    ? null
                    : () async {
                  setState(() => _isLiking = true);

                  try {
                    await FirestoreService.toggleLikeMaterial(
                      materialId: widget.material.id,
                      userId: widget.currentUserId!,
                      isLiked: isLiked,
                    );

                    setState(() {
                      if (isLiked) {
                        likeCount--;
                        isLiked = false;
                      } else {
                        likeCount++;
                        isLiked = true;
                      }
                    });
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erro ao atualizar like: $e')),
                      );
                    }
                  } finally {
                    setState(() => _isLiking = false);
                  }
                },
              ),
              Text(
                '$likeCount gostos',
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _descriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Descrição', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            widget.material.description,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _fileButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ficheiro disponível', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () async {
              final url = widget.material.fileURL;
              final uri = Uri.parse(url);
              try {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Não foi possível abrir o ficheiro.')),
                  );
                }
              }
            },
            icon: const Icon(Icons.open_in_browser),
            label: const Text('Abrir ficheiro'),
          ),
        ],
      ),
    );
  }

  Widget _unlockButton() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, color: Colors.grey),
              SizedBox(width: 8),
              Text('Conteúdo bloqueado', style: TextStyle(color: Colors.grey, fontSize: 14)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            key: const Key('unlockButton'),
            onPressed: (widget.currentUserId == null || unlocked || _isUnlocking) ? null : _handleUnlock,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB22222),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _isUnlocking
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('Desbloquear por ${widget.material.unlockCost} créditos'),
          ),
        ),
      ],
    );
  }

  Widget _deleteButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.delete),
        label: const Text("Eliminar conteúdo"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("Eliminar conteúdo"),
              content: const Text("Tens a certeza que queres apagar este resumo?"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("Cancelar"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("Eliminar"),
                ),
              ],
            ),
          );

          if (confirm == true) {
            await FirestoreService.deleteMaterial(widget.material.id);
            widget.onDelete?.call();
            if (mounted) {
              Navigator.pop(context, true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Conteúdo eliminado")),
              );
            }
          }
        },
      ),
    );
  }
}