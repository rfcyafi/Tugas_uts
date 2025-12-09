import 'package:flutter/material.dart';
import 'utils.dart';

class FormTransaksi extends StatefulWidget {
  // Tambahkan parameter opsional ini
  final String? tipeAwal;

  const FormTransaksi({super.key, this.tipeAwal});

  @override
  State<FormTransaksi> createState() => _FormTransaksiState();
}

class _FormTransaksiState extends State<FormTransaksi> {
  TextEditingController namaController = TextEditingController();
  TextEditingController nominalController = TextEditingController();
  String tipe = "Pengeluaran";

  @override
  void initState() {
    super.initState();
    // Jika ada kiriman tipe awal (misal dari tombol dashboard), pakai itu
    if (widget.tipeAwal != null) {
      tipe = widget.tipeAwal!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          tipe == "Pemasukan" ? "Tambah Pemasukan" : "Tambah Pengeluaran",
          style: const TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            TextField(
              controller: namaController,
              decoration: InputDecoration(
                labelText: "Nama Transaksi",
                filled: true,
                fillColor: kBackgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nominalController,
              keyboardType: TextInputType.number,
              inputFormatters: [CurrencyInputFormatter()],
              decoration: InputDecoration(
                labelText: "Nominal (Rp)",
                filled: true,
                fillColor: kBackgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Dropdown tetap ada jika user ingin mengganti manual
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: kBackgroundColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  value: tipe,
                  isExpanded: true,
                  items: ["Pengeluaran", "Pemasukan"]
                      .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                      .toList(),
                  onChanged: (v) => setState(() => tipe = v.toString()),
                ),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: tipe == "Pemasukan"
                      ? kPrimaryColor
                      : Colors.orange.shade800,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  if (namaController.text.isEmpty ||
                      nominalController.text.isEmpty)
                    return;
                  final raw = nominalController.text.replaceAll('.', '');
                  Navigator.pop(context, {
                    "nama": namaController.text,
                    "nominal": int.parse(raw),
                    "tipe": tipe,
                    "tanggal": DateTime.now(),
                  });
                },
                child: const Text(
                  "Simpan",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
