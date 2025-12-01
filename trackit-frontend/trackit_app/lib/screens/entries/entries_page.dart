// lib/screens/entries/entries_page.dart

import 'package:flutter/material.dart';
import '../../services/api_client.dart';
import 'package:go_router/go_router.dart';

class EntriesPage extends StatefulWidget {
  final userId;

  const EntriesPage({super.key, required this.userId});

  @override
  State<EntriesPage> createState() => _EntriesPageState();
}

class _EntriesPageState extends State<EntriesPage> {
  final userId = ApiClient.currentUserId!;

  List entries = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadEntries();
  }

  Future<void> loadEntries() async {
    try {
      final resp = await ApiClient.get("entries/$userId/");

      final data = resp.data?["data"] ?? [];

      setState(() {
        entries = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Entries")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go("/add-entry/$userId"),
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : entries.isEmpty
              ? const Center(child: Text("No entries found"))
              : ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (_, i) {
                    final e = entries[i];
                    return Card(
                      child: ListTile(
                        title: Text(e["category"] ?? e["friend_name"] ?? "Unknown"),
                        subtitle: Text("₹ ${e["amount"]} • ${e["entry_type"]}"),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => context.go("/entry/${e["id"]}"),
                      ),
                    );
                  },
                ),
    );
  }
}
