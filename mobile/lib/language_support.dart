import 'package:flutter/material.dart';

class NexusLanguage {
  static final ValueNotifier<Locale> locale = ValueNotifier(const Locale('en'));
  static const supported = <String, String>{
    'en': 'English',
    'rw': 'Kinyarwanda',
    'fr': 'Français',
    'sw': 'Kiswahili',
  };

  static String text(BuildContext context, String key) {
    final code = Localizations.localeOf(context).languageCode;
    return _strings[code]?[key] ?? _strings['en']![key] ?? key;
  }
}

const Map<String, Map<String, String>> _strings = {
  'en': {
    'home':'Home','chat':'Chat','tools':'Tools','plugins':'Plugins','profile':'Profile',
    'language':'App language','choose_language':'Choose your language',
    'account':'YOUR ACCOUNT','signed_in':'Signed-in session',
    'legal':'Copyright · Privacy · Disclaimer','sign_out':'Sign out',
    'language_saved':'Language preference updated',
  },
  'rw': {
    'home':'Ahabanza','chat':'Ikiganiro','tools':'Ibikoresho','plugins':'Porogaramu zunganira','profile':'Umwirondoro',
    'language':'Ururimi rwa porogaramu','choose_language':'Hitamo ururimi',
    'account':'KONTI YAWE','signed_in':'Winjiye muri konti',
    'legal':'Uburenganzira · Ibanga · Inshingano','sign_out':'Sohoka',
    'language_saved':'Ururimi rwahinduwe',
  },
  'fr': {
    'home':'Accueil','chat':'Discussion','tools':'Outils','plugins':'Extensions','profile':'Profil',
    'language':'Langue de l’application','choose_language':'Choisir votre langue',
    'account':'VOTRE COMPTE','signed_in':'Session ouverte',
    'legal':'Droits d’auteur · Confidentialité · Avertissement','sign_out':'Déconnexion',
    'language_saved':'Préférence linguistique mise à jour',
  },
  'sw': {
    'home':'Nyumbani','chat':'Mazungumzo','tools':'Zana','plugins':'Programu-jalizi','profile':'Wasifu',
    'language':'Lugha ya programu','choose_language':'Chagua lugha yako',
    'account':'AKAUNTI YAKO','signed_in':'Umeingia',
    'legal':'Hakimiliki · Faragha · Kanusho','sign_out':'Ondoka',
    'language_saved':'Chaguo la lugha limesasishwa',
  },
};

class NexusLanguagePicker extends StatelessWidget {
  const NexusLanguagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return Card(
      color: const Color(0xFF111827),
      child: ListTile(
        leading: const Icon(Icons.translate, color: Color(0xFF38BDF8)),
        title: Text(NexusLanguage.text(context, 'language')),
        subtitle: Text(NexusLanguage.supported[code] ?? 'English'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final selected = await showDialog<String>(
            context: context,
            builder: (dialogContext) => SimpleDialog(
              title: Text(NexusLanguage.text(context, 'choose_language')),
              children: NexusLanguage.supported.entries.map((entry) =>
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(dialogContext, entry.key),
                  child: Row(children: [
                    if (entry.key == code) const Icon(Icons.check, color: Color(0xFF38BDF8)),
                    if (entry.key == code) const SizedBox(width: 8),
                    Text(entry.value),
                  ]),
                ),
              ).toList(),
            ),
          );
          if (selected != null) {
            NexusLanguage.locale.value = Locale(selected);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(NexusLanguage.text(context, 'language_saved'))),
              );
            }
          }
        },
      ),
    );
  }
}
