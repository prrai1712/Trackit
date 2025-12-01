// lib/screens/home/home_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/api_client.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final userId = ApiClient.currentUserId!;
  double totalIn = 0.0;   // GIVE (they owe you)
  double totalOut = 0.0;  // TAKE (you owe them)
  double netBalance = 0.0;
  int totalEntriesCount = 0;

  String mostFreqFriend = "-";
  String mostUsedCategory = "-";

  List<Map<String, dynamic>> entries = [];
  bool loading = true;
  bool adding = false;

  // Filters
  String filterType = "All";
  String filterStatus = "All";
  String sortOrder = "None"; // asc, desc

  // Entry form controllers
  final TextEditingController friendController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  String entryType = "TAKE";

  @override
  void initState() {
    super.initState();
    loadAll();
  }

  Future<void> loadAll() async {
    setState(() => loading = true);
    await Future.wait([fetchDashboard(), fetchEntries()]);
    setState(() => loading = false);
  }

  // ============================
  // DASHBOARD API
  // ============================
  Future<void> fetchDashboard() async {
    try {
      final res = await ApiClient.get("dashboard/$userId/");

      if (res.data["success"] == true) {
        final data = res.data["data"];
        final totals = data["totals"];

        double totalTake = (totals["total_borrowed"] ?? 0).toDouble();
        double totalGive = (totals["total_lent"] ?? 0).toDouble();

        setState(() {
          totalOut = totalTake; // TAKE
          totalIn = totalGive;  // GIVE
          netBalance = totalIn - totalOut;
        });

        final friends = data["friends"];
        if (friends["you_owe"] != null && friends["you_owe"].isNotEmpty) {
          mostFreqFriend = friends["you_owe"][0]["friend"];
        }

        final lastEntries = data["last_entries"];
        if (lastEntries != null && lastEntries.isNotEmpty) {
          mostUsedCategory =
              lastEntries[0]["category"] ?? lastEntries[0]["title"] ?? "-";
        }
      }
    } catch (e) {
      debugPrint("fetchDashboard error: $e");
    }
  }

  // ============================
  // ENTRIES API
  // ============================
  Future<void> fetchEntries() async {
    try {
      final res = await ApiClient.get("entries/$userId/");

      if (res.data["success"] == true) {
        final List data = res.data["data"];

        final parsed = data.map<Map<String, dynamic>>((e) {
          return {
            "id": e["id"],
            "title": e["friend_name"],
            "amount": (e["amount"] ?? 0).toDouble(),
            "entry_type": e["entry_type"] ?? "TAKE",
            "is_settled": e["is_settled"] ?? false,
            "created_at": e["created_at"] ?? "",
          };
        }).toList();

        setState(() => entries = parsed);
      }
    } catch (e) {
      debugPrint("fetchEntries error: $e");
    }
  }

  // ============================
  // FILTER + SORT LOGIC
  // ============================
  List<Map<String, dynamic>> getFilteredEntries() {
    List<Map<String, dynamic>> result = [...entries];

    // Filter by Type
    if (filterType != "All") {
      result = result.where((e) => e["entry_type"] == filterType).toList();
    }

    // Filter by Status
    if (filterStatus != "All") {
      result = result.where((e) {
        final settled = e["is_settled"] ?? false;
        return filterStatus == "SETTLED" ? settled : !settled;
      }).toList();
    }

    // Sorting
    if (sortOrder == "asc") {
      result.sort((a, b) => a["amount"].compareTo(b["amount"]));
    } else if (sortOrder == "desc") {
      result.sort((a, b) => b["amount"].compareTo(a["amount"]));
    }

    return result;
  }

  // ============================
  // ADD ENTRY API
  // ============================
  Future<void> addEntry() async {
    final friend = friendController.text.trim();
    final amountText = amountController.text.trim();
    final category = categoryController.text.trim();
    final notes = notesController.text.trim();

    final amount = double.tryParse(amountText) ?? 0;

    if (friend.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter valid name and amount")));
      return;
    }

    setState(() => adding = true);

    final payload = {
      "user_id": userId,
      "friend_name": friend,
      "amount": amount,
      "entry_type": entryType,
      "category": category,
      "notes": notes,
    };

    try {
      final res =
          await ApiClient.post("entry/create/$userId/", payload);

      if (res.data["success"] == true) {
        await loadAll();
        friendController.clear();
        amountController.clear();
        categoryController.clear();
        notesController.clear();

        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Entry added")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res.data["message"] ?? "Failed")));
      }
    } catch (e) {
      debugPrint("addEntry error: $e");
    }

    setState(() => adding = false);
  }

  Widget summaryCard(String title, Widget child, {Color? color}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        child
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = getFilteredEntries();

    return Scaffold(
      appBar: AppBar(
        title: const Text("TrackIt"),
        actions: [
          TextButton(
            onPressed: netBalance < 0
                ? () => context.go("/repayment/")
                : null,
            child: Text(
              "Repayment Plan",
              style: TextStyle(
                color: netBalance < 0 ? Colors.white : Colors.white54,
              ),
            ),
          ),
          TextButton(
            onPressed: () => context.go("/dashboard/"),
            child: const Text("Dashboard",
                style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () {
              ApiClient.clearToken();
              context.go("/login");
            },
            child:
                const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),

      // MAIN BODY
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ============================
                  // FILTERS SECTION
                  // ============================
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Filters",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            // Friend filter
                            Expanded(
                              child: TextField(
                                decoration: const InputDecoration(
                                    hintText: "Filter by friend"),
                                onChanged: (v) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Entry Type filter
                            DropdownButton<String>(
                              value: filterType,
                              items: const [
                                DropdownMenuItem(
                                    value: "All", child: Text("All Types")),
                                DropdownMenuItem(
                                    value: "TAKE", child: Text("TAKE")),
                                DropdownMenuItem(
                                    value: "GIVE", child: Text("GIVE")),
                              ],
                              onChanged: (v) =>
                                  setState(() => filterType = v!),
                            ),
                            const SizedBox(width: 12),

                            // Status filter
                            DropdownButton<String>(
                              value: filterStatus,
                              items: const [
                                DropdownMenuItem(
                                    value: "All", child: Text("All Status")),
                                DropdownMenuItem(
                                    value: "UNSETTLED",
                                    child: Text("Unsettled")),
                                DropdownMenuItem(
                                    value: "SETTLED",
                                    child: Text("Settled")),
                              ],
                              onChanged: (v) =>
                                  setState(() => filterStatus = v!),
                            ),
                            const SizedBox(width: 12),

                            // Sorting button
                            IconButton(
                              icon: Icon(
                                sortOrder == "asc"
                                    ? Icons.arrow_upward
                                    : sortOrder == "desc"
                                        ? Icons.arrow_downward
                                        : Icons.sort,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (sortOrder == "None")
                                    sortOrder = "asc";
                                  else if (sortOrder == "asc")
                                    sortOrder = "desc";
                                  else
                                    sortOrder = "None";
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ============================
                  // ADD ENTRY SECTION
                  // ============================
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Add New Entry",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                  controller: friendController,
                                  decoration: const InputDecoration(
                                      hintText: "Friend Name")),
                            ),
                            const SizedBox(width: 12),

                            SizedBox(
                              width: 120,
                              child: TextField(
                                controller: amountController,
                                decoration:
                                    const InputDecoration(hintText: "Amount"),
                              ),
                            ),
                            const SizedBox(width: 12),

                            DropdownButton<String>(
                              value: entryType,
                              items: const [
                                DropdownMenuItem(
                                    value: "TAKE", child: Text("TAKE")),
                                DropdownMenuItem(
                                    value: "GIVE", child: Text("GIVE")),
                              ],
                              onChanged: (v) =>
                                  setState(() => entryType = v!),
                            ),
                            const SizedBox(width: 12),

                            Expanded(
                              child: TextField(
                                  controller: categoryController,
                                  decoration: const InputDecoration(
                                      hintText: "Category")),
                            ),
                            const SizedBox(width: 12),

                            ElevatedButton(
                              onPressed: adding ? null : addEntry,
                              child: adding
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2))
                                  : const Text("Add"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ============================
                  // SUMMARY CARDS
                  // ============================
                  Row(children: [
                    Expanded(
                      child: summaryCard(
                        "Total Take (You Owe)",
                        Text(
                          "₹ ${totalOut.toStringAsFixed(0)}",
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.red),
                        ),
                        color: Colors.red.withOpacity(0.2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: summaryCard(
                        "Total Give (They Owe You)",
                        Text(
                          "₹ ${totalIn.toStringAsFixed(0)}",
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.green),
                        ),
                        color: Colors.green.withOpacity(0.2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: summaryCard(
                        "Net Balance",
                        Text(
                          "₹ ${netBalance.toStringAsFixed(0)}",
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color:
                                  netBalance >= 0 ? Colors.green : Colors.red),
                        ),
                        color: (netBalance >= 0
                                ? Colors.green
                                : Colors.red)
                            .withOpacity(0.2),
                      ),
                    ),
                  ]),

                  const SizedBox(height: 18),

                  // ============================
                  // ENTRIES LIST
                  // ============================
                  const Text("All Entries",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),

                  filtered.isEmpty
                      ? const Center(child: Text("No entries"))
                      : ListView.separated(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final e = filtered[i];
                            return Card(
                              child: ListTile(
                                title: Row(
                                  children: [
                                    Text(e["title"], style: const TextStyle(fontSize: 16)),
                                    const SizedBox(width: 8),

                                    // STATUS BADGE
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: e["is_settled"] == true ? Colors.green : Colors.red,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        e["is_settled"] == true ? "SETTLED" : "UNSETTLED",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Text("₹ ${e["amount"].toStringAsFixed(0)} • ${e["entry_type"]}"),
                                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                                onTap: () => context.go("/entry/${e["id"]}"),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }
}
