import 'package:flutter/material.dart';
import '../../services/api_client.dart';

class RepaymentPage extends StatefulWidget {
  const RepaymentPage({super.key});

  @override
  State<RepaymentPage> createState() => _RepaymentPageState();
}

class _RepaymentPageState extends State<RepaymentPage> {
  final userId = ApiClient.currentUserId!;

  bool loading = true;
  bool generating = false;

  // Debt friends from backend
  List<Map<String, dynamic>> debts = [];

  // Priorities to send to backend: { "Rahul": 5 }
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
    fetchDebts();
  }

  Future<void> fetchDebts() async {
    setState(() => loading = true);

    try {
      final res = await ApiClient.get("entries/$userId/");

      if (res.data["success"] == true) {
        final List data = res.data["data"] ?? [];

        // Filter only TAKE and unsettled debts
        debts = data
            .where((e) =>
                e["entry_type"] == "TAKE" &&
                (e["is_settled"] == false || e["is_settled"] == null))
            .map<Map<String, dynamic>>((e) {
          return {
            "friend_name": e["friend_name"] ?? "Unknown",
            "amount": (e["amount"] ?? 0).toDouble(),
          };
        }).toList();

        // initialize default priority = 3
        for (var d in debts) {
          priorities[d["friend_name"]] = 3;
        }
      }
    } catch (e) {
      debugPrint("fetchDebts error: $e");
    }

    setState(() => loading = false);
  }

  Future<void> generatePlan() async {
    final salary = double.tryParse(salaryCtrl.text.trim()) ?? 0;
    final rent = double.tryParse(rentCtrl.text.trim()) ?? 0;
    final expenses = double.tryParse(expensesCtrl.text.trim()) ?? 0;
    final essentials = double.tryParse(essentialsCtrl.text.trim()) ?? 0;

    if (salary <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid salary")),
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
      "priorities": priorities, // MATCHES DJANGO CONTROLLER
    };

    try {
      final res = await ApiClient.post("repayment/plan/", payload);

      if (res.data["success"] == true || res.statusCode == 200) {
        setState(() => planResult = res.data["data"]);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.data["message"] ?? "Failed")),
        );
      }
    } catch (e) {
      debugPrint("Repayment generate error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error generating plan")),
      );
    }

    setState(() => generating = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Repayment Plan"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Your Debts (TAKE entries)",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  // If no debts
                  debts.isEmpty
                      ? const Text("No debts found to generate repayment plan.")
                      : ListView.builder(
                          itemCount: debts.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (_, i) {
                            final d = debts[i];
                            final friend = d["friend_name"];
                            final amount = d["amount"];

                            return Card(
                              child: ListTile(
                                title: Text("$friend"),
                                subtitle: Text("Amount: ₹$amount"),
                                trailing: DropdownButton<int>(
                                  value: priorities[friend] ?? 3,
                                  items: List.generate(
                                    6,
                                    (p) => DropdownMenuItem(
                                      value: p,
                                      child: Text("P$p"),
                                    ),
                                  ),
                                  onChanged: (v) {
                                    setState(() {
                                      priorities[friend] = v ?? 3;
                                    });
                                  },
                                ),
                              ),
                            );
                          },
                        ),

                  const SizedBox(height: 24),

                  const Text("Your Monthly Inputs",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  TextField(
                    controller: salaryCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: "Salary (₹)", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: rentCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: "Rent (₹)", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: expensesCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: "Other Expenses (₹)",
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: essentialsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: "Essentials (₹)",
                        border: OutlineInputBorder()),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: generating ? null : generatePlan,
                    child: generating
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text("Generate Repayment Plan"),
                  ),

                  const SizedBox(height: 24),

                  // Show Result
                  if (planResult != null) repaymentResultWidget(),
                ],
              ),
            ),
    );
  }

  Widget repaymentResultWidget() {
    final res = planResult!;
    final plan = res["plan"] as List;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Leftover: ₹${res["monthly_leftover"]}",
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold)),
        Text("Months Required: ${res["months_required"]}",
            style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        Text("Total Debt: ₹${res["total_debt"]}",
            style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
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
