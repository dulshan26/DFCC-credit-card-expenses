import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for iOS / Android
  await Hive.initFlutter();
  await Hive.openBox('expensesBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DfccExpenseTracker(),
    );
  }
}

class DfccExpenseTracker extends StatefulWidget {
  const DfccExpenseTracker({super.key});

  @override
  State<DfccExpenseTracker> createState() => _DfccExpenseTrackerState();
}

class _DfccExpenseTrackerState extends State<DfccExpenseTracker> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  final Box expensesBox = Hive.box('expensesBox');

  // 🔹 GET SAVED EXPENSES
  List<Map<String, dynamic>> get expenses {
    return expensesBox.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // 🔹 TOTAL AMOUNT
  double get totalAmount {
    double total = 0;
    for (var item in expenses) {
      total += item['amount'];
    }
    return total;
  }

  // 🔹 DATE PICKER
  Future<void> pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      dateController.text =
          "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
    }
  }

  // 🔹 SAVE TO HIVE
  void saveExpense() {
    expensesBox.add({
      'amount': double.tryParse(amountController.text) ?? 0,
      'date': dateController.text,
    });

    amountController.clear();
    dateController.clear();
    setState(() {});
  }

  // 🔹 DELETE FROM HIVE
  void deleteExpense(int index) {
    expensesBox.deleteAt(index);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Monthly DFCC Expenses"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Amount
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Amount (Rs)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            // Date
            TextField(
              controller: dateController,
              readOnly: true,
              onTap: pickDate,
              decoration: const InputDecoration(
                labelText: "Date",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
            ),

            const SizedBox(height: 10),

            // Save button
            ElevatedButton(
              onPressed: () {
                if (amountController.text.isEmpty ||
                    dateController.text.isEmpty) return;
                saveExpense();
              },
              child: const Text("Save"),
            ),

            const SizedBox(height: 10),

            // Total
            Text(
              "Total: Rs ${totalAmount.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // Expense list
            Expanded(
              child: ListView.builder(
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  final item = expenses[index];
                  return Card(
                    child: ListTile(
                      title: Text("Rs ${item['amount']}"),
                      subtitle: Text("Date: ${item['date']}"),
                      trailing: IconButton(
                        icon:
                            const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Delete Entry"),
                              content: const Text(
                                  "Are you sure you want to delete this entry?"),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context),
                                  child: const Text("No"),
                                ),
                                TextButton(
                                  onPressed: () {
                                    deleteExpense(index);
                                    Navigator.pop(context);
                                  },
                                  child: const Text("Yes"),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
