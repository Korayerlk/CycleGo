import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/bike_station_model.dart';
import '../rent_page.dart'; // Harita ve Kiralama sayfasına gitmek için
import 'station_detail_page.dart'; // Detay sayfasına gitmek için

class StationListPage extends StatefulWidget {
  const StationListPage({super.key});

  @override
  State<StationListPage> createState() => _StationListPageState();
}

class _StationListPageState extends State<StationListPage> {
  // Arama metni
  String _searchQuery = "";
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  // Favori İstasyonlar (ID'leri tutuyoruz)
  final Set<String> _favoriteStationIds = {};

  // Rastgele bisiklet sayıları (Demo için sabit rastgelelik)
  final Map<String, int> _bikeCounts = {};

  @override
  void initState() {
    super.initState();
    // Her istasyon için rastgele bir bisiklet sayısı ata (0-12 arası)
    final random = Random();
    for (var station in BikeStation.allStations) {
      _bikeCounts[station.id] = random.nextInt(13); // 0 ile 12 dahil
    }
  }

  // Favori Ekle/Çıkar
  void _toggleFavorite(String id) {
    setState(() {
      if (_favoriteStationIds.contains(id)) {
        _favoriteStationIds.remove(id);
      } else {
        _favoriteStationIds.add(id);
      }
    });
  }

  // İstasyon seçildiğinde çalışacak ortak fonksiyon
  Future<void> _onStationSelected(BikeStation station) async {
    final selectedBikeId = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StationDetailPage(station: station)),
    );

    if (selectedBikeId != null && selectedBikeId is int) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RentPage(
            preStartStation: station,
            preBikeId: selectedBikeId,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. TÜM İSTASYONLAR LİSTESİ (Arama filtresi uygulanmış)
    List<BikeStation> allStationsFiltered = BikeStation.allStations.where((station) {
      return station.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    // 2. FAVORİ İSTASYONLAR LİSTESİ (Arama + Favori filtresi)
    List<BikeStation> favoriteStationsFiltered = allStationsFiltered.where((station) {
      return _favoriteStationIds.contains(station.id);
    }).toList();

    // DefaultTabController ile sarmaladık (2 Sekme)
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          // Arama çubuğu veya Normal Başlık
          title: _isSearching ? _buildSearchBar() : _buildStandardAppBarTitle(),

          // --- TAB BAR (SEKMELER) BURADA ---
          bottom: const TabBar(
            indicatorColor: Colors.white, // Alt çizgi rengi
            labelColor: Colors.white, // Seçili yazı rengi
            unselectedLabelColor: Colors.white70, // Seçili olmayan yazı rengi
            tabs: [
              Tab(text: "Tüm İstasyonlar"),
              Tab(text: "Favoriler"),
            ],
          ),

          actions: [
            IconButton(
              icon: const Icon(Icons.home),
              tooltip: "Ana Ekran",
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: TabBarView(
          children: [
            // 1. SEKME: Tüm İstasyonlar
            _buildStationList(allStationsFiltered),

            // 2. SEKME: Favoriler
            favoriteStationsFiltered.isEmpty
                ? _buildEmptyState() // Favori yoksa uyarı göster
                : _buildStationList(favoriteStationsFiltered),
          ],
        ),
      ),
    );
  }

  // --- LİSTE OLUŞTURUCU (HER İKİ SEKME İÇİN ORTAK) ---
  Widget _buildStationList(List<BikeStation> stations) {
    return Column(
      children: [
        // Liste
        Expanded(
          child: ListView.builder(
            itemCount: stations.length,
            itemBuilder: (context, index) {
              final station = stations[index];
              final isFav = _favoriteStationIds.contains(station.id);
              final bikeCount = _bikeCounts[station.id] ?? 0;

              return InkWell(
                onTap: () => _onStationSelected(station),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                  ),
                  child: Row(
                    children: [
                      // Sol: Favori Yıldızı
                      IconButton(
                        icon: Icon(
                          isFav ? Icons.star : Icons.star_border,
                          color: isFav ? Colors.blue : Colors.grey, // Görseldeki gibi mavi yıldız
                          size: 28,
                        ),
                        onPressed: () => _toggleFavorite(station.id),
                      ),

                      // Orta: Bilgiler
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              station.name,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Colors.grey.shade800
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // P (Toplam Kapasite)
                                _buildInfoItem(
                                    icon: null,
                                    label: "P",
                                    value: "12", // Sabit kapasite
                                    isBoldLabel: true
                                ),
                                const SizedBox(width: 24),
                                // Bisiklet Sayısı
                                _buildInfoItem(
                                    icon: Icons.directions_bike,
                                    label: "",
                                    value: "$bikeCount"
                                ),
                                const SizedBox(width: 24),
                                // Yürüme Mesafesi (Şimdilik 0 m)
                                _buildInfoItem(
                                    icon: Icons.directions_walk,
                                    label: "",
                                    value: "0 m"
                                ),
                              ],
                            )
                          ],
                        ),
                      ),

                      // Sağ: Ok Butonu
                      IconButton(
                        icon: const Icon(Icons.chevron_right, color: Colors.grey, size: 30),
                        onPressed: () => _onStationSelected(station),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Boş Favori Ekranı
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.star_border, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "Henüz favori istasyonun yok.",
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildStandardAppBarTitle() {
    return Row(
      children: [
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.map),
          tooltip: "Harita Görünümü",
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RentPage()),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: "Ara",
          onPressed: () {
            setState(() {
              _isSearching = true;
            });
          },
        ),
        // Başlık alanı boş bırakılabilir çünkü TabBar var,
        // ama kullanıcı 'Ana Ekran' yazısını görmek isteyebilir.
        // Görselde 'Ana Ekran' yazıyor, biz burayı boş bırakıyoruz ki TabBar sıkışmasın.
        const Spacer(),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
      ),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          hintText: "İstasyon Ara...",
          border: InputBorder.none,
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: IconButton(
            icon: const Icon(Icons.close, color: Colors.grey),
            onPressed: () {
              setState(() {
                _isSearching = false;
                _searchQuery = "";
                _searchController.clear();
              });
            },
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  Widget _buildInfoItem({IconData? icon, required String label, required String value, bool isBoldLabel = false}) {
    return Column(
      children: [
        if (icon != null)
          Icon(icon, color: Colors.blue, size: 20)
        else
          Text(
              label,
              style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 20
              )
          ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
              color: Colors.grey.shade700,
              fontWeight: FontWeight.bold,
              fontSize: 14
          ),
        ),
      ],
    );
  }
}