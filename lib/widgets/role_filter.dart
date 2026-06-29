import 'package:flutter/material.dart';

// Filtro orizzontale dei ruoli.
// Non decide lui quali giocatori mostrare: comunica la scelta alla Home.
class RoleFilter extends StatelessWidget {
  const RoleFilter({
    super.key,
    required this.selectedRole,
    required this.onRoleSelected,
  });

  // Ruoli classici Fantacalcio.
  static const allRoles = <String>['TUTTI', 'P', 'D', 'C', 'A'];

  // Ruolo attivo, usato per evidenziare il chip selezionato.
  final String selectedRole;

  // Callback chiamata quando l'utente tocca un ruolo.
  final ValueChanged<String> onRoleSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        // map trasforma ogni stringa ruolo in un ChoiceChip.
        children: allRoles.map((role) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(role),
              selected: selectedRole == role,
              onSelected: (_) => onRoleSelected(role),
            ),
          );
        }).toList(),
      ),
    );
  }
}
