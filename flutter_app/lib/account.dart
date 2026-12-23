import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'extra.dart';

class Account extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> me;
  const Account(this.uid, this.me, {super.key});
  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  late final name = TextEditingController(text: '${widget.me['name'] ?? ''}');
  late final phone = TextEditingController(text: '${widget.me['phone'] ?? ''}');
  late final truck = TextEditingController(text: '${widget.me['truck'] ?? ''}');

  Future<void> save() async {
    final data = {'name': name.text.trim(), 'phone': phone.text.trim(), 'truck': truck.text.trim()};
    if (data['name']!.isEmpty) return say(context, 'اكتب اسمك');
    try {
      await FirebaseFirestore.instance.collection('users').doc(widget.uid).update(data);
      widget.me.addAll(data);
      if (mounted) say(context, 'تم الحفظ');
    } on FirebaseException catch (e) {
      if (mounted) say(context, 'تعذر: ${e.code}');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: head('حسابي'),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const CircleAvatar(radius: 44, child: Icon(Icons.person, size: 48)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(FirebaseAuth.instance.currentUser?.email ?? '', textAlign: TextAlign.center),
          ),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
          const SizedBox(height: 12),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
          const SizedBox(height: 12),
          if (widget.me['role'] != 'shipper')
            TextField(controller: truck, decoration: const InputDecoration(labelText: 'نوع الشاحنة')),
          const SizedBox(height: 16),
          FilledButton(onPressed: save, child: const Text('حفظ')),
        ]),
      );
}
