import 'package:latlong2/latlong.dart';

// Slot (Park Yeri) Durumu
enum SlotStatus { available, empty, broken }

// Park Yeri Modeli
class BikeSlot {
  final int id;
  final int parkNumber;
  final SlotStatus status;

  BikeSlot({required this.id, required this.parkNumber, required this.status});
}

// İstasyon Modeli
class BikeStation {
  final String id;
  final String name;
  final LatLng location;

  BikeStation({required this.id, required this.name, required this.location});

  // --- MERKEZİ İSTASYON LİSTESİ ---
  // Tüm uygulama bu listeyi kullanacak
  static final List<BikeStation> allStations = [
    // Avrupa Yakası
    BikeStation(id: '1', name: 'BEŞİKTAŞ İSKELE', location: const LatLng(41.0422, 29.0067)),
    BikeStation(id: '2', name: 'ORTAKÖY MEYDAN', location: const LatLng(41.0471, 29.0263)),
    BikeStation(id: '3', name: 'TAKSİM MEYDAN', location: const LatLng(41.0369, 28.9850)),
    BikeStation(id: '4', name: 'EMİNÖNÜ İSKELE', location: const LatLng(41.0176, 28.9730)),
    BikeStation(id: '5', name: 'KARAKÖY', location: const LatLng(41.0229, 28.9765)),
    BikeStation(id: '6', name: 'KABATAŞ TRANSFER', location: const LatLng(41.0313, 28.9916)),
    BikeStation(id: '7', name: 'MAÇKA PARKI', location: const LatLng(41.0409, 28.9939)),
    BikeStation(id: '8', name: 'ŞİŞLİ CAMİİ', location: const LatLng(41.0543, 28.9868)),
    BikeStation(id: '9', name: 'MECİDİYEKÖY', location: const LatLng(41.0633, 29.0003)),
    BikeStation(id: '10', name: 'ZİNCİRLİKUYU', location: const LatLng(41.0667, 29.0135)),
    BikeStation(id: '11', name: 'ARNAVUTKÖY', location: const LatLng(41.0673, 29.0435)),
    BikeStation(id: '12', name: 'BEBEK PARKI', location: const LatLng(41.0763, 29.0437)),
    BikeStation(id: '13', name: 'SULTANAHMET', location: const LatLng(41.0054, 28.9768)),
    BikeStation(id: '14', name: 'BALAT SAHİL', location: const LatLng(41.0315, 28.9482)),
    // Anadolu Yakası
    BikeStation(id: '15', name: 'KADIKÖY BOĞA', location: const LatLng(40.9901, 29.0206)),
    BikeStation(id: '16', name: 'ÜSKÜDAR MEYDAN', location: const LatLng(41.0260, 29.0150)),
    BikeStation(id: '17', name: 'MODA SAHİL', location: const LatLng(40.9785, 29.0249)),
    BikeStation(id: '18', name: 'CADDEBOSTAN', location: const LatLng(40.9620, 29.0660)),
    BikeStation(id: '19', name: 'BOSTANCI İSKELE', location: const LatLng(40.9515, 29.0945)),
    BikeStation(id: '20', name: 'KUZGUNCUK', location: const LatLng(41.0360, 29.0305)),
  ];
}