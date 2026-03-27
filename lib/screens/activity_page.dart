import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  // Tarihi "13.11.2025" formatına çeviren yardımcı fonksiyon
  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return "";
    DateTime date = timestamp.toDate();
    // Ay ve Gün tek haneli ise başına 0 ekleyelim (Örn: 5 -> 05)
    String day = date.day.toString().padLeft(2, '0');
    String month = date.month.toString().padLeft(2, '0');
    return "$day.$month.${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Geçmiş Sürüşlerim"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // 'rides' koleksiyonunu tarihe göre tersten (en yeni en üstte) sırala
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user?.uid)
            .collection('rides')
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text("Henüz bir sürüş yapmadınız.", style: TextStyle(color: Colors.grey.shade500)),
                ],
              ),
            );
          }

          final rides = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(0),
            itemCount: rides.length,
            separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade300),
            itemBuilder: (context, index) {
              var data = rides[index].data() as Map<String, dynamic>;

              String startStation = data['startStation'] ?? "Bilinmiyor";
              String endStation = data['endStation'] ?? "Bilinmiyor";
              int bikeId = data['bikeId'] ?? 0;
              double price = (data['price'] ?? 0).toDouble();
              Timestamp? timestamp = data['date'] as Timestamp?;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                color: Colors.white,
                child: Column(
                  children: [
                    // --- 1. SATIR: İSTASYON İSİMLERİ VE OK ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Başlangıç İstasyonu
                        Expanded(
                          child: Text(
                            startStation.toUpperCase(), // Büyük harf
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),

                        // Gri Ok İşareti
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Icon(Icons.arrow_forward, color: Colors.grey.shade600, size: 20),
                        ),

                        // Bitiş İstasyonu
                        Expanded(
                          child: Text(
                            endStation.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // --- 2. SATIR: TARİHLER ---
                    Text(
                      _formatDate(timestamp),
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),

                    const SizedBox(height: 12),

                    // --- 3. SATIR: BİSİKLET NO ve FİYAT ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // SOL: Bisiklet No ve İkonu
                        Column(
                          children: [
                            Text(
                              "$bikeId", // Bisiklet Numarası (Örn: 0399)
                              style: TextStyle(
                                  color: Colors.blue.shade600,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16
                              ),
                            ),
                            const Icon(Icons.pedal_bike, color: Colors.black87, size: 24),
                          ],
                        ),

                        // SAĞ: Fiyat Bilgisi (Süre yerine buraya geldi)
                        Column(
                          children: [
                            Text(
                              "₺ ${price.toStringAsFixed(1)}", // Örn: ₺ 12,0
                              style: TextStyle(
                                  color: Colors.blue.shade600,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16
                              ),
                            ),
                            const Icon(Icons.wallet, color: Colors.black87, size: 24),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}