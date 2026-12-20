import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/participation.dart';
import '../models/tontine.dart';
import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/membre_item_card.dart';
import '../widgets/roulette_tirage_dialog.dart';
import '../widgets/tontine/rythme_cotisations_section.dart';

class CreateTontineScreen extends StatefulWidget {
  const CreateTontineScreen({super.key});

  @override
  State<CreateTontineScreen> createState() => _CreateTontineScreenState();
}

class _CreateTontineScreenState extends State<CreateTontineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomTontineCtrl = TextEditingController();
  final _montantCtrl = TextEditingController();
  final _nomMembreCtrl = TextEditingController();
  final _telMembreCtrl = TextEditingController();

  String _frequenceCotisation = 'MENSUELLE';
  String _jourCotisation = 'Mardi';
  bool _tirageMensuel = false;
  bool _isManualMode = false; // false = Roulette, true = Manuel / Urgence
  List<Participation> _participations = [];

  int get _nombreSeancesParTour {
    if (_frequenceCotisation == 'HEBDOMADAIRE') {
      return _tirageMensuel ? 4 : 1;
    }
    if (_frequenceCotisation == 'QUINZAINE') {
      return _tirageMensuel ? 2 : 1;
    }
    return 1;
  }

  @override
  void dispose() {
    _nomTontineCtrl.dispose();
    _montantCtrl.dispose();
    _nomMembreCtrl.dispose();
    _telMembreCtrl.dispose();
    super.dispose();
  }

  void _recalculerOrdres() {
    for (int i = 0; i < _participations.length; i++) {
      _participations[i].ordrePassage = i + 1;
    }
  }

  void _ajouterMembre() {
    final nom = _nomMembreCtrl.text.trim();
    final tel = _telMembreCtrl.text.trim();
    if (nom.isEmpty || tel.isEmpty) return;

    setState(() {
      _participations.add(
        Participation(
          nomMembre: nom,
          telephoneMembre: tel,
          ordrePassage: _participations.length + 1,
        ),
      );
      _nomMembreCtrl.clear();
      _telMembreCtrl.clear();
    });
  }

  void _supprimerMembre(int index) {
    setState(() {
      _participations.removeAt(index);
      _recalculerOrdres();
    });
  }

  void _mettreEnUrgence(int index) {
    setState(() {
      final membreUrgent = _participations.removeAt(index);
      _participations.insert(0, membreUrgent);
      _recalculerOrdres();
    });
  }

  void _deplacerMembre(int oldIndex, int newIndex) {
    setState(() {
      final item = _participations.removeAt(oldIndex);
      _participations.insert(newIndex, item);
      _recalculerOrdres();
    });
  }

  Future<void> _ouvrirRoulette() async {
    if (_participations.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajoutez au moins 2 membres pour lancer la roulette.'),
          backgroundColor: AppColors.terreCuite,
        ),
      );
      return;
    }

    final resultat = await showDialog<List<Participation>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RouletteTirageDialog(participants: _participations),
    );

    if (resultat != null) {
      setState(() => _participations = resultat);
    }
  }

  Future<void> _enregistrerTontine() async {
    if (!_formKey.currentState!.validate()) return;
    if (_participations.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Une tontine doit compter au moins 2 membres.'),
          backgroundColor: AppColors.terreCuite,
        ),
      );
      return;
    }

    final provider = context.read<TontineProvider>();
    final utilisateurId = provider.utilisateurConnecte?.id;
    if (utilisateurId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session expirée. Veuillez vous reconnecter.'),
          backgroundColor: AppColors.terreCuite,
        ),
      );
      return;
    }

    final avecJour =
        _frequenceCotisation == 'HEBDOMADAIRE' ||
        _frequenceCotisation == 'QUINZAINE';
    final payload = {
      'nomTontine': _nomTontineCtrl.text.trim(),
      'montantCotisation': double.parse(_montantCtrl.text.trim()),
      'frequence': Tontine.frequenceLegacyPourCotisation(_frequenceCotisation),
      'frequenceCotisation': _frequenceCotisation,
      'jourCotisation': avecJour ? _jourCotisation : null,
      'nombreSeancesParTour': _nombreSeancesParTour,
      'utilisateurId': utilisateurId,
      'membres': _participations.map((p) => p.toJson()).toList(),
    };

    final ok = await provider.creerTontine(payload);
    if (ok && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tontine créée avec succès !'),
          backgroundColor: AppColors.tealTeranga,
        ),
      );
    } else if (mounted && provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage!),
          backgroundColor: AppColors.terreCuite,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final double montantUnitaire =
        double.tryParse(_montantCtrl.text.trim()) ?? 0;
    final double cagnotteEstimee =
        montantUnitaire * _nombreSeancesParTour * _participations.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nouvelle Tontine',
          style: TextStyle(
            fontSize: AppSizes.fontTitle,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          children: [
            TextFormField(
              controller: _nomTontineCtrl,
              decoration: InputDecoration(
                labelText: 'Nom de la tontine',
                hintText: 'Ex: Tontine Quartier Pikine',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                ),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nom obligatoire' : null,
            ),
            const SizedBox(height: AppSizes.paddingM),
            TextFormField(
              controller: _montantCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Montant par cotisation (FCFA)',
                hintText: 'Ex: 25000',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                ),
              ),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) return 'Montant invalide';
                return null;
              },
            ),
            const SizedBox(height: AppSizes.paddingM),
            RythmeCotisationsSection(
              frequenceCotisation: _frequenceCotisation,
              jourCotisation: _jourCotisation,
              tirageMensuel: _tirageMensuel,
              isDarkMode: provider.isDarkMode,
              montantCotisation: montantUnitaire,
              nombreMembres: _participations.length,
              onFrequenceChanged: (valeur) =>
                  setState(() => _frequenceCotisation = valeur),
              onJourChanged: (valeur) =>
                  setState(() => _jourCotisation = valeur),
              onTirageMensuelChanged: (valeur) =>
                  setState(() => _tirageMensuel = valeur),
            ),
            const SizedBox(height: AppSizes.paddingL),

            // Aperçu de la cagnotte
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              decoration: BoxDecoration(
                color: AppColors.tealProfond,
                borderRadius: BorderRadius.circular(AppSizes.radiusL),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Cagnotte par tour',
                    style: TextStyle(
                      color: AppColors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${TontineProvider.formatMontant(cagnotteEstimee)} FCFA',
                    style: const TextStyle(
                      color: AppColors.orSoleil,
                      fontSize: AppSizes.fontTitle,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.paddingXL),

            // Sélecteur du mode de passage : Roulette vs Ordre manuel / Urgence
            const Text(
              'Mode de passage des tours',
              style: TextStyle(
                fontSize: AppSizes.fontSubtitle,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSizes.paddingS),
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingXS),
              decoration: BoxDecoration(
                color: provider.isDarkMode
                    ? AppColors.darkCard
                    : AppColors.neutralBg,
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
              child: Row(
                children: [
                  _buildModeButton(
                    label: 'Roulette (Hasard)',
                    icon: LucideIcons.dice5,
                    selected: !_isManualMode,
                    isDarkMode: provider.isDarkMode,
                    onTap: () => setState(() => _isManualMode = false),
                  ),
                  _buildModeButton(
                    label: 'Manuel / Urgence',
                    icon: LucideIcons.triangleAlert,
                    selected: _isManualMode,
                    isDarkMode: provider.isDarkMode,
                    onTap: () => setState(() => _isManualMode = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.paddingL),

            // En-tête Membres + Bouton Roulette si mode Roulette actif
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Membres (${_participations.length})',
                  style: const TextStyle(
                    fontSize: AppSizes.fontSubtitle,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (!_isManualMode)
                  ElevatedButton.icon(
                    onPressed: _ouvrirRoulette,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orSoleilBg,
                      foregroundColor: AppColors.textDark,
                      elevation: 0,
                    ),
                    icon: const Icon(
                      LucideIcons.dice5,
                      color: AppColors.orSoleil,
                    ),
                    label: const Text(
                      'Lancer la roulette',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingS),

            // Champs d'ajout d'un membre
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nomMembreCtrl,
                    decoration: InputDecoration(
                      hintText: 'Nom complet',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingS),
                Expanded(
                  child: TextField(
                    controller: _telMembreCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: 'Téléphone',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingS),
                IconButton.filled(
                  onPressed: _ajouterMembre,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.tealTeranga,
                  ),
                  icon: const Icon(
                    LucideIcons.userPlus,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingM),

            ..._participations.asMap().entries.map((entry) {
              final int i = entry.key;
              return MembreItemCard(
                participation: entry.value,
                isManualMode: _isManualMode,
                canMoveUp: i > 0,
                canMoveDown: i < _participations.length - 1,
                onSetUrgence: () => _mettreEnUrgence(i),
                onMoveUp: () => _deplacerMembre(i, i - 1),
                onMoveDown: () => _deplacerMembre(i, i + 1),
                onDelete: () => _supprimerMembre(i),
              );
            }),
            const SizedBox(height: AppSizes.paddingXL),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom:
                      AppSizes.paddingM + MediaQuery.of(context).padding.bottom,
                ),
                child: SizedBox(
                  height: AppSizes.buttonHeight,
                  child: ElevatedButton(
                    onPressed: provider.isLoading ? null : _enregistrerTontine,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orSoleil,
                      foregroundColor: AppColors.textDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusL),
                      ),
                    ),
                    child: provider.isLoading
                        ? const CircularProgressIndicator(
                            color: AppColors.textDark,
                          )
                        : const Text(
                            'Créer et lancer la tontine',
                            style: TextStyle(
                              fontSize: AppSizes.fontSubtitle,
                              fontWeight: FontWeight.w800,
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

  Widget _buildModeButton({
    required String label,
    required IconData icon,
    required bool selected,
    required bool isDarkMode,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? (isDarkMode ? AppColors.tealTeranga : AppColors.white)
                : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: AppSizes.iconM,
                color: selected ? AppColors.orSoleil : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: AppSizes.fontSmall,
                  color: selected
                      ? (isDarkMode ? AppColors.white : AppColors.textDark)
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
