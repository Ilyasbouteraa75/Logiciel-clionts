import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'extra.dart';
import 'faq.dart';
import 'main.dart';

class Alerts {
  static final list = ValueNotifier<List<(String, String)>>([]);

  static StreamSubscription listen(SharedPreferences store, String uid, bool shipper, void Function(String) show) {
    final listKey = 'alerts_$uid', seenKey = 'seen_$uid';
    list.value = [
      for (final x in jsonDecode(store.getString(listKey) ?? '[]') as List) (x[0] as String, x[1] as String)
    ];
    final requests = FirebaseFirestore.instance.collection('requests');
    final query = shipper ? requests.where('shipperId', isEqualTo: uid) : requests.where('offerers', arrayContains: uid);
    final old = Map<String, dynamic>.from(jsonDecode(store.getString(seenKey) ?? '{}') as Map);
    return query.snapshots().listen((s) {
      for (final d in s.docs) {
        final r = d.data(), p = old[d.id];
        old[d.id] = {for (final k in ['lastOffer', 'lastNeg', 'lastMsg', 'sos', 'status']) k: r[k]};
        if (p == null) continue;
        final found = <String>[];
        if (shipper && r['lastOffer']?['t'] != p['lastOffer']?['t']) {
          found.add('عرض جديد من ${r['lastOffer']?['name']}: ${r['lastOffer']?['price']} دج');
        }
        final neg = r['lastNeg'];
        if (neg?['t'] != p['lastNeg']?['t'] && neg?['by'] == (shipper ? 'carrier' : 'shipper')) found.add('${neg['txt']}');
        if (r['lastMsg']?['t'] != p['lastMsg']?['t'] && r['lastMsg']?['from'] != uid) found.add('رسالة جديدة');
        if (r['sos']?['t'] != p['sos']?['t'] && r['sos']?['uid'] != uid) found.add('🆘 نداء طوارئ من ${r['sos']?['by']}');
        if (r['status'] != p['status']) found.add('${r['from']} ← ${r['to']}: ${RequestCard.status[r['status']]}');
        for (final m in found) {
          list.value = [(d.id, m), ...list.value];
          show(m);
        }
      }
      store.setString(seenKey, jsonEncode(old));
      store.setString(listKey, jsonEncode([for (final (id, m) in list.value.take(50)) [id, m]]));
    }, onError: (_) {});
  }
}

class Notices extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> me;
  const Notices(this.uid, this.me, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: head('الإشعارات'),
        body: ValueListenableBuilder(
          valueListenable: Alerts.list,
          builder: (context, items, _) => items.isEmpty
              ? const Center(child: Text('لا توجد إشعارات'))
              : ListView(children: [
                  for (final n in items)
                    Card(child: ListTile(
                      leading: const Icon(Icons.notifications_active, color: bar),
                      title: Text(n.$2),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Detail(n.$1, uid, me))),
                    )),
                ]),
        ),
      );
}

class Assistant extends StatefulWidget {
  const Assistant({super.key});
  @override
  State<Assistant> createState() => _AssistantState();
}

class _AssistantState extends State<Assistant> {
  final text = TextEditingController();
  final chat = <(bool, String)>[(false, 'مرحبا، اسألني عن التطبيق.')];

  String clean(String s) => s.toLowerCase().replaceAll(RegExp('[أإآ]'), 'ا').replaceAll('ة', 'ه').replaceAll('ى', 'ي');

  void ask(String q) {
    if (q.trim().isEmpty) return;
    var best = 0;
    var answer = 'لم أفهم سؤالك. جرب صيغة أخرى أو راسل الدعم.';
    for (final (title, keys, a) in faq) {
      var score = clean(q) == clean(title) ? 1000 : 0;
      for (final k in keys) {
        if (k.split('+').every((w) => clean(q).contains(clean(w)))) score += k.length;
      }
      if (score > best) {
        best = score;
        answer = a;
      }
    }
    setState(() => chat.addAll([(true, q), (false, answer)]));
    text.clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: head('المساعد'),
        body: Column(children: [
          Expanded(
            child: ListView(reverse: true, padding: const EdgeInsets.all(12), children: [
              for (final (mine, m) in chat.reversed)
                Align(
                  alignment: mine ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                  child: Card(
                    color: mine ? const Color(0xFFDCE8FF) : Colors.white,
                    child: Padding(padding: const EdgeInsets.all(12), child: Text(m)),
                  ),
                ),
            ]),
          ),
          SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final f in faq.take(8))
                Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ActionChip(label: Text(f.$1), onPressed: () => ask(f.$1))),
            ]),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(controller: text, onSubmitted: ask, decoration: InputDecoration(
                  hintText: 'اكتب سؤالك', suffixIcon: IconButton(icon: const Icon(Icons.send), onPressed: () => ask(text.text)))),
            ),
          ),
        ]),
      );
}
