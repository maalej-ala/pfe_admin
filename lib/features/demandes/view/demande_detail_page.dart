// lib/features/demandes/view/demande_detail_page.dart

import 'package:admin_web/features/demandes/model/demande_compte_model.dart';
import 'package:admin_web/features/demandes/model/demande_detail_model.dart';
import 'package:admin_web/features/demandes/view_model/demande_view_model.dart';
import 'package:admin_web/widgets/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DemandeDetailPage extends StatefulWidget {
  final DemandeDetail demande;

  const DemandeDetailPage({super.key, required this.demande});

  @override
  State<DemandeDetailPage> createState() => _DemandeDetailPageState();
}

class _DemandeDetailPageState extends State<DemandeDetailPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;
  late DemandeDetail demande;

  @override
  void initState() {
    super.initState();
    demande = widget.demande;
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [
            _DetailTopBar(demande: demande),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Score Banner ─────────────────────────────────
                    _ScoreBanner(score: demande.scoreSimilarite),
                    const SizedBox(height: 28),
                    // ── Images + OCR + Identité + CIN ────────────────
                    _MediaAndInfoRow(demande: demande),
                    const SizedBox(height: 28),
                    // ── Adresse + Situation personnelle + Pro ─────────
                    _SituationRow(demande: demande),
                    const SizedBox(height: 28),
                    // ── Decision ─────────────────────────────────────
                    if (demande.statut == StatutDemande.enAttente)
                      _DecisionSection(demande: demande),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// TOP BAR
// ═════════════════════════════════════════════════════════════════════════════
class _DetailTopBar extends StatelessWidget {
  final DemandeDetail demande;
  const _DetailTopBar({required this.demande});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // Back button
          _GlassButton(
            onTap: () => Navigator.of(context).pop(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.arrow_back_ios_new_rounded,
                    size: 13, color: AppColors.textSecondary),
                SizedBox(width: 6),
                Text('Retour',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const Spacer(),
          // Nav buttons
          Row(
            children: [
              _GlassButton(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.chevron_left_rounded,
                        size: 16, color: AppColors.textSecondary),
                    SizedBox(width: 4),
                    Text('Précédent',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _GlassButton(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text('Suivant',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded,
                        size: 16, color: AppColors.textSecondary),
                  ],
                ),
              ),
              const SizedBox(width: 20),
            ],
          ),
          // Breadcrumb
          Row(
            children: [
              const Text('Demandes',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.chevron_right_rounded,
                    size: 16, color: AppColors.textMuted),
              ),
              Text(
                'Demande #${demande.id}',
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Spacer(),
          // Name + status
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withOpacity(0.15),
                child: Text(
                  demande.prenom.isNotEmpty
                      ? demande.prenom[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                      color: AppColors.primaryLight,
                      fontWeight: FontWeight.w700,
                      fontSize: 14),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${demande.nom} ${demande.prenom}',
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700),
                  ),
                  Text(demande.email,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11)),
                ],
              ),
              const SizedBox(width: 16),
              StatusBadge(statut: demande.statut),
            ],
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SCORE BANNER
// ═════════════════════════════════════════════════════════════════════════════
class _ScoreBanner extends StatelessWidget {
  final double score;
  const _ScoreBanner({required this.score});

  Color get _color {
    if (score >= 80) return AppColors.success;
    if (score >= 60) return AppColors.warning;
    return AppColors.danger;
  }

  String get _verdict {
    if (score >= 80) return 'Identité confirmée';
    if (score >= 60) return 'Vérification recommandée';
    return 'Identité douteuse';
  }

  String get _detail {
    if (score >= 80)
      return 'Le visage live correspond très bien au visage sur le CIN.';
    if (score >= 60) return 'Correspondance partielle — examen manuel requis.';
    return 'Faible correspondance entre le visage live et le CIN.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          // Circular score
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 6,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(_color),
                ),
                Center(
                  child: Text(
                    '${score.toStringAsFixed(0)}%',
                    style: TextStyle(
                        color: _color,
                        fontSize: 15,
                        fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      score >= 80
                          ? Icons.verified_rounded
                          : score >= 60
                              ? Icons.warning_amber_rounded
                              : Icons.dangerous_rounded,
                      color: _color,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(_verdict,
                        style: TextStyle(
                            color: _color,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(_detail,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: score / 100,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(_color),
                    minHeight: 7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _InfoTag(
                  icon: Icons.face_rounded,
                  label: 'Biométrie faciale',
                  color: _color),
              const SizedBox(height: 8),
              _InfoTag(
                  icon: Icons.credit_card_rounded,
                  label: 'CIN vérifié OCR',
                  color: AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// MEDIA + INFO ROW  (Documents & Biométrie · OCR)
// ═════════════════════════════════════════════════════════════════════════════
class _MediaAndInfoRow extends StatelessWidget {
  final DemandeDetail demande;
  const _MediaAndInfoRow({required this.demande});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DemandeViewModel>();
    final cinUrl = vm.getImageUrl(demande.ocr.photoCinPath);
    final liveUrl =
        vm.getImageUrl(demande.verificationIdentite.photoVisageLivePath);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
            title: 'Documents & Biométrie · OCR',
            icon: Icons.perm_media_outlined),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Colonne gauche : CIN full + 2 visages ────────────────────────
            Expanded(
              flex: 5,
              child: _ImageColumn(cinUrl: cinUrl, liveUrl: liveUrl),
            ),
            const SizedBox(width: 16),
            // ── Colonne droite : OCR + Identité + CIN ────────────────────────
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  _OcrCard(demande: demande),
                  const SizedBox(height: 16),
                  _IdentiteCard(demande: demande),
                  const SizedBox(height: 16),
                  _CinCard(demande: demande),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Image column: CIN full photo + visage CIN (cropped frontend) + visage live
// ─────────────────────────────────────────────────────────────────────────────
class _ImageColumn extends StatelessWidget {
  final String cinUrl;
  final String liveUrl;

  const _ImageColumn({required this.cinUrl, required this.liveUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header CIN ──────────────────────────────────────────────────────
          _CardHeader(
            icon: Icons.credit_card_rounded,
            iconColor: AppColors.primary,
            title: 'Carte d\'identité nationale (Recto)',
            subtitle: 'Photo originale du CIN',
          ),
          // ── Image CIN pleine largeur ─────────────────────────────────────
          GestureDetector(
            onTap: cinUrl.isNotEmpty
                ? () => _openFullscreenUrl(
                    context, cinUrl, 'Carte d\'identité nationale',
                    AppColors.primary)
                : null,
            child: Container(
              color: AppColors.surfaceElevated,
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              child: _NetworkImageContain(
                url: cinUrl,
                placeholderIcon: Icons.credit_card_rounded,
                placeholderColor: AppColors.primary,
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          // ── Row 2 visages ──────────────────────────────────────────────────
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Visage extrait CIN — crop frontend
                Expanded(
                  child: _FaceCell(
                    label: 'Visage extrait CIN',
                    sublabel: 'Détouré côté client',
                    icon: Icons.face_retouching_natural,
                    accentColor: AppColors.warning,
                    child: cinUrl.isNotEmpty
                        ? GestureDetector(
                            onTap: () => _openFullscreenUrl(
                                context,
                                cinUrl,
                                'Visage extrait CIN',
                                AppColors.warning),
                            child: _CinFaceCrop(imageUrl: cinUrl),
                          )
                        : _ImagePlaceholder(
                            icon: Icons.face_retouching_natural,
                            color: AppColors.warning),
                  ),
                ),
                const VerticalDivider(width: 1, color: AppColors.border),
                // Visage live
                Expanded(
                  child: _FaceCell(
                    label: 'Visage live (selfie)',
                    sublabel: 'Photo en temps réel',
                    icon: Icons.camera_front_rounded,
                    accentColor: AppColors.success,
                    child: liveUrl.isNotEmpty
                        ? GestureDetector(
                            onTap: () => _openFullscreenUrl(
                                context,
                                liveUrl,
                                'Visage live (selfie)',
                                AppColors.success),
                            child: _NetworkImageContain(
                              url: liveUrl,
                              placeholderIcon: Icons.camera_front_rounded,
                              placeholderColor: AppColors.success,
                            ),
                          )
                        : _ImagePlaceholder(
                            icon: Icons.camera_front_rounded,
                            color: AppColors.success),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Frontend face crop widget
// Zooms into the right portion of a Tunisian CIN where the face sits
// (≈60–96 % horizontal, 8–92 % vertical for landscape format)
// ─────────────────────────────────────────────────────────────────────────────
class _CinFaceCrop extends StatelessWidget {
  final String imageUrl;

  const _CinFaceCrop({required this.imageUrl});

  // Normalised crop box for standard Tunisian CIN (landscape):
  // Face is typically in the right ~35% of the card
  static const double _leftFraction = 0.63;
  static const double _topFraction = 0.06;
  static const double _widthFraction = 0.35; // 1 - 0.65 = 0.35
  static const double _heightFraction = 0.88;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final displayW = constraints.maxWidth;
      final displayH = constraints.maxHeight.isInfinite ? 180.0 : constraints.maxHeight;

      // We render the full image at the scale such that the crop region
      // fills the display box exactly.
      final scaleX = displayW / _widthFraction; // pixel width of full image
      final scaleY = displayH / _heightFraction;

      return ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: Transform.translate(
            offset: Offset(
              -_leftFraction * scaleX,
              -_topFraction * scaleY,
            ),
            child: SizedBox(
              width: scaleX,
              height: scaleY,
              child: Image.network(
                imageUrl,
                fit: BoxFit.fill,
                errorBuilder: (_, __, ___) => _ImagePlaceholder(
                  icon: Icons.face_retouching_natural,
                  color: AppColors.warning,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Face cell (header + content, used in the bottom row)
// ─────────────────────────────────────────────────────────────────────────────
class _FaceCell extends StatelessWidget {
  final String label;
  final String sublabel;
  final IconData icon;
  final Color accentColor;
  final Widget child;

  const _FaceCell({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: const BoxDecoration(
            color: AppColors.surfaceElevated,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 11, color: accentColor),
              const SizedBox(width: 5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: TextStyle(
                            color: accentColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                    Text(sublabel,
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 9)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: AppColors.surfaceElevated,
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            child: child,
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SITUATION ROW  (Adresse + Perso + Pro)
// ═════════════════════════════════════════════════════════════════════════════
class _SituationRow extends StatelessWidget {
  final DemandeDetail demande;
  const _SituationRow({required this.demande});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
            title: 'Situation & Adresse', icon: Icons.info_outline_rounded),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _AdresseCard(demande: demande)),
            const SizedBox(width: 16),
            Expanded(child: _SituationPersonnelleCard(demande: demande)),
            const SizedBox(width: 16),
            Expanded(child: _SituationProfessionnelleCard(demande: demande)),
          ],
        ),
      ],
    );
  }
}

// ─── Adresse ──────────────────────────────────────────────────────────────────
class _AdresseCard extends StatelessWidget {
  final DemandeDetail demande;
  const _AdresseCard({required this.demande});

  @override
  Widget build(BuildContext context) {
    final a = demande.adresse;
    return _InfoCard(
      title: 'Adresse',
      icon: Icons.location_on_outlined,
      child: Column(
        children: [
          _DetailRow(label: 'Adresse', value: a.adresse),
          _DetailRow(label: 'Gouvernorat', value: a.gouvernorat),
          _DetailRow(label: 'Code postal', value: a.codePostal),
          _DetailRow(label: 'Pays', value: a.paysNom, isLast: true),
        ],
      ),
    );
  }
}

// ─── Situation personnelle ────────────────────────────────────────────────────
class _SituationPersonnelleCard extends StatelessWidget {
  final DemandeDetail demande;
  const _SituationPersonnelleCard({required this.demande});

  @override
  Widget build(BuildContext context) {
    final sp = demande.situationPersonnelle;
    return _InfoCard(
      title: 'Situation personnelle',
      icon: Icons.people_outline_rounded,
      child: Column(
        children: [
          _DetailRow(label: 'Nationalité', value: sp.nationalite),
          _DetailRow(label: 'Statut civil', value: sp.statutCivil),
          _DetailRow(label: 'Résidence', value: sp.statutResidence),
          _DetailRow(
            label: 'Nb enfants',
            value: sp.nbEnfants.toString(),
            isLast: true,
          ),
        ],
      ),
    );
  }
}

// ─── Situation professionnelle ────────────────────────────────────────────────
class _SituationProfessionnelleCard extends StatelessWidget {
  final DemandeDetail demande;
  const _SituationProfessionnelleCard({required this.demande});

  @override
  Widget build(BuildContext context) {
    final pro = demande.situationProfessionnelle;
    return _InfoCard(
      title: 'Situation professionnelle',
      icon: Icons.work_outline_rounded,
      accentColor: AppColors.primary,
      child: Column(
        children: [
          _DetailRow(label: 'Catégorie', value: pro.categorieSocioPro),
          _DetailRow(label: 'Secteur', value: pro.secteurActivite),
          _DetailRow(label: 'Nature activité', value: pro.natureActivite),
          _DetailRow(
            label: 'Revenu mensuel',
            value: pro.revenu.isNotEmpty ? '${pro.revenu} TND' : '—',
            isLast: true,
            valueColor: AppColors.success,
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// IDENTITÉ CARD
// ═════════════════════════════════════════════════════════════════════════════
class _IdentiteCard extends StatelessWidget {
  final DemandeDetail demande;
  const _IdentiteCard({required this.demande});

  @override
  Widget build(BuildContext context) {
    final id = demande.identification;
    return _InfoCard(
      title: 'Informations personnelles',
      icon: Icons.person_outline_rounded,
      child: Column(
        children: [
          _DetailRow(
              label: 'Civilité',
              value: id.civilite.isEmpty ? '-' : id.civilite),
          _DetailRow(label: 'Nom', value: id.nom),
          _DetailRow(label: 'Prénom', value: id.prenom),
          _DetailRow(
              label: 'Date de naissance',
              value: id.dateNaissance.isEmpty ? '-' : id.dateNaissance),
          _DetailRow(label: 'Email', value: id.email, isEmail: true),
          _DetailRow(
              label: 'Téléphone', value: id.telephone, isLast: true),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// CIN CARD  (données vérification + OCR)
// ═════════════════════════════════════════════════════════════════════════════
class _CinCard extends StatelessWidget {
  final DemandeDetail demande;
  const _CinCard({required this.demande});

  @override
  Widget build(BuildContext context) {
    final id = demande.identification;
    final v = demande.verificationIdentite;
    final ocr = demande.ocr;
    return _InfoCard(
      title: 'Données CIN',
      icon: Icons.credit_card_outlined,
      child: Column(
        children: [
          _DetailRow(
            label: 'Numéro CIN',
            value: id.cin,
            isMonospace: true,
          ),
          _DetailRow(
            label: 'CIN OCR',
            value: ocr.numeroCin,
            isMonospace: true,
            valueColor: ocr.numeroCin == id.cin
                ? AppColors.success
                : AppColors.warning,
          ),
          _DetailRow(
              label: 'Date expiration',
              value: id.dateExpiration),
          _DetailRow(
            label: 'Client autre banque',
            value: v.estClientAutreBanque ? 'Oui' : 'Non',
            isLast: true,
            valueColor: v.estClientAutreBanque
                ? AppColors.warning
                : AppColors.success,
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// OCR CARD
// ═════════════════════════════════════════════════════════════════════════════
class _OcrCard extends StatelessWidget {
  final DemandeDetail demande;
  const _OcrCard({required this.demande});

  @override
  Widget build(BuildContext context) {
    final discrepances = demande.discrepancesOcr;
    return _InfoCard(
      title: 'Analyse OCR — Différences détectées',
      icon: Icons.compare_arrows_rounded,
      accentColor:
          discrepances.isEmpty ? AppColors.success : AppColors.warning,
      badge: discrepances.isEmpty ? null : '${discrepances.length}',
      child: discrepances.isEmpty
          ? _OcrAllMatch()
          : Column(
              children: discrepances
                  .map((d) => _OcrDiscrepancyItem(discrepancy: d))
                  .toList(),
            ),
    );
  }
}

class _OcrAllMatch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.success.withOpacity(0.2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_outline_rounded,
              color: AppColors.success, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Aucune différence détectée.\nToutes les données correspondent.',
              style: TextStyle(color: AppColors.success, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _OcrDiscrepancyItem extends StatelessWidget {
  final OcrDiscrepancy discrepancy;
  const _OcrDiscrepancyItem({required this.discrepancy});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.warning.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              discrepancy.champ.toUpperCase(),
              style: const TextStyle(
                  color: AppColors.warning,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _CompareCell(
                  label: 'Saisi par l\'utilisateur',
                  value: discrepancy.valeurUtilisateur,
                  color: AppColors.textSecondary,
                  bgColor: AppColors.surfaceElevated,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  children: [
                    const Icon(Icons.swap_horiz_rounded,
                        color: AppColors.warning, size: 18),
                    Container(
                        width: 1,
                        height: 12,
                        color: AppColors.warning.withOpacity(0.3)),
                  ],
                ),
              ),
              Expanded(
                child: _CompareCell(
                  label: 'Extrait par OCR',
                  value: discrepancy.valeurOcr,
                  color: AppColors.warning,
                  bgColor: AppColors.warning.withOpacity(0.06),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompareCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bgColor;

  const _CompareCell({
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: bgColor, borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// DECISION SECTION
// ═════════════════════════════════════════════════════════════════════════════
class _DecisionSection extends StatelessWidget {
  final DemandeDetail demande;
  const _DecisionSection({required this.demande});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DemandeViewModel>();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.gavel_rounded,
                    size: 14, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              const Text('Décision administrative',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Approuver ou rejeter cette demande de création de compte bancaire.',
            style:
                TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _BigActionButton(
                  label: 'Approuver la demande',
                  sublabel: 'Créer le compte bancaire',
                  icon: Icons.check_circle_outline_rounded,
                  color: AppColors.success,
                  loading: vm.actionLoading,
                  onPressed: () async {
                    final ok = await vm.approuverDemande(demande.id);
                    if (context.mounted) {
                      if (ok) {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✓ Demande approuvée avec succès'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                vm.errorMessage ?? 'Erreur approbation'),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _BigActionButton(
                  label: 'Rejeter la demande',
                  sublabel: 'Refuser la création du compte',
                  icon: Icons.cancel_outlined,
                  color: AppColors.danger,
                  loading: vm.actionLoading,
                  onPressed: () => _showRejectDialog(context, vm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context, DemandeViewModel vm) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.report_problem_outlined,
                color: AppColors.danger, size: 20),
            SizedBox(width: 8),
            Text('Motif de rejet',
                style: TextStyle(color: AppColors.textPrimary)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Veuillez préciser la raison du rejet pour notifier l\'utilisateur.',
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              maxLines: 4,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText:
                    'Ex: Documents illisibles, identité non vérifiable...',
                hintStyle: const TextStyle(
                    color: AppColors.textMuted, fontSize: 13),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: AppColors.danger),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.send_rounded, size: 14),
            label: const Text('Confirmer le rejet'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final motif = controller.text.trim();
              Navigator.pop(context);
              final ok = await vm.rejeterDemande(demande.id, motif);
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok
                        ? '✗ Demande rejetée'
                        : vm.errorMessage ?? 'Erreur rejet'),
                    backgroundColor:
                        ok ? AppColors.warning : AppColors.danger,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SHARED CARD + ROW WIDGETS
// ═════════════════════════════════════════════════════════════════════════════

class _CardHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _CardHeader({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.surfaceElevated,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 13, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Color accentColor;
  final String? badge;

  const _InfoCard({
    required this.title,
    required this.icon,
    required this.child,
    this.accentColor = AppColors.primary,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(16)),
              border:
                  Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 14, color: accentColor),
                ),
                const SizedBox(width: 10),
                Text(title,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(badge!,
                        style: const TextStyle(
                            color: AppColors.warning,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  final bool isEmail;
  final bool isMonospace;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isLast = false,
    this.isEmail = false,
    this.isMonospace = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 140,
                child: Text(label,
                    style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
              ),
              Expanded(
                child: Text(
                  value.isEmpty ? '—' : value,
                  style: TextStyle(
                    color: valueColor ?? AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    fontFamily: isMonospace ? 'monospace' : null,
                    letterSpacing: isMonospace ? 1.5 : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, color: AppColors.border.withOpacity(0.5)),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// IMAGE HELPERS
// ═════════════════════════════════════════════════════════════════════════════

/// Image.network with BoxFit.contain and built-in loader/error
class _NetworkImageContain extends StatelessWidget {
  final String url;
  final IconData placeholderIcon;
  final Color placeholderColor;

  const _NetworkImageContain({
    required this.url,
    required this.placeholderIcon,
    required this.placeholderColor,
  });

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return _ImagePlaceholder(
          icon: placeholderIcon, color: placeholderColor);
    }
    return Image.network(
      url,
      fit: BoxFit.contain,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return _LoadingPlaceholder(color: placeholderColor);
      },
      errorBuilder: (_, __, ___) =>
          _ImagePlaceholder(icon: placeholderIcon, color: placeholderColor),
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  final Color color;
  const _LoadingPlaceholder({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceElevated,
      child: Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _ImagePlaceholder({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceElevated,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 36, color: AppColors.textMuted),
          const SizedBox(height: 8),
          const Text('Image non disponible',
              style:
                  TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Fullscreen dialog with pan + zoom (network images)
void _openFullscreenUrl(
    BuildContext context, String url, String title, Color accentColor) {
  showDialog(
    context: context,
    barrierColor: Colors.black87,
    builder: (_) =>
        _FullscreenImageDialog(url: url, title: title, accentColor: accentColor),
  );
}

class _FullscreenImageDialog extends StatefulWidget {
  final String url;
  final String title;
  final Color accentColor;

  const _FullscreenImageDialog({
    required this.url,
    required this.title,
    required this.accentColor,
  });

  @override
  State<_FullscreenImageDialog> createState() =>
      _FullscreenImageDialogState();
}

class _FullscreenImageDialogState extends State<_FullscreenImageDialog> {
  double _scale = 1.0;
  Offset _offset = Offset.zero;
  Offset _startFocalPoint = Offset.zero;
  Offset _startOffset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: widget.accentColor.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(20)),
                border:
                    Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Icon(Icons.zoom_in_rounded,
                      color: widget.accentColor, size: 16),
                  const SizedBox(width: 8),
                  Text(widget.title,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  const Spacer(),
                  TextButton.icon(
                    icon: const Icon(Icons.fit_screen_rounded, size: 14),
                    label: const Text('Réinitialiser',
                        style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary),
                    onPressed: () => setState(() {
                      _scale = 1.0;
                      _offset = Offset.zero;
                    }),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.textMuted, size: 18),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Zoomable image
            Flexible(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20)),
                child: GestureDetector(
                  onScaleStart: (d) {
                    _startFocalPoint = d.focalPoint;
                    _startOffset = _offset;
                  },
                  onScaleUpdate: (d) {
                    setState(() {
                      _scale = (_scale * d.scale).clamp(0.5, 5.0);
                      _offset = _startOffset +
                          (d.focalPoint - _startFocalPoint);
                    });
                  },
                  child: Transform(
                    transform: Matrix4.identity()
                      ..translate(_offset.dx, _offset.dy)
                      ..scale(_scale),
                    alignment: Alignment.center,
                    child: Image.network(
                      widget.url,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Text('Image non disponible',
                            style: TextStyle(
                                color: AppColors.textSecondary)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SMALL WIDGETS
// ═════════════════════════════════════════════════════════════════════════════

class _InfoTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoTag(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _GlassButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _GlassButton({required this.child, required this.onTap});

  @override
  State<_GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<_GlassButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _hovered
                ? AppColors.surfaceElevated
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: _hovered ? AppColors.border : Colors.transparent),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _BigActionButton extends StatefulWidget {
  final String label;
  final String sublabel;
  final IconData icon;
  final Color color;
  final bool loading;
  final VoidCallback onPressed;

  const _BigActionButton({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.color,
    required this.loading,
    required this.onPressed,
  });

  @override
  State<_BigActionButton> createState() => _BigActionButtonState();
}

class _BigActionButtonState extends State<_BigActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.loading ? null : widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding:
              const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          decoration: BoxDecoration(
            color: _hovered
                ? widget.color.withOpacity(0.16)
                : widget.color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? widget.color.withOpacity(0.5)
                  : widget.color.withOpacity(0.25),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: widget.loading
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: widget.color),
                      )
                    : Icon(widget.icon, color: widget.color, size: 20),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.label,
                      style: TextStyle(
                          color: widget.color,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  Text(widget.sublabel,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}