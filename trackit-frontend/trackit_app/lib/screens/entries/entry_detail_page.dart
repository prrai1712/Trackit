import 'package:flutter/material.dart';
import '../../services/api_client.dart';
import '../../widgets/app_top_bar.dart';
import 'package:go_router/go_router.dart';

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

  Future<void> deleteEntry() async {
    final confirmed = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Entry?"),
        content: const Text("Are you sure you want to delete this entry?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete")),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final res = await ApiClient.delete("entry/${widget.entryId}/");

      if (res.data["success"] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text("Entry deleted")));

          // Go Home
          context.go("/home");
        }
      }
    } catch (e) {
      debugPrint("deleteEntry error: $e");
    }
  }

  Future<void> settleEntry() async {
    try {
      final res =
          await ApiClient.post("entry/settle/${widget.entryId}/", {});

      if (res.data["success"] == true) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Entry Settled")));
        loadEntry();
      }
    } catch (e) {
      debugPrint("settle error: $e");
    }
  }

  Future<void> updatePriority(int value) async {
    try {
      final res = await ApiClient.post(
        "entry/priority/${widget.entryId}/",
        {"priority": value},
      );

      if (res.data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Priority updated")),
        );
        loadEntry();
      }
    } catch (e) {
      debugPrint("priority update error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading || entry == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    int currentPriority = entry!["priority"] ?? 3;

    return Scaffold(
      appBar: AppTopBar(),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Friend: ${entry!["friend_name"]}",
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            Text("Amount: ₹ ${entry!["amount"]}",
                style: const TextStyle(fontSize: 18)),
            Text("Type: ${entry!["entry_type"]}",
                style: TextStyle(
                    fontSize: 16,
                    color: entry!["entry_type"] == "TAKE"
                        ? Colors.red
                        : Colors.green)),
            Text("Category: ${entry!["category"] ?? "-"}"),
            Text("Notes: ${entry!["notes"] ?? "-"}"),
            Text("Created: ${entry!["created_at"]}"),

            const SizedBox(height: 20),

            // PRIORITY DROPDOWN
            Row(
              children: [
                const Text("Priority:  ",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                DropdownButton<int>(
                  value: currentPriority,
                  items: List.generate(
                      6,
                      (p) => DropdownMenuItem(
                            value: p,
                            child: Text("P$p"),
                          )),
                  onChanged: (v) {
                    if (v != null) updatePriority(v);
                  },
                )
              ],
            ),

            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red),
                    onPressed: deleteEntry,
                    child: const Text("Delete"),
                  ),
                ),
                const SizedBox(width: 12),
                // SHOW "SETTLE" ONLY IF entry is NOT settled
                if (entry!["is_settled"] == false || entry!["is_settled"] == null)
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      onPressed: settleEntry,
                      child: const Text("Settle"),
                    ),
                  )
                else
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "Already Settled",
                        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                      ),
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
