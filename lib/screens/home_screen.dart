import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'stations/station_list_page.dart'; // İstasyonlar Sayfası
import 'wallet_page.dart'; // Cüzdan Sayfası
import 'rent_page.dart'; // Kiralama Sayfası
import 'activity_page.dart'; // Aktivite Sayfası

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Tarih formatlamak için yardımcı fonksiyon
  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return "";
    DateTime date = timestamp.toDate();
    String day = date.day.toString().padLeft(2, '0');
    String month = date.month.toString().padLeft(2, '0');
    return "$day.$month.${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Hafif gri arka plan
      appBar: AppBar(
        title: const Text("Bisikletim"),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- 1. BÖLÜM: İSTASYONLAR (BÜYÜK BUTON) ---
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const StationListPage()),
                );
              },
              child: Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.location_on, size: 50, color: Colors.blue),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "İstasyonlar",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const Text(
                      "En yakın bisikleti bul",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- 2. BÖLÜM: PARA YÜKLE ve CÜZDAN ---
            Row(
              children: [
                // Sol: Para Yükle Butonu
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const WalletPage()),
                      );
                    },
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black, blurRadius: 10),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_card, size: 40, color: Colors.blue),
                          const SizedBox(height: 8),
                          const Text(
                            "Para Yükle",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Sağ: Cüzdanım (Bakiye Gösterimi)
                Expanded(
                  flex: 3,
                  child: Container(
                    height: 120,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black, blurRadius: 10),
                      ],
                    ),
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                        var data = snapshot.data!.data() as Map<String, dynamic>?;
                        double balance = (data?['wallet'] ?? 0).toDouble();

                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Cüzdanım", style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 8),
                            Text(
                              "₺ ${balance.toStringAsFixed(2)}",
                              style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // --- 3. BÖLÜM: AKTİVİTELER ve SON AKTİVİTE ---
            Row(
              children: [
                // Sol: Aktiviteler Butonu
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ActivityPage()),
                      );
                    },
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black, blurRadius: 10),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.directions_bike_outlined, size: 40, color: Colors.blue),
                          const SizedBox(height: 8),
                          const Text(
                            "Aktiviteler",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Sağ: Son Aktivite (GÜNCELLENDİ)
                Expanded(
                  flex: 3,
                  child: Container(
                    height: 120,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black, blurRadius: 10),
                      ],
                    ),
                    child: StreamBuilder<QuerySnapshot>(
                      // Sadece en son eklenen 1 sürüşü getir
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(user?.uid)
                          .collection('rides')
                          .orderBy('date', descending: true)
                          .limit(1)
                          .snapshots(),
                      builder: (context, snapshot) {
                        // Veri yoksa veya yükleniyorsa
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Son Aktivite", style: TextStyle(color: Colors.grey, fontSize: 12)),
                              const SizedBox(height: 10),
                              Text(
                                "Veri Yok",
                                style: TextStyle(color: Colors.grey.shade300, fontSize: 14),
                              ),
                            ],
                          );
                        }

                        // Veri varsa
                        var doc = snapshot.data!.docs.first;
                        var data = doc.data() as Map<String, dynamic>;
                        String endStation = data['endStation'] ?? "?";
                        double price = (data['price'] ?? 0).toDouble();
                        Timestamp? date = data['date'];

                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Son Sürüş", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text(_formatDate(date), style: TextStyle(color: Colors.grey.shade400, fontSize: 10)),
                              ],
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                const Icon(Icons.check_circle, color: Colors.green, size: 16),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    endStation,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "- ₺${price.toStringAsFixed(2)}",
                              style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16
                              ),
                            ),
                            const Spacer(),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      // Alt Navigasyon Çubuğu
      bottomNavigationBar: Container(
        height: 60,
        decoration: const BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.person, color: Colors.white),
              label: const Text("Hesabım", style: TextStyle(color: Colors.white)),
            ),
            // Ortadaki yuvarlak bisiklet ikonu -> RentPage'e gider
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RentPage()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue, width: 4)
                ),
                child: const Icon(Icons.pedal_bike, color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}