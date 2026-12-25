import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features.dart';
import 'l10n/app_localizations.dart';

const navy = Color(0xFF101C2C), mint = Color(0xFF66D6BD);
const slate = Color(0xFF24364A), soft = Color(0xFFF1F4F7);
const types = ['cigarettes', 'shamma', 'hookah', 'vape', 'other'];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(App(await SharedPreferences.getInstance()));
}

String typeName(AppLocalizations t, String id) => switch (id) {
      'cigarettes' => t.cigarettes,
      'shamma' => t.shamma,
      'hookah' => t.hookah,
      'vape' => t.vape,
      _ => t.other,
    };

class App extends StatefulWidget {
  const App(this.prefs, {super.key});
  final SharedPreferences prefs;
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  void setLang(String code) {
    widget.prefs.setString('lang', code);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.prefs.getString('lang');
    final saved = widget.prefs.getString('profile');
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (c) => AppLocalizations.of(c)!.appTitle,
      locale: lang == null ? null : Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Arabic first: used when the phone language is not supported.
      supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
      theme: ThemeData(
        fontFamily: 'Tajawal',
        colorScheme: ColorScheme.fromSeed(
                seedColor: mint, brightness: Brightness.dark)
            .copyWith(primary: mint, onPrimary: navy, surface: navy, onSurface: soft),
        scaffoldBackgroundColor: navy,
        appBarTheme: const AppBarTheme(backgroundColor: navy, centerTitle: true, scrolledUnderElevation: 0),
        filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(58),
                textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)))),
        inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: slate,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
        navigationBarTheme: const NavigationBarThemeData(backgroundColor: slate),
      ),
      home: saved == null
          ? Onboarding(widget.prefs, setLang, () => setState(() {}))
          : Home(jsonDecode(saved) as Map<String, dynamic>, widget.prefs, setLang, () => setState(() {})),
    );
  }
}

class SettingsButton extends StatelessWidget {
  const SettingsButton(this.setLang, {super.key});
  final void Function(String) setLang;
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return IconButton(
      icon: const Icon(Icons.settings),
      tooltip: t.settings,
      onPressed: () => showModalBottomSheet(
        context: context,
        builder: (c) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(title: Text(t.language)),
            for (final e in {'ar': 'العربية', 'en': 'English', 'fr': 'Français'}.entries)
              ListTile(
                title: Text(e.value),
                trailing: Localizations.localeOf(context).languageCode == e.key
                    ? const Icon(Icons.check, color: mint)
                    : null,
                onTap: () {
                  Navigator.pop(c);
                  setLang(e.key);
                },
              ),
          ]),
        ),
      ),
    );
  }
}

class Onboarding extends StatefulWidget {
  const Onboarding(this.prefs, this.setLang, this.done, {super.key});
  final SharedPreferences prefs;
  final void Function(String) setLang;
  final VoidCallback done;
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final products = <String, Map<String, String>>{};
  final form = GlobalKey<FormState>();
  DateTime? later;

  Widget field(String id, String key, String label, {bool number = true, bool required = false}) =>
      Padding(padding: const EdgeInsets.only(bottom: 10), child: TextFormField(
        key: ValueKey('$id.$key'),
        initialValue: products[id]![key],
        keyboardType: number ? TextInputType.number : TextInputType.text,
        textAlign: TextAlign.start,
        decoration: InputDecoration(labelText: label),
        validator: (v) {
          if (!number) return null;
          if ((v ?? '').isEmpty) return required ? label : null;
          final n = num.tryParse(v!);
          return n == null || n < 0 ? label : null;
        },
        onChanged: (v) => products[id]![key] = v,
      ));

  Future<void> pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
        context: context,
        initialDate: now.add(const Duration(days: 1)),
        firstDate: now.add(const Duration(days: 1)),
        lastDate: now.add(const Duration(days: 365)));
    if (d != null) setState(() => later = d);
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    await widget.prefs.setString('profile', jsonEncode({
      'start': (later ?? DateTime.now()).toUtc().toIso8601String(),
      'products': products,
    }));
    widget.done();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(actions: [SettingsButton(widget.setLang)]),
      body: Form(
        key: form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Image.asset('assets/cover.jpg', height: 240),
            const SizedBox(height: 16),
            Text(t.choose, style: Theme.of(context).textTheme.titleLarge),
            for (final id in types) ...[
              CheckboxListTile(
                title: Text(typeName(t, id)),
                value: products.containsKey(id),
                onChanged: (on) => setState(() =>
                    on! ? products[id] = {} : products.remove(id)),
              ),
              if (products.containsKey(id)) ...[
                field(id, 'years', t.years),
                field(id, 'months', t.months),
                field(id, 'qty', t.qty),
                field(id, 'unit', t.unit, number: false),
                field(id, 'spend', t.spend, required: true),
              ],
            ],
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: pickDate,
              child: Text(later == null
                  ? t.startLater
                  : MaterialLocalizations.of(context).formatMediumDate(later!)),
            ),
            if (later != null)
              TextButton(onPressed: () => setState(() => later = null), child: Text(t.startNow)),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: products.isEmpty ? null : save,
              child: Text(t.confirm),
            ),
          ]),
        ),
      ),
    );
  }
}

