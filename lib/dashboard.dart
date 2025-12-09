import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import Wajib
import 'dart:convert'; // Import untuk konversi data
import 'utils.dart';
import 'riwayat_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int saldo = 0;
  List<Map<String, dynamic>> riwayat = [];

  @override
  void initState() {
    super.initState();
    _loadData(); // Load data saat aplikasi dibuka
  }

  // --- LOGIKA SAVE & LOAD DATA ---

  // 1. Fungsi Menyimpan Data ke Memori HP
  void _saveData() async {
    final prefs = await SharedPreferences.getInstance();

    // Simpan Saldo
    await prefs.setInt('saldo_user', saldo);

    // Simpan Riwayat (Ubah ke format Teks/JSON dulu agar bisa disimpan)
    String encodedData = jsonEncode(
      riwayat
          .map(
            (item) => {
              'nama': item['nama'],
              'nominal': item['nominal'],
              'tipe': item['tipe'],
              'tanggal': item['tanggal'].toIso8601String(), // Tanggal jadi teks
            },
          )
          .toList(),
    );

    await prefs.setString('riwayat_transaksi', encodedData);
  }

  // 2. Fungsi Mengambil Data dari Memori HP
  void _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      // Ambil Saldo (Kalau kosong, default 0)
      saldo = prefs.getInt('saldo_user') ?? 0;

      // Ambil Riwayat
      String? encodedData = prefs.getString('riwayat_transaksi');
      if (encodedData != null) {
        List<dynamic> decoded = jsonDecode(encodedData);
        riwayat = decoded
            .map(
              (item) => {
                'nama': item['nama'],
                'nominal': item['nominal'],
                'tipe': item['tipe'],
                'tanggal': DateTime.parse(
                  item['tanggal'],
                ), // Kembalikan teks jadi Tanggal
              },
            )
            .toList()
            .cast<Map<String, dynamic>>();
      }
    });
  }

  // --- LOGIKA HITUNGAN ---
  int get totalPemasukan => riwayat
      .where((item) => item['tipe'] == 'Pemasukan')
      .fold(0, (sum, item) => sum + (item['nominal'] as int));

  int get totalPengeluaran => riwayat
      .where((item) => item['tipe'] == 'Pengeluaran')
      .fold(0, (sum, item) => sum + (item['nominal'] as int));

  // --- POPUP INPUT ---
  void _showInputDialog(String tipe) {
    TextEditingController namaController = TextEditingController();
    TextEditingController nominalController = TextEditingController();
    Color warnaTema = (tipe == "Pemasukan")
        ? Colors.green.shade600
        : Colors.red.shade600;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Tambah $tipe",
            style: TextStyle(color: warnaTema, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: InputDecoration(
                  labelText: "Nama Transaksi",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: nominalController,
                keyboardType: TextInputType.number,
                inputFormatters: [CurrencyInputFormatter()],
                decoration: InputDecoration(
                  labelText: "Nominal (Rp)",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: warnaTema,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                if (namaController.text.isEmpty ||
                    nominalController.text.isEmpty)
                  return;

                final raw = nominalController.text.replaceAll('.', '');
                int nominal = int.parse(raw);

                setState(() {
                  // Update Data
                  if (tipe == "Pemasukan")
                    saldo += nominal;
                  else
                    saldo -= nominal;
                  riwayat.insert(0, {
                    "nama": namaController.text,
                    "nominal": nominal,
                    "tipe": tipe,
                    "tanggal": DateTime.now(),
                  });

                  // SAVE OTOMATIS SETELAH NAMBAH DATA
                  _saveData();
                });
                Navigator.pop(context);
              },
              child: const Text(
                "Simpan",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  // --- GRAFIK POPUP ---
  void _showGrafikDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Center(
            child: Text(
              "Statistik Keuangan",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 200,
                height: 200,
                child: CustomPaint(
                  painter: PieChartPainter(
                    pemasukan: totalPemasukan.toDouble(),
                    pengeluaran: totalPengeluaran.toDouble(),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 15,
                        height: 15,
                        color: Colors.green.shade600,
                      ),
                      const SizedBox(height: 5),
                      Text("Pemasukan", style: const TextStyle(fontSize: 12)),
                      Text(
                        "Rp ${formatCurrency(totalPemasukan)}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Container(
                        width: 15,
                        height: 15,
                        color: Colors.red.shade600,
                      ),
                      const SizedBox(height: 5),
                      Text("Pengeluaran", style: const TextStyle(fontSize: 12)),
                      Text(
                        "Rp ${formatCurrency(totalPengeluaran)}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Tutup"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,

      // TOMBOL GRAFIK
      floatingActionButton: FloatingActionButton(
        onPressed: _showGrafikDialog,
        backgroundColor: Colors.white,
        child: const Icon(Icons.pie_chart, color: kPrimaryColor),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // 1. KARTU SALDO
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [kGradientStart, kGradientEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: kPrimaryColor.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Total Saldo",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Rp ${formatCurrency(saldo)}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // 2. TOMBOL AKSI
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showInputDialog("Pemasukan"),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.green.shade50,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.arrow_downward,
                              color: Colors.green.shade600,
                              size: 28,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Pemasukan",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showInputDialog("Pengeluaran"),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.red.shade50,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.arrow_upward,
                              color: Colors.red.shade600,
                              size: 28,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Pengeluaran",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // 3. RIWAYAT
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Riwayat Transaksi",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              RiwayatPage(listTransaksi: riwayat),
                        ),
                      );
                    },
                    child: Text(
                      "Lihat Semua",
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              riwayat.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Text(
                          "Belum ada transaksi",
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: riwayat.length > 5 ? 5 : riwayat.length,
                      itemBuilder: (context, index) {
                        final item = riwayat[index];
                        final isMasuk = item["tipe"] == "Pemasukan";
                        final Color itemColor = isMasuk
                            ? Colors.green.shade600
                            : Colors.red.shade600;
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
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: itemColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isMasuk
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color: itemColor,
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
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      DateFormat(
                                        'dd MMM yyyy',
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
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: itemColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
