import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'utils.dart';

class RiwayatPage extends StatelessWidget {
  final List<Map<String, dynamic>> listTransaksi;

  const RiwayatPage({super.key, required this.listTransaksi});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "All Transactions",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: listTransaksi.isEmpty
          ? Center(
              child: Text(
                "No Data",
                style: TextStyle(color: Colors.grey.shade400),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: listTransaksi.length,
              itemBuilder: (context, index) {
                final item = listTransaksi[index];
                final isMasuk = item["tipe"] == "Pemasukan";

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: kBackgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isMasuk ? Icons.arrow_downward : Icons.coffee,
                          color: kPrimaryColor,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item["nama"],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              DateFormat(
                                'dd MMM yyyy, HH:mm',
                              ).format(item["tanggal"]),
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "${isMasuk ? '+' : '-'} Rp ${formatCurrency(item['nominal'])}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
