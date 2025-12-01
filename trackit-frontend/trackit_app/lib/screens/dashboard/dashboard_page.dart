import 'package:flutter/material.dart';
import '../../services/api_client.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool loading = true;
  Map<String, dynamic> dashboard = {};

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    final userId = ApiClient.currentUserId!;
    final resp = await ApiClient.get("dashboard/$userId/");

    if (resp.data?["success"] == true) {
      setState(() {
        dashboard = resp.data!["data"];
        loading = false;
      });
    } else {
      setState(() => loading = false);
    }
  }

  Widget metricCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(title,
                style: const TextStyle(fontSize: 18, color: Colors.white)),
            const SizedBox(height: 10),
            Text(value,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totals = dashboard["totals"] ?? {};
    final insights = dashboard["insights"] ?? {};
    final monthly = dashboard["monthly"] ?? [];
    final friends = dashboard["friends"] ?? {};

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // -------- SUMMARY CARDS --------
                  Row(
                    children: [
                      metricCard("Borrowed",
                          "₹ ${totals["total_borrowed"] ?? 0}", Colors.green),
                      const SizedBox(width: 10),
                      metricCard("Lent", "₹ ${totals["total_lent"] ?? 0}",
                          Colors.blue),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      metricCard("Total Entries",
                          "${totals["total_entries"] ?? 0}", Colors.orange),
                      const SizedBox(width: 10),
                      metricCard("Pending",
                          "${totals["unsettled_count"] ?? 0}", Colors.red),
                    ],
                  ),

                  const SizedBox(height: 25),
                  const Text("Insights",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  ListTile(
                    title: const Text("Avg Monthly Spend"),
                    trailing: Text("₹ ${insights["avg_monthly_spend"] ?? 0}"),
                  ),
                  ListTile(
                    title: const Text("Saving %"),
                    trailing: Text("${insights["saving_percentage"] ?? 0}%"),
                  ),
                  ListTile(
                    title: const Text("Top Friend To Pay First"),
                    trailing: Text("${insights["top_friend_to_pay_first"]}"),
                  ),

                  const SizedBox(height: 25),
                  const Text("Friends Overview",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  if (friends["you_owe"] != null &&
                      friends["you_owe"].isNotEmpty)
                    ...friends["you_owe"].map<Widget>((f) {
                      return Card(
                        child: ListTile(
                          title: Text("${f["friend"]}"),
                          subtitle: Text("Borrowed: ₹ ${f["borrowed"]}"),
                        ),
                      );
                    }).toList(),

                  if (friends["owes_you"] != null &&
                      friends["owes_you"].isNotEmpty)
                    ...friends["owes_you"].map<Widget>((f) {
                      return Card(
                        child: ListTile(
                          title: Text("${f["friend"]}"),
                          subtitle: Text("Lent: ₹ ${f["lent"]}"),
                        ),
                      );
                    }).toList(),

                  const SizedBox(height: 25),
                  const Text("Monthly Breakdown",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  Column(
                    children: monthly.map<Widget>((m) {
                      return ListTile(
                        title: Text(m["month"]),
                        trailing: Text("₹ ${m["amount"]}"),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
    );
  }
}
