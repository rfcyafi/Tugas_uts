import 'package:flutter/material.dart';
import 'dashboard.dart';
import 'utils.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background Hijau Full seperti referensi
      backgroundColor: const Color(0xFF00C853),
      body: Stack(
        children: [
          // Hiasan Lingkaran/Garis (Opsional biar mirip)
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 2,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const Spacer(),

                // --- ILUSTRASI KARTU & UANG (CENTER) ---
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Kartu Bayangan (Belakang)
                      Transform.rotate(
                        angle: -0.2,
                        child: Container(
                          width: 200,
                          height: 120,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF00E676,
                            ), // Hijau lebih terang
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      // Kartu Utama (Depan - Kuning/Emas seperti referensi)
                      Transform.rotate(
                        angle: 0.1,
                        child: Container(
                          width: 220,
                          height: 140,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD600), // Kuning Emas
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Center(
                            // IKON MONEY (Sesuai request)
                            child: Icon(
                              Icons.attach_money_rounded,
                              size: 80,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // --- TEKS JUDUL & DESKRIPSI ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Cara Simpel\nAtur Keuangan", // Text ganti bahasa Indo/Inggris
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        "Catat pemasukan dan pengeluaran harianmu dengan mudah agar hidup lebih teratur.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // --- TOMBOL GET STARTED (KUNING) ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD600), // Kuning Emas
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            30,
                          ), // Bulat lonjong
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DashboardPage(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 20),
                            child: Text(
                              "Mulai Sekarang",
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Colors
                                  .black12, // Lingkaran transparan di panah
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
