import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/bike_station_model.dart'; // Model dosyasının yolu

class StationDetailPage extends StatefulWidget {
  final BikeStation station;

  const StationDetailPage({super.key, required this.station});

  @override
  State<StationDetailPage> createState() => _StationDetailPageState();
}

class _StationDetailPageState extends State<StationDetailPage> {
  List<BikeSlot> _slots = [];
  int? _selectedSlotId;

  @override
  void initState() {
    super.initState();
    _generateMockSlots();
  }

  // Rastgele Doluluk Simülasyonu (Toplam 12 Bisiklet)
  void _generateMockSlots() {
    // İstasyon ID'sine göre sabit rastgelelik (Tutarlılık için)
    final seed = int.tryParse(widget.station.id) ?? 1;
    final r = Random(seed + 100);

    List<BikeSlot> temp = [];
    // Döngü 12'ye kadar çalışacak (Toplam 12 park yeri)
    for (int i = 1; i <= 12; i++) {
      double randVal = r.nextDouble();
      SlotStatus status;

      // %60 Müsait, %30 Boş, %10 Arızalı
      if (randVal < 0.6) {
        status = SlotStatus.available;
      } else if (randVal < 0.9) {
        status = SlotStatus.empty;
      } else {
        status = SlotStatus.broken;
      }
      temp.add(BikeSlot(id: i, parkNumber: i, status: status));
    }
    setState(() {
      _slots = temp;
    });
  }

  // Seçim işlemini tamamla ve önceki sayfaya dön
  void _confirmSelection() {
    if (_selectedSlotId != null) {
      // Seçilen bisiklet ID'sini geri gönderiyoruz
      Navigator.pop(context, _selectedSlotId);
    }
  }

  @override
  Widget build(BuildContext context) {
    int availableCount = _slots.where((s) => s.status == SlotStatus.available).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.station.name),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Üst Bilgi Kartı
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.blue,
                  radius: 24,
                  child: Icon(Icons.location_city, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("İstasyon Durumu", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(
                      "Müsait Bisiklet: $availableCount / 12", // Toplam sayı 12
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                )
              ],
            ),
          ),

          const Divider(height: 1),

          // Bisiklet Izgarası (Grid)
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _slots.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, // Yan yana 4 kutu
                childAspectRatio: 0.75, // Kutuların boyunu biraz uzattık (daha rahat görünüm)
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final slot = _slots[index];
                bool isSelected = _selectedSlotId == slot.id;

                // Renk ve Stil Ayarları
                Color boxColor = Colors.white;
                Color borderColor = Colors.grey.shade300;
                Color iconColor = Colors.grey;
                String statusText = "";

                if (slot.status == SlotStatus.available) {
                  boxColor = isSelected ? Colors.green.shade50 : Colors.white;
                  borderColor = isSelected ? Colors.green : Colors.green.shade300;
                  iconColor = Colors.green;
                  statusText = "Park: ${slot.parkNumber}";
                } else if (slot.status == SlotStatus.broken) {
                  boxColor = Colors.red.shade50;
                  borderColor = Colors.red.shade200;
                  iconColor = Colors.red;
                  statusText = "Arızalı";
                } else {
                  // Boş Slot
                  borderColor = Colors.grey.shade200;
                  iconColor = Colors.grey.shade300;
                  statusText = "Boş";
                }

                return GestureDetector(
                  onTap: () {
                    if (slot.status == SlotStatus.available) {
                      setState(() {
                        _selectedSlotId = slot.id;
                      });
                    } else if (slot.status == SlotStatus.broken) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Bu bisiklet arızalı, seçilemez!"), duration: Duration(milliseconds: 800))
                      );
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: boxColor,
                      border: Border.all(color: borderColor, width: isSelected ? 2.5 : 1.5),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isSelected
                          ? [BoxShadow(color: Colors.green, blurRadius: 8, offset: const Offset(0, 4))]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Şehir Bisikleti İkonu (directions_bike)
                        Icon(
                            Icons.directions_bike, // Yeni ikon
                            color: iconColor,
                            size: 32
                        ),
                        const SizedBox(height: 8),
                        Text(
                            statusText,
                            style: TextStyle(
                                fontSize: 11,
                                color: iconColor,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                            )
                        ),
                        if (isSelected)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Icon(Icons.check_circle, color: Colors.green, size: 14),
                          )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Alt Onay Butonu
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedSlotId != null ? _confirmSelection : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    disabledBackgroundColor: Colors.grey[300],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 2,
                  ),
                  child: const Text("SEÇ ve DEVAM ET", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}