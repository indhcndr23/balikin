import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoanDetailPage extends StatefulWidget {
  const LoanDetailPage({super.key});

  @override
  State<LoanDetailPage> createState() => _LoanDetailPageState();
}

class _LoanDetailPageState extends State<LoanDetailPage> {
  final supabase = Supabase.instance.client;
  bool loading = false;

  String formatDate(String date) {
    final parsed = DateTime.parse(date);
    return DateFormat('dd MMM yyyy', 'id_ID').format(parsed);
  }

  Future<void> toggleReturned(int loanId, bool currentStatus) async {
    setState(() => loading = true);

    try {
      await supabase
          .from('loans')
          .update({
            'is_returned': !currentStatus,
            'returned_at': !currentStatus
                ? DateTime.now().toIso8601String()
                : null,
          })
          .eq('id', loanId);

      if (!mounted) return;
      Navigator.pop(context, true); // trigger refresh
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal update status: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final bool isReturned = args['is_returned'] ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF2E7B1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A3F35)),
        title: const Text(
          'Detail Pinjaman',
          style: TextStyle(
            color: Color(0xFF4A3F35),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _infoCard(
              title: 'Nama Barang',
              value: args['item_name'] ?? '-',
              icon: Icons.inventory_2,
            ),
            _infoCard(
              title: 'Peminjam',
              value: args['borrower_name'] ?? '-',
              icon: Icons.person,
            ),
            _infoCard(
              title: 'Tanggal Pinjam',
              value: formatDate(args['borrow_date']),
              icon: Icons.date_range,
            ),

            if (args['note'] != null && args['note'] != '')
              _infoCard(
                title: 'Catatan',
                value: args['note'],
                icon: Icons.note,
              ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isReturned
                      ? Colors.orange
                      : const Color(0xFF4A3F35),

                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: loading
                    ? null
                    : () => toggleReturned(args['id'], isReturned),

                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        isReturned
                            ? 'Batalkan Pengembalian'
                            : 'Tandai Sudah Dikembalikan',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFF2E7B1),
              child: Icon(icon, color: const Color(0xFF4A3F35)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4A3F35),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
