import 'package:balikin/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class LoansPage extends StatefulWidget {
  const LoansPage({super.key});

  @override
  State<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<LoansPage> {
  final supabase = Supabase.instance.client;

  List<dynamic> loans = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchLoans();
  }

  Future<void> _fetchLoans() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    final response = await supabase
        .from('loans')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    setState(() {
      loans = response;
      loading = false;
    });
  }

  String formatDate(String date) {
    final parsed = DateTime.parse(date);
    return DateFormat('dd MMM yyyy', 'id_ID').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2E7B1),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Barang Pinjaman',
          style: TextStyle(
            color: Color(0xFF4A3F35),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF4A3F35)),
            onPressed: () async {
              await supabase.auth.signOut();

              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (route) => false,
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4A3F35),
        onPressed: () async {
          await Navigator.pushNamed(context, AppRoutes.addLoan);
          _fetchLoans(); // refresh setelah tambah
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daftar Barang',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4A3F35),
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : loans.isEmpty
                  ? const Center(child: Text('Belum ada barang dipinjam'))
                  : ListView.builder(
                      itemCount: loans.length,
                      itemBuilder: (context, index) {
                        final loan = loans[index];

                        return _loanCard(
                          context: context,
                          name: loan['item_name'] ?? '-',
                          borrower:
                              'Dipinjam oleh ${loan['borrower_name'] ?? '-'}',
                          date: formatDate(loan['borrow_date']),
                          isReturned: loan['is_returned'] ?? false,
                          data: loan,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loanCard({
    required BuildContext context,
    required String name,
    required String borrower,
    required String date,
    required bool isReturned,
    required Map data,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        final result = await Navigator.pushNamed(
          context,
          AppRoutes.loanDetail,
          arguments: data,
        );

        if (result == true) {
          _fetchLoans();
        }
      },

      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFF2E7B1),
                child: Icon(Icons.inventory_2, color: Color(0xFF4A3F35)),
              ),
              const SizedBox(width: 16),

              /// INFO BARANG
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF4A3F35),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(borrower, style: TextStyle(color: Colors.grey[700])),
                  ],
                ),
              ),

              /// TANGGAL + BADGE
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    date,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 6),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isReturned
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isReturned ? 'Dikembalikan' : 'Belum dikembalikan',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isReturned
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
