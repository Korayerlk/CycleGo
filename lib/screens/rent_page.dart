import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- İçe Aktarmalar ---
import '../models/bike_station_model.dart';
import 'stations/station_detail_page.dart';

class RentPage extends StatefulWidget {
  // --- YENİ EKLENEN PARAMETRELER ---
  final BikeStation? preStartStation; // Önceden seçilmiş istasyon
  final int? preBikeId;               // Önceden seçilmiş bisiklet

  const RentPage({super.key, this.preStartStation, this.preBikeId});

  @override
  State<RentPage> createState() => _RentPageState();
}

class _RentPageState extends State<RentPage> {
  // Harita Merkezi (İstanbul)
  final LatLng _center = const LatLng(41.0200, 29.0000);

  // Seçim Durumları
  BikeStation? _startStation; // Kiralama Yeri
  BikeStation? _endStation;   // Teslim Yeri
  int? _selectedBikeId;       // Seçilen Bisikletin Numarası

  double _distanceKm = 0;
  double _price = 0;

  final double _basePrice = 10.0;
  final double _pricePerKm = 5.0;

  final List<BikeStation> _stations = BikeStation.allStations;

  @override
  void initState() {
    super.initState();
    // --- EĞER DIŞARIDAN VERİ GELDİYSE BAŞLANGICI AYARLA ---
    if (widget.preStartStation != null && widget.preBikeId != null) {
      _startStation = widget.preStartStation;
      _selectedBikeId = widget.preBikeId;

      // Kullanıcıya bilgi ver (Build işlemi bitince çalışması için postFrameCallback)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("${_startStation!.name} seçildi (Bisiklet #${_selectedBikeId}). Şimdi VARIŞ istasyonunu seçin."),
              duration: const Duration(seconds: 4),
              backgroundColor: Colors.blueAccent,
            )
        );
      });
    }
  }

  // --- İSTASYON SEÇİM MANTIĞI ---
  Future<void> _handleStationTap(BikeStation station) async {
    // 1. Durum: Henüz başlangıç seçilmediyse -> KATALOG SAYFASINI AÇ
    if (_startStation == null) {
      final selectedBikeFromPage = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => StationDetailPage(station: station),
        ),
      );

      if (!mounted) return;

      if (selectedBikeFromPage != null && selectedBikeFromPage is int) {
        setState(() {
          _startStation = station;
          _selectedBikeId = selectedBikeFromPage;
        });

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Park #$_selectedBikeId seçildi. Şimdi haritadan VARIŞ istasyonu seçin."),
              duration: const Duration(seconds: 3),
              backgroundColor: Colors.blueAccent,
            )
        );
      }
    }
    // 2. Durum: Başlangıç var, Bitiş yok -> VARIŞ İSTASYONU SEÇ
    else if (_endStation == null) {
      if (station.id == _startStation!.id) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Başlangıç ve Bitiş aynı istasyon olamaz!"))
        );
        return;
      }
      setState(() {
        _endStation = station;
      });
      _calculateRoute();
    }
    // 3. Durum: Her şey seçili -> SIFIRLA VE YENİDEN BAŞLAT
    else {
      setState(() {
        _startStation = null;
        _endStation = null;
        _selectedBikeId = null;
        _distanceKm = 0;
        _price = 0;
      });
      // Sıfırladıktan sonra tekrar tıkla
      _handleStationTap(station);
    }
  }

  void _calculateRoute() {
    if (_startStation != null && _endStation != null) {
      final Distance distance = const Distance();
      double meter = distance.as(LengthUnit.Meter, _startStation!.location, _endStation!.location);
      setState(() {
        _distanceKm = meter / 1000;
        _price = _basePrice + (_distanceKm * _pricePerKm);
      });
    }
  }

  Future<void> _rentBike() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDocRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final userSnapshot = await userDocRef.get();

    if (!userSnapshot.exists) return;

    double currentBalance = (userSnapshot.data()?['wallet'] ?? 0).toDouble();

    if (currentBalance < _price) {
      _showError("Yetersiz Bakiye! Lütfen cüzdanınıza para yükleyin.");
      return;
    }

    await userDocRef.update({
      'wallet': FieldValue.increment(-_price),
    });

    await userDocRef.collection('rides').add({
      'startStation': _startStation!.name,
      'endStation': _endStation!.name,
      'bikeId': _selectedBikeId,
      'price': _price,
      'date': FieldValue.serverTimestamp(),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Sürüş Başarılı! Keyifli sürüşler."),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          )
      );

      setState(() {
        _startStation = null;
        _endStation = null;
        _selectedBikeId = null;
        _distanceKm = 0;
        _price = 0;
      });

      // Opsiyonel: İşlem bitince ana ekrana dönmek istersen:
      // Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hata"),
        content: Text(msg),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Tamam"))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("İstasyon Seçimi"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Seçimi Sıfırla",
            onPressed: () {
              setState(() {
                _startStation = null;
                _endStation = null;
                _selectedBikeId = null;
                _price = 0;
                _distanceKm = 0;
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _startStation?.location ?? _center, // Başlangıç seçiliyse oraya odaklan
                initialZoom: 11.0,
                minZoom: 9.0,
                maxZoom: 18.0,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
              ),
              children: [
                TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),

                if (_startStation != null && _endStation != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_startStation!.location, _endStation!.location],
                        strokeWidth: 4.0,
                        color: Colors.blueAccent,
                      ),
                    ],
                  ),

                MarkerLayer(
                  markers: _stations.map((station) {
                    Color color = Colors.green;
                    double size = 35.0;

                    if (_startStation?.id == station.id) {
                      color = Colors.blue;
                      size = 50.0;
                    } else if (_endStation?.id == station.id) {
                      color = Colors.red;
                      size = 50.0;
                    }

                    return Marker(
                      point: station.location,
                      width: 60,
                      height: 60,
                      child: GestureDetector(
                        onTap: () => _handleStationTap(station),
                        child: Column(
                          children: [
                            Icon(Icons.local_parking, color: color, size: size),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.grey, width: 0.5)
                              ),
                              child: Text(
                                station.name,
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // --- ALT BİLGİ PANELİ ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_startStation == null)
                  Row(
                    children: [
                      const Icon(Icons.touch_app, color: Colors.blue),
                      const SizedBox(width: 10),
                      const Expanded(child: Text("Başlamak için haritadaki istasyonlardan birine tıklayıp bisiklet seçin.")),
                    ],
                  )
                else if (_endStation == null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.pedal_bike, color: Colors.green),
                          const SizedBox(width: 8),
                          Text("Başlangıç: ${_startStation!.name}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 32, top: 4),
                        child: Text("Seçilen Bisiklet Park No: #$_selectedBikeId", style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                      ),
                      const Divider(),
                      const Row(
                        children: [
                          Icon(Icons.flag, color: Colors.red),
                          SizedBox(width: 10),
                          Text("Şimdi haritadan VARIS istasyonunu seçin.", style: TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      )
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Park No: #$_selectedBikeId", style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                          Text("${_distanceKm.toStringAsFixed(2)} km", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text("${_price.toStringAsFixed(2)} TL", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: _rentBike,
                        icon: const Icon(Icons.pedal_bike),
                        label: const Text("Sürüşü Başlat"),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)
                        ),
                      )
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}