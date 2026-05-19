import 'package:admin_web/features/demandes/model/demande_compte_model.dart';
import 'package:admin_web/features/demandes/view/demande_detail_page.dart';
import 'package:admin_web/features/demandes/view_model/demande_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'shared_widgets.dart';

class DemandeListTable extends StatelessWidget {
  const DemandeListTable({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DemandeViewModel>();
    final demandes = vm.demandes;

    if (demandes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_rounded, size: 56, color: AppColors.textMuted),
            const SizedBox(height: 16),
            const Text(
              'Aucune demande trouvée',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [ 
            // Table header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              color: AppColors.surfaceElevated,
              child: const Row(
                children: [
                  _HeaderCell('ID', flex: 1),
                  _HeaderCell('Identité', flex: 4),
                  _HeaderCell('CIN', flex: 2),
                  _HeaderCell('Email', flex: 3),
                  _HeaderCell('Score visage', flex: 3),
                  _HeaderCell('Statut', flex: 2),
                  _HeaderCell('Action', flex: 1),
                ],
              ),
            ),
            // Rows
            Expanded(
              child: ListView.separated(
                itemCount: demandes.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: AppColors.border),
                itemBuilder: (context, i) =>
                    _DemandeRow(demande: demandes[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final int flex;

  const _HeaderCell(this.text, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _DemandeRow extends StatefulWidget {
  final DemandeCompte demande;
  const _DemandeRow({required this.demande});

  @override
  State<_DemandeRow> createState() => _DemandeRowState();
}

class _DemandeRowState extends State<_DemandeRow> {
  bool _hovered = false;

  void _navigateToDetail(BuildContext context) async {
  final vm = context.read<DemandeViewModel>();

  await vm.selectDemande(widget.demande.id);

  final detail = vm.selectedDetail;

  if (detail == null) return;

  Navigator.of(context).push(
    PageRouteBuilder(
      pageBuilder: (_, animation, __) => DemandeDetailPage(
        demande: detail, // ✅ DemandeDetail ici
      ),
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          ),
        );
      },
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final d = widget.demande;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => _navigateToDetail(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          color: _hovered
              ? AppColors.primary.withOpacity(0.05)
              : Colors.transparent,
          child: Row(
            children: [
              // ID
              Expanded(
                flex: 1,
                child: Text(
                  '#${d.id}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              // Identité
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.primary.withOpacity(0.15),
                      child: Text(
                        d.prenom.isNotEmpty
                            ? d.prenom[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppColors.primaryLight,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.nom + ' ' + d.prenom,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            d.telephone,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // CIN
              Expanded(
                flex: 2,
                child: Text(
                  d.cin,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontFamily: 'monospace',
                    letterSpacing: 1,
                  ),
                ),
              ),
              // Email
              Expanded(
                flex: 3,
                child: Text(
                  d.email,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Score
              Expanded(
                flex: 3,
                child: _ScoreChip(score: d.scoreSimilarite),
              ),
              // Statut
              Expanded(
                flex: 2,
                child: StatusBadge(statut: d.statut),
              ),
              // Action arrow
              Expanded(
                flex: 1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: _hovered
                        ? AppColors.primary
                        : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _ScoreChip extends StatelessWidget {
  final double score;
  const _ScoreChip({required this.score});

  Color get _color {
    if (score >= 80) return AppColors.success;
    if (score >= 60) return AppColors.warning;
    return AppColors.danger;
  }

  String get _label {
    if (score >= 80) return 'Élevé';
    if (score >= 60) return 'Moyen';
    return 'Faible';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          height: 6,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: score / 100,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(_color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${score.toStringAsFixed(0)}%',
          style: TextStyle(
            color: _color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: _color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            _label,
            style: TextStyle(
              color: _color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}