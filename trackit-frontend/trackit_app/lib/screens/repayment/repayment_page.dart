// lib/screens/repayment/repayment_page.dart
import 'package:flutter/material.dart';
import '../../services/api_client.dart';
import '../../widgets/app_top_bar.dart';

class RepaymentPage extends StatefulWidget {
  const RepaymentPage({super.key});

  @override
  State<RepaymentPage> createState() => _RepaymentPageState();
}

class _RepaymentPageState extends State<RepaymentPage> {
  final userId = ApiClient.currentUserId!;

  bool loading = true;
  bool generating = false;

  // Debt friends list
  List<Map<String, dynamic>> debts = [];

  // Priorities map: { "Amit": 5 }
  Map<String, int> priorities = {};

  // Input controllers
  final TextEditingController salaryCtrl = TextEditingController();
  final TextEditingController rentCtrl = TextEditingController();
  final TextEditingController expensesCtrl = TextEditingController();
  final TextEditingController essentialsCtrl = TextEditingController();

  // Repayment plan result
  Map<String, dynamic>? planResult;

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  // Load both debts + saved profile inputs
  Future<void> loadInitialData() async {
    setState(() => loading = true);

    await fetchSavedSettings();
    await fetchDebts();

    setState(() => loading = false);
  }

  // Load saved salary/rent/etc
  Future<void> fetchSavedSettings() async {
    try {
      final res = await ApiClient.get("repayment/settings/");
      if (res.data["success"] == true) {
        final data = res.data["data"];

        salaryCtrl.text = data["salary"].toString();
        rentCtrl.text = data["rent"].toString();
        expensesCtrl.text = data["expenses"].toString();
        essentialsCtrl.text = data["essentials"].toString();
      }
    } catch (e) {
      debugPrint("fetchSavedSettings error: $e");
    }
  }

  // Load unsettled TAKE debts
  Future<void> fetchDebts() async {
    try {
      final res = await ApiClient.get("entries/$userId/");

      if (res.data["success"] == true) {
        final List list = res.data["data"] ?? [];

        debts = list
            .where((e) =>
                e["entry_type"] == "TAKE" &&
                (e["is_settled"] == false || e["is_settled"] == null))
            .map<Map<String, dynamic>>((e) {
          return {
            "friend_name": e["friend_name"] ?? "Unknown",
            "amount": (e["amount"] ?? 0).toDouble(),
          };
        }).toList();

        // Default priority = 3
        for (var d in debts) {
          priorities[d["friend_name"]] = 3;
        }
      }
    } catch (e) {
      debugPrint("fetchDebts error: $e");
    }
  }

  Future<void> generatePlan() async {
    final salary = double.tryParse(salaryCtrl.text.trim()) ?? 0;
    final rent = double.tryParse(rentCtrl.text.trim()) ?? 0;
    final expenses = double.tryParse(expensesCtrl.text.trim()) ?? 0;
    final essentials = double.tryParse(essentialsCtrl.text.trim()) ?? 0;

    if (salary <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid salary.")),
      );
      return;
    }

    setState(() {
      generating = true;
      planResult = null;
    });

    final payload = {
      "salary": salary,
      "rent": rent,
      "expenses": expenses,
      "essentials": essentials,
      "priorities": priorities, // very important
    };

    try {
      final res = await ApiClient.post("repayment/plan/", payload);

      if (res.data["success"] == true) {
        setState(() => planResult = res.data["data"]);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.data["message"] ?? "Plan failed")),
        );
      }
    } catch (e) {
      debugPrint("generatePlan error: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Error generating plan")));
    }

    setState(() => generating = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Your Debts (TAKE entries)",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  debts.isEmpty
                      ? const Text("No unsettled TAKE debts found.")
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: debts.length,
                          itemBuilder: (_, i) {
                            final d = debts[i];
                            return Card(
                              child: ListTile(
                                title: Text(d["friend_name"]),
                                subtitle: Text("₹${d["amount"]}"),
                                trailing: DropdownButton<int>(
                                  value: priorities[d["friend_name"]],
                                  items: List.generate(
                                    6,
                                    (p) => DropdownMenuItem(
                                      value: p,
                                      child: Text("P$p"),
                                    ),
                                  ),
                                  onChanged: (v) {
                                    setState(() => priorities[d["friend_name"]] = v ?? 3);
                                  },
                                ),
                              ),
                            );
                          },
                        ),

                  const SizedBox(height: 24),

                  const Text("Your Monthly Details",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  const SizedBox(height: 12),
                  inputBox("Salary (₹)", salaryCtrl),
                  const SizedBox(height: 12),
                  inputBox("Rent (₹)", rentCtrl),
                  const SizedBox(height: 12),
                  inputBox("Expenses (₹)", expensesCtrl),
                  const SizedBox(height: 12),
                  inputBox("Essentials (₹)", essentialsCtrl),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: generating ? null : generatePlan,
                    child: generating
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Generate Repayment Plan"),
                  ),

                  const SizedBox(height: 24),

                  if (planResult != null) buildResult(),
                ],
              ),
            ),
    );
  }

  Widget inputBox(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, border: OutlineInputBorder()),
    );
  }

  Widget buildResult() {
    final res = planResult!;
    final plan = res["plan"] as List;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Leftover: ₹${res["monthly_leftover"]}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

        Text("Months Required: ${res["months_required"]}",
            style: const TextStyle(fontSize: 16)),
        Text("Total Debt: ₹${res["total_debt"]}",
            style: const TextStyle(fontSize: 16)),

        const SizedBox(height: 20),
        const Text("Repayment Schedule",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: plan.length,
          itemBuilder: (_, i) {
            final month = plan[i];
            return Card(
              child: ExpansionTile(
                title: Text(month["month"]),
                children: [
                  for (var p in month["payments"])
                    ListTile(
                      title: Text(p["friend"]),
                      trailing: Text("₹${p["amount"]}"),
                    )
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
