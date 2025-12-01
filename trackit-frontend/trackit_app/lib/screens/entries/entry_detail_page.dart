// lib/screens/entries/entry_detail_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';   // ← IMPORTANT
import '../../services/api_client.dart';

class EntryDetailPage extends StatefulWidget {
  final String entryId;
  const EntryDetailPage({super.key, required this.entryId});

  @override
  State<EntryDetailPage> createState() => _EntryDetailPageState();
}

class _EntryDetailPageState extends State<EntryDetailPage> {
  Map<String, dynamic>? entry;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadEntry();
  }

  // --------------------
  // LOAD ENTRY DETAILS
  // --------------------
  Future<void> loadEntry() async {
    setState(() => loading = true);

    try {
      final res = await ApiClient.get("entry/${widget.entryId}/");

      if (res.data["success"] == true) {
        setState(() => entry = res.data["data"]);
      }
    } catch (e) {
      debugPrint("Error loading entry: $e");
    }

    setState(() => loading = false);
  }

  // --------------------
  // DELETE ENTRY
  // --------------------
  Future<void> deleteEntry() async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Entry?"),
        content: const Text("Are you sure you want to delete this entry?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final res = await ApiClient.delete("entry/delete/${widget.entryId}/");

      if (res.data["success"] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Entry deleted")),
        );

        // 🚀 Redirect back to home page
        context.go("/home");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.data["message"] ?? "Delete failed")),
        );
      }
    } catch (e) {
      debugPrint("deleteEntry error: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Error deleting entry")));
    }
  }

  // --------------------
  // SETTLE ENTRY
  // --------------------
  Future<void> settleEntry() async {
    try {
      final res = await ApiClient.post(
        "entry/settle/${widget.entryId}/",
        {},
      );

      if (res.data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Entry Settled")),
        );

        loadEntry(); // refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to settle")),
        );
      }
    } catch (e) {
      debugPrint("settle error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading || entry == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Entry Detail")),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Friend: ${entry!["friend_name"]}",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text("Amount: ₹ ${entry!["amount"]}",
                style: const TextStyle(fontSize: 18)),
            Text("Type: ${entry!["entry_type"]}",
                style: TextStyle(
                  fontSize: 16,
                  color: entry!["entry_type"] == "TAKE"
                      ? Colors.red
                      : Colors.green,
                )),
            Text("Category: ${entry!["category"] ?? "-"}"),
            Text("Notes: ${entry!["notes"] ?? "-"}"),
            Text("Created: ${entry!["created_at"]}"),
            const SizedBox(height: 30),

            // BUTTONS
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: deleteEntry,
                    child: const Text("Delete"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: settleEntry,
                    child: const Text("Settle"),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
