import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'journey.dart';
import 'main.dart';
import 'l10n/app_localizations.dart';

const _s = <String, List<String>>{
  'home': ['الرئيسية', 'Home', 'Accueil'],
  'health': ['صحتك', 'Health', 'Santé'],
  'awards': ['إنجازاتي', 'Awards', 'Succès'],
  'stats': ['إحصائيات', 'Stats', 'Stats'],
  'saved': ['المال الموفر (تقدير)', 'Money saved (estimate)', 'Argent économisé (estimation)'],
  'avoided': ['استهلاك تجنبته', 'Avoided', 'Évité'],
  'next': ['الإنجاز القادم', 'Next award', 'Prochain succès'],
  'crave': ['أشعر برغبة في العودة', 'I have a craving', "J'ai une envie"],
  'relapse': ['استعملت التبغ مجدداً', 'I used tobacco again', "J'ai reconsommé"],
  'support': ['حدث واحد لا يمحو تقدمك. إنجازاتك محفوظة، واصل الآن.', 'One event does not erase your progress. Your awards stay. Carry on now.', 'Un écart n’efface pas vos progrès. Vos succès restent. Reprenez maintenant.'],
  'in': ['تنفس ببطء: شهيق', 'Breathe in slowly', 'Inspirez lentement'],
  'out': ['زفير ببطء', 'Breathe out slowly', 'Expirez lentement'],
  'tips': ['اشرب الماء، غيّر المكان، امش قليلاً، وأخّر القرار بضع دقائق.', 'Drink water, move elsewhere, take a short walk, delay a few minutes.', 'Buvez de l’eau, changez de lieu, marchez, attendez quelques minutes.'],
  'level': ['شدة الرغبة', 'Craving intensity', 'Intensité'],
  'passed': ['مرت الرغبة', 'It passed', 'C’est passé'],
  'trigger': ['السبب', 'Trigger', 'Déclencheur'],
  'which': ['أي منتج؟', 'Which product?', 'Quel produit ?'],
  'stress': ['توتر', 'Stress', 'Stress'],
  'coffee': ['القهوة', 'Coffee', 'Café'],
  'meal': ['بعد الأكل', 'After meals', 'Après le repas'],
  'bored': ['ملل', 'Boredom', 'Ennui'],
  'work': ['العمل', 'Work', 'Travail'],
  'social': ['الأصدقاء', 'Social', 'Entourage'],
  'days': ['يوم', 'days', 'jours'],
  'dzd': ['دج', 'DZD', 'DZD'],
  'total': ['مدة الرحلة', 'Journey length', 'Durée du parcours'],
  'best': ['أطول فترة امتناع', 'Longest streak', 'Plus longue série'],
  'count': ['عدد الانتكاسات', 'Relapses', 'Écarts'],
  'cravings': ['الرغبات المسجلة', 'Cravings logged', 'Envies notées'],
  'top': ['أكثر سبب', 'Top trigger', 'Déclencheur principal'],
  'delete': ['حذف كل بياناتي', 'Delete all my data', 'Supprimer mes données'],
  'yes': ['تأكيد', 'Confirm', 'Confirmer'],
  'source': ['المصدر: منظمة الصحة العالمية، للسجائر فقط. متوسطات عامة وليست تشخيصاً.', 'Source: WHO, cigarettes only. General averages, not a diagnosis.', 'Source : OMS, cigarettes seulement. Moyennes, pas un diagnostic.'],
  'nodata': ['لا نعرض جدولاً زمنياً لهذا المنتج قبل التحقق من مصادر خاصة به. التوقف عنه مفيد، واستشر طبيباً أو طبيب أسنان عند أي قرحة في الفم.', 'No timeline for this product until specific sources are checked. Stopping helps; see a doctor or dentist about any mouth sore.', 'Pas de chronologie pour ce produit sans sources spécifiques. Arrêter est bénéfique ; consultez pour toute lésion dans la bouche.'],
};

/// WHO timeline, hours since last cigarette.
const _health = <(int, List<String>)>[
  (0, ['بعد 20 دقيقة: ينخفض النبض وضغط الدم', '20 minutes: heart rate and blood pressure drop', '20 minutes : le pouls et la tension baissent']),
  (12, ['بعد 12 ساعة: يعود أول أكسيد الكربون في الدم إلى الطبيعي', '12 hours: blood carbon monoxide returns to normal', '12 heures : le monoxyde de carbone redevient normal']),
  (336, ['2 إلى 12 أسبوعاً: تتحسن الدورة الدموية ووظيفة الرئة', '2–12 weeks: circulation and lung function improve', '2 à 12 semaines : meilleure circulation et fonction pulmonaire']),
  (730, ['1 إلى 9 أشهر: يقل السعال وضيق التنفس', '1–9 months: less coughing and breathlessness', '1 à 9 mois : moins de toux et d’essoufflement']),
  (8760, ['سنة: خطر مرض القلب التاجي نحو نصف خطر المدخن', '1 year: heart disease risk about half a smoker’s', '1 an : risque cardiaque environ moitié de celui d’un fumeur']),
  (43800, ['5 إلى 15 سنة: ينخفض خطر الجلطة الدماغية إلى مستوى غير المدخن', '5–15 years: stroke risk falls to a non-smoker’s', '5 à 15 ans : risque d’AVC comme un non-fumeur']),
  (87600, ['10 سنوات: خطر سرطان الرئة نحو نصف خطر المدخن', '10 years: lung cancer risk about half a smoker’s', '10 ans : risque de cancer du poumon réduit de moitié environ']),
  (131400, ['15 سنة: خطر القلب مثل غير المدخن', '15 years: heart disease risk like a non-smoker’s', '15 ans : risque cardiaque d’un non-fumeur']),
];

String tr(BuildContext c, String k) =>
    _s[k]![['ar', 'en', 'fr'].indexOf(Localizations.localeOf(c).languageCode)];

const triggers = ['stress', 'coffee', 'meal', 'bored', 'work', 'social'];
const dayGoals = [1, 3, 7, 14, 30, 40, 60, 90, 180, 365, 730, 1095, 1825];
const moneyGoals = [500, 1000, 5000, 10000, 50000];

BoxDecoration panel([Color c = slate]) => BoxDecoration(
    color: c,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: Colors.white10));

Widget card(String title, String value, [IconData icon = Icons.insights, Color color = mint]) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: panel(),
    child: Row(children: [
      CircleAvatar(
          radius: 24,
          backgroundColor: color.withAlpha(40),
          child: Icon(icon, color: color)),
      const SizedBox(width: 14),
      Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white70)),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      ])),
    ]));

class Home extends StatefulWidget {
  const Home(this.p, this.prefs, this.setLang, this.reload, {super.key});
  final Map<String, dynamic> p;
  final SharedPreferences prefs;
  final void Function(String) setLang;
  final VoidCallback reload;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Timer? timer;
  int tab = 0;
  Map<String, dynamic> get p => widget.p;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void add(String list, Map<String, dynamic> item) {
    item['at'] = DateTime.now().toUtc().toIso8601String();
    p[list] = [...(p[list] as List? ?? []), item];
    widget.prefs.setString('profile', jsonEncode(p));
    setState(() {});
  }

  bool moneyEarned(int g) =>
      amount(p, 'spend', DateTime.now()) >= g || (p['earned'] as List? ?? []).contains(g);

  Future<String?> pick(String title, Map<String, String> options) => showDialog<String>(
      context: context,
      builder: (c) => SimpleDialog(title: Text(title), children: [
            for (final e in options.entries)
              SimpleDialogOption(onPressed: () => Navigator.pop(c, e.key), child: Text(e.value)),
          ]));

  Future<void> relapse() async {
    final t = AppLocalizations.of(context)!;
    final product = await pick(tr(context, 'which'),
        {for (final id in (p['products'] as Map).keys) '$id': typeName(t, '$id')});
    if (product == null || !mounted) return;
    final trigger = await pick(tr(context, 'trigger'), {for (final k in triggers) k: tr(context, k)});
    if (trigger == null || !mounted) return;
    // Keep money awards already earned.
    p['earned'] = [for (final g in moneyGoals) if (moneyEarned(g)) g];
    add('relapses', {'product': product, 'trigger': trigger});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(context, 'support'))));
  }

  List<Widget> homeTab(AppLocalizations t, DateTime now) {
    final d = elapsed(streakStart(p, now), now);
    final a = d.abs();
    String two(int n) => '$n'.padLeft(2, '0');
    final next = dayGoals.where((g) => g > longestDays(p, now));
    final goal = next.isEmpty ? dayGoals.last : next.first;
    return [
      Container(
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF16806A), slate])),
        child: Column(children: [
          const CircleAvatar(radius: 40, backgroundImage: AssetImage('assets/icon.png')),
          const SizedBox(height: 12),
          Text(d.isNegative ? t.startsIn : t.elapsed, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 16),
          SizedBox(
            width: 210,
            height: 210,
            child: Stack(fit: StackFit.expand, children: [
              CircularProgressIndicator(
                  value: d.isNegative ? 0 : (a.inSeconds / (goal * 86400)).clamp(0.0, 1.0).toDouble(),
                  strokeWidth: 14,
                  strokeCap: StrokeCap.round,
                  color: mint,
                  backgroundColor: Colors.white12),
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('${a.inDays}', style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold, height: 1.1)),
                Text(t.days),
                Text('${two(a.inHours % 24)}:${two(a.inMinutes % 60)}:${two(a.inSeconds % 60)}',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 22, color: mint)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          Text('${tr(context, 'next')}: $goal ${tr(context, 'days')}'),
        ]),
      ),
      card(tr(context, 'saved'), '${amount(p, 'spend', now).floor()} ${tr(context, 'dzd')}',
          Icons.savings, Colors.amber),
      for (final e in (p['products'] as Map).entries)
        if ((double.tryParse('${e.value['qty'] ?? ''}') ?? 0) > 0)
          card('${tr(context, 'avoided')}: ${typeName(t, '${e.key}')}',
              '${(double.parse('${e.value['qty']}') * cleanDays(p, '${e.key}', now)).floor()} ${e.value['unit'] ?? ''}', Icons.smoke_free, Colors.lightBlueAccent),
      const SizedBox(height: 12),
      FilledButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Craving(add))),
          child: Text(tr(context, 'crave'))),
      if (!elapsed(DateTime.parse(p['start'] as String), now).isNegative)
        TextButton(onPressed: relapse, child: Text(tr(context, 'relapse'))),
    ];
  }

  List<Widget> healthTab(AppLocalizations t, DateTime now) {
    final products = p['products'] as Map;
    final minutes = elapsed(streakStart(p, now), now).inMinutes;
    final i = ['ar', 'en', 'fr'].indexOf(Localizations.localeOf(context).languageCode);
    return [
      if (products.containsKey('cigarettes')) ...[
        for (final (hours, text) in _health)
          ListTile(
              leading: Icon(minutes >= (hours == 0 ? 20 : hours * 60) ? Icons.check_circle : Icons.schedule, color: mint),
              title: Text(text[i])),
        Text(tr(context, 'source')),
        const SelectableText('https://www.who.int/news-room/q-a-detail/health-benefits-of-smoking-cessation'),
      ],
      for (final id in products.keys)
        if (id != 'cigarettes') card(typeName(t, '$id'), ''),
      if (products.keys.any((k) => k != 'cigarettes')) Text(tr(context, 'nodata')),
    ];
  }

  List<Widget> awardsTab(DateTime now) {
    final best = longestDays(p, now);
    Widget award(String title, bool got, double progress) => ListTile(
        leading: Icon(got ? Icons.emoji_events : Icons.lock, color: got ? Colors.amber : Colors.grey),
        title: Text(title),
        subtitle: got ? null : LinearProgressIndicator(value: progress.clamp(0.0, 1.0).toDouble()));
    return [
      for (final g in dayGoals) award('$g ${tr(context, 'days')}', best >= g, best / g),
      for (final g in moneyGoals)
        award('$g ${tr(context, 'dzd')}', moneyEarned(g), amount(p, 'spend', now) / g),
    ];
  }

  List<Widget> statsTab(DateTime now) {
    final all = [...(p['relapses'] as List? ?? []), ...(p['cravings'] as List? ?? [])];
    final counts = <String, int>{};
    for (final e in all) {
      counts['${e['trigger']}'] = (counts['${e['trigger']}'] ?? 0) + 1;
    }
    final top = counts.entries.toList()..sort((a, b) => b.value - a.value);
    final total = elapsed(DateTime.parse(p['start'] as String), now).inDays;
    return [
      card(tr(context, 'total'), '${total < 0 ? 0 : total} ${tr(context, 'days')}', Icons.route, mint),
      card(tr(context, 'best'), '${longestDays(p, now)} ${tr(context, 'days')}', Icons.local_fire_department, Colors.orangeAccent),
      card(tr(context, 'count'), '${(p['relapses'] as List? ?? []).length}', Icons.replay, Colors.pinkAccent),
      card(tr(context, 'cravings'), '${(p['cravings'] as List? ?? []).length}', Icons.air, Colors.lightBlueAccent),
      if (top.isNotEmpty) card(tr(context, 'top'), tr(context, top.first.key)),
      TextButton(
          onPressed: () async {
            final ok = await pick(tr(context, 'delete'), {'y': tr(context, 'yes')});
            if (ok == null) return;
            await widget.prefs.remove('profile');
            widget.reload();
          },
          child: Text(tr(context, 'delete'))),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final now = DateTime.now().toUtc();
    return Scaffold(
      appBar: AppBar(title: Text(t.appTitle), actions: [SettingsButton(widget.setLang)]),
      body: ListView(
          key: ValueKey(tab),
          padding: const EdgeInsets.all(16),
          children: switch (tab) {
            0 => homeTab(t, now),
            1 => healthTab(t, now),
            2 => awardsTab(now),
            _ => statsTab(now),
          }),
      bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home), label: tr(context, 'home')),
            NavigationDestination(icon: const Icon(Icons.favorite), label: tr(context, 'health')),
            NavigationDestination(icon: const Icon(Icons.emoji_events), label: tr(context, 'awards')),
            NavigationDestination(icon: const Icon(Icons.bar_chart), label: tr(context, 'stats')),
          ]),
    );
  }
}

class Craving extends StatefulWidget {
  const Craving(this.add, {super.key});
  final void Function(String, Map<String, dynamic>) add;
  @override
  State<Craving> createState() => _CravingState();
}

class _CravingState extends State<Craving> {
  Timer? timer;
  int seconds = 0;
  double level = 5;
  String trigger = 'stress';

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => seconds++));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final breatheIn = seconds % 10 < 4;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SizedBox(
            height: 180,
            child: Center(
                child: AnimatedContainer(
                    duration: Duration(seconds: breatheIn ? 4 : 6),
                    width: breatheIn ? 170 : 70,
                    height: breatheIn ? 170 : 70,
                    decoration: const BoxDecoration(color: mint, shape: BoxShape.circle)))),
        Text(tr(context, breatheIn ? 'in' : 'out'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 16),
        Text(tr(context, 'tips'), textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Text('${tr(context, 'level')}: ${level.round()}'),
        Slider(value: level, min: 1, max: 10, divisions: 9, onChanged: (v) => setState(() => level = v)),
        Wrap(spacing: 8, children: [
          for (final k in triggers)
            ChoiceChip(label: Text(tr(context, k)), selected: trigger == k, onSelected: (_) => setState(() => trigger = k)),
        ]),
        const SizedBox(height: 24),
        FilledButton(
            onPressed: () {
              widget.add('cravings', {'level': level.round(), 'trigger': trigger, 'passed': true});
              Navigator.pop(context);
            },
            child: Text(tr(context, 'passed'))),
      ]),
    );
  }
}
