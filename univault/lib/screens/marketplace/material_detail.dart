import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/study_material.dart';
import '../../services/firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class MaterialDetailScreen extends StatefulWidget {
  final StudyMaterial material;
  final int credits;
  final VoidCallback onUnlock;
  final bool alreadyUnlocked;
  final String? currentUserId;

  const MaterialDetailScreen({
    super.key,
    required this.material,
    required this.credits,
    required this.onUnlock,
    this.alreadyUnlocked = false,
    this.currentUserId,
  });

  @override
  State<MaterialDetailScreen> createState() => _MaterialDetailScreenState();
}

class _MaterialDetailScreenState extends State<MaterialDetailScreen> {
  late bool unlocked;
  bool _isUnlocking = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkIfAlreadyUnlocked();
  }

  Future<void> _checkIfAlreadyUnlocked() async {
    // Se não tem userId, não pode desbloquear (mostra bloqueado)
    if (widget.currentUserId == null) {
      setState(() {
        unlocked = false;
        _isChecking = false;
      });
      return;
    }

    // Se for o autor do material, está automaticamente desbloqueado
    if (widget.currentUserId == widget.material.authorId) {
      setState(() {
        unlocked = true;
        _isChecking = false;
      });
      return;
    }

    // Caso contrário, verificar no Firestore se já existe transação de desbloqueio
    try {
      final query = await FirebaseFirestore.instance
          .collection('transactions')
          .where('studentId', isEqualTo: widget.currentUserId)
          .where('materialId', isEqualTo: widget.material.id)
          .where('type', isEqualTo: 2) // SPENT
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        setState(() => unlocked = true);
      } else {
        setState(() => unlocked = widget.alreadyUnlocked);
      }
    } catch (e) {
      print('Erro ao verificar desbloqueio: $e');
      setState(() => unlocked = widget.alreadyUnlocked);
    } finally {
      setState(() => _isChecking = false);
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
      // Registar transação e gastar créditos
      await FirestoreService.recordUnlock(
        studentId: widget.currentUserId!,
        materialId: widget.material.id,
        cost: widget.material.unlockCost,
      );
      // Notificar a tela anterior (Marketplace) para atualizar créditos
      widget.onUnlock();
      if (mounted) setState(() => unlocked = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Material desbloqueado com sucesso!'), backgroundColor: Colors.green),
      );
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
                  _buildPlaceholderImage(),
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

  Widget _buildPlaceholderImage() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(child: Icon(Icons.description, size: 50, color: Colors.grey)),
    );
  }

  Widget _infoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow(Icons.person_outline, 'Autor: ${widget.material.authorId}'),
          const SizedBox(height: 8),
          _infoRow(Icons.school_outlined, 'Disciplina: ${widget.material.courseId}'),
          const SizedBox(height: 8),
          _infoRow(Icons.monetization_on_outlined, '${widget.material.unlockCost} créditos'),
          const SizedBox(height: 8),
          _infoRow(Icons.favorite_border, '${widget.material.likeCount} gostos'),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.grey, fontSize: 14)),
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
          Text(widget.material.description, style: const TextStyle(color: Colors.grey, fontSize: 14)),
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
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              } else {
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
              content: const Text(
                "Tens a certeza que queres apagar este resumo?",
              ),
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

            if (mounted) {
              Navigator.pop(context, true);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Conteúdo eliminado"),
                ),
              );
            }
          }
        },
      ),
    );
  }
}