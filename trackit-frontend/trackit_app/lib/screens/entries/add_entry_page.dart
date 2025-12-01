// lib/screens/entries/add_entry_page.dart

import 'package:flutter/material.dart';
import '../../services/api_client.dart';
import 'package:go_router/go_router.dart';



class AddEntryPage extends StatefulWidget {
  final userId;

  const AddEntryPage({super.key, required this.userId});

  @override
  State<AddEntryPage> createState() => _AddEntryPageState();
}

class _AddEntryPageState extends State<AddEntryPage> {
  final friendCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final categoryCtrl = TextEditingController();
  final userId = ApiClient.currentUserId!;

  String entryType = "TAKE";

  bool loading = false;

  Future<void> save() async {
    if (friendCtrl.text.isEmpty || amountCtrl.text.isEmpty) return;

    setState(() => loading = true);
    final payload = {
      "user_id": int.parse(widget.userId),
      "friend_name": friendCtrl.text,
      "amount": double.tryParse(amountCtrl.text) ?? 0,
      "entry_type": entryType,
      "category": categoryCtrl.text,
    };

    final resp = await ApiClient.post("entry/create/$userId/", payload);

    if (resp.data?["success"] == true) {
      context.go("/entries/$userId");
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Failed to add entry")));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Entry")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: friendCtrl, decoration: const InputDecoration(labelText: "Friend Name")),
          TextField(controller: amountCtrl, decoration: const InputDecoration(labelText: "Amount")),
          TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: "Category")),
          DropdownButton<String>(
            value: entryType,
            items: const [
              DropdownMenuItem(value: "TAKE", child: Text("TAKE")),
              DropdownMenuItem(value: "GIVE", child: Text("GIVE")),
            ],
            onChanged: (v) => setState(() => entryType = v!),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: loading ? null : save,
            child: loading ? const CircularProgressIndicator() : const Text("Save"),
          )
        ]),
      ),
    );
  }
}
