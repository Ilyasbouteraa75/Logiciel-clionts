import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

const support = ['LaNxcT9yc2TvbEihVlBi1knbUOm2', 'xh6QnLO5kOcMwXZ5DlwUbGvhqBA2', 'TEohoMS0jOUwzECc9ASqod5Weiw2'];
final db = FirebaseFirestore.instance;
const bar = Color(0xFF0B3A9E);

AppBar head(String t) => AppBar(title: Text(t), backgroundColor: bar, foregroundColor: Colors.white);
void say(BuildContext c, String m) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
Widget picture(dynamic data) {
  final s = '${data ?? ''}';
  if (!s.startsWith('data:image/')) return const SizedBox();
  return Padding(padding: const EdgeInsets.all(8), child: Image.memory(base64Decode(s.split(',').last), height: 200));
}

class Verify extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> me;
  const Verify(this.uid, this.me, {super.key});
  @override
  State<Verify> createState() => _VerifyState();
}

class _VerifyState extends State<Verify> {
  late final doc = db.collection('verif').doc(widget.uid).snapshots();
  String? first, second;
  bool busy = false;

  Future<void> pick(void Function(String) set) async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1000, imageQuality: 60);
    if (f == null) return;
    final b = await f.readAsBytes();
    if (mounted) setState(() => set('data:image/jpeg;base64,${base64Encode(b)}'));
  }

  Future<void> run(Future<void> Function() job) async {
    setState(() => busy = true);
    try {
      await job();
      if (mounted) say(context, 'تم الإرسال');
    } on FirebaseException catch (e) {
      if (mounted) say(context, 'تعذر: ${e.code}');
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.me['role'] != 'shipper';
    return Scaffold(
      appBar: head('توثيق الحساب'),
      body: StreamBuilder(
        stream: doc,
        builder: (context, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final v = s.data!.data();
          if (v != null && v['status'] != 'rejected') {
            return ListView(padding: const EdgeInsets.all(16), children: [
              Card(child: ListTile(title: Text(v['status'] == 'approved' ? 'حسابك موثق' : 'وثائقك قيد المراجعة'))),
              picture(v['img1']),
              picture(v['img2']),
            ]);
          }
          return ListView(padding: const EdgeInsets.all(16), children: [
            if (v != null) Card(child: ListTile(title: const Text('تم رفض الوثائق'), subtitle: Text('${v['note']}'))),
            OutlinedButton(onPressed: () => pick((x) => first = x), child: Text(car ? 'رخصة السياقة' : 'السجل التجاري')),
            picture(first),
            if (car) OutlinedButton(onPressed: () => pick((x) => second = x), child: const Text('البطاقة الرمادية')),
            picture(second),
            FilledButton(
              onPressed: busy || first == null || (car && second == null)
                  ? null
                  : () => run(() => db.collection('verif').doc(widget.uid).set({
                        'name': widget.me['name'], 'kind': car ? 'carrier' : 'merchant', 'img1': first,
                        'img2': second ?? '', 'status': 'pending', 'note': '', 't': DateTime.now().millisecondsSinceEpoch,
                      })),
              child: const Text('إرسال للمراجعة'),
            ),
            if (!car)
              TextButton(
                onPressed: busy ? null : () => run(() => db.collection('users').doc(widget.uid).update({'kind': 'individual'})),
                child: const Text('أنا فرد، لا أحتاج إلى سجل تجاري'),
              ),
          ]);
        },
      ),
    );
  }
}

class Support extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> me;
  const Support(this.uid, this.me, {super.key});
  @override
  State<Support> createState() => _SupportState();
}

class _SupportState extends State<Support> {
  late final staff = support.contains(widget.uid);
  late final tickets = (staff
          ? db.collection('tickets').where('status', isEqualTo: 'جديدة')
          : db.collection('tickets').where('uid', isEqualTo: widget.uid))
      .snapshots();
  final text = TextEditingController();

  Future<void> save(Future<Object?> Function() job) async {
    try {
      await job();
      text.clear();
    } on FirebaseException catch (e) {
      if (mounted) say(context, 'تعذر: ${e.code}');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: head(staff ? 'الشكاوى الواردة' : 'الدعم'),
        body: Column(children: [
          Expanded(
            child: StreamBuilder(
              stream: tickets,
              builder: (context, s) {
                final list = (s.data?.docs.toList() ?? [])..sort((a, b) => (a['t'] as num).compareTo(b['t'] as num));
                return ListView(padding: const EdgeInsets.all(12), children: [
                  if (staff) const Text('اكتب الرد في الأسفل ثم اضغط على الرسالة لإرساله'),
                  for (final d in list)
                    Card(
                      child: ListTile(
                        title: Text('${d['text']}'),
                        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          if (staff) UserInfo('${d['uid']}', '${d['name']}', key: ValueKey(d.id)),
                          Text('${d.data()['type'] ?? ''} · ${day(d.data()['t']) ?? ''} · ${d['status']}'),
                          if (d.data()['reply'] != null) Text('رد الدعم: ${d['reply']}'),
                        ]),
                        onTap: !staff || text.text.trim().isEmpty
                            ? null
                            : () => save(() async {
                                  await d.reference.update({'reply': text.text.trim(), 'status': 'تم الرد', 'by': widget.uid});
                                  return null;
                                }),
                      ),
                    ),
                ]);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              Expanded(child: TextField(controller: text, onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(hintText: staff ? 'الرد' : 'اكتب رسالتك'))),
              if (!staff)
                IconButton(
                  icon: const Icon(Icons.send, color: bar),
                  onPressed: () {
                    final m = text.text.trim();
                    if (m.isEmpty) return;
                    save(() => db.collection('tickets').add({
                          'uid': widget.uid, 'name': widget.me['name'], 'role': widget.me['role'], 'type': 'مشكلة فنية',
                          'text': m, 'status': 'جديدة', 't': DateTime.now().millisecondsSinceEpoch,
                        }));
                  },
                ),
            ]),
          ),
        ]),
      );
}

String? day(dynamic t) {
  if (t is! num) return null;
  final d = DateTime.fromMillisecondsSinceEpoch(t.toInt());
  return '${d.day}/${d.month}/${d.year}';
}

Widget line(String label, dynamic v) => v == null || '$v'.isEmpty
    ? const SizedBox()
    : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$label: ', style: const TextStyle(color: Colors.black54)),
          Expanded(child: SelectableText('$v', style: const TextStyle(fontWeight: FontWeight.w700))),
        ]));

class UserInfo extends StatefulWidget {
  final String id, name;
  const UserInfo(this.id, this.name, {super.key});
  @override
  State<UserInfo> createState() => _UserInfoState();
}

class _UserInfoState extends State<UserInfo> {
  late final user = db.collection('users').doc(widget.id).get();

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: user,
        builder: (context, s) {
          final u = s.data?.data();
          return Column(children: [
            line('الاسم', widget.name),
            line('الصفة', u == null ? null : u['role'] == 'shipper' ? 'صاحب بضاعة' : 'ناقل'),
            line('الهاتف', u?['phone']),
            line('الشاحنة', u?['truck']),
            if (s.hasError) const Text('لا توجد صلاحية لقراءة بيانات الحساب'),
          ]);
        },
      );
}

class Review extends StatelessWidget {
  final String uid;
  const Review(this.uid, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: head('مراجعة الوثائق'),
        body: StreamBuilder(
          stream: db.collection('verif').where('status', isEqualTo: 'pending').snapshots(),
          builder: (context, s) {
            final list = s.data?.docs ?? [];
            if (list.isEmpty) return const Center(child: Text('لا توجد وثائق'));
            return ListView(children: [
              for (final d in list)
                Card(child: Column(children: [
                  UserInfo(d.id, '${d['name']}'),
                  line('نوع الحساب', d.data()['kind'] == 'carrier' ? 'ناقل' : 'تاجر'),
                  line('تاريخ الإرسال', day(d.data()['t'])),
                  Text(d.data()['kind'] == 'carrier' ? 'رخصة السياقة' : 'السجل التجاري'),
                  picture(d['img1']),
                  if (d.data()['kind'] == 'carrier') const Text('البطاقة الرمادية'),
                  picture(d['img2']),
                  OverflowBar(children: [
                    FilledButton(onPressed: () => d.reference.update({'status': 'approved', 'note': '', 'by': uid}), child: const Text('قبول')),
                    TextButton(onPressed: () => d.reference.update({'status': 'rejected', 'note': 'الوثيقة غير واضحة أو غير صحيحة', 'by': uid}), child: const Text('رفض')),
                  ]),
                ])),
            ]);
          },
        ),
      );
}
