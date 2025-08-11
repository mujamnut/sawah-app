class Sawah {
  final String id;
  final DateTime createdAt;
  final String nama;
  final double luasHektar;
  final String lokasi;
  final bool disewakan;
  final String? penyewa;
  final DateTime? tarikhMulaSewa;
  final DateTime? tarikhTamatSewa;
  final double? hargaSewa;
  final String userId;

  Sawah({
    required this.id,
    required this.createdAt,
    required this.nama,
    required this.luasHektar,
    required this.lokasi,
    this.disewakan = false,
    this.penyewa,
    this.tarikhMulaSewa,
    this.tarikhTamatSewa,
    this.hargaSewa,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'created_at': createdAt.toIso8601String(),
      'nama': nama,
      'luas_hektar': luasHektar,
      'lokasi': lokasi,
      'disewakan': disewakan,
      'penyewa': penyewa,
      'tarikh_mula_sewa': tarikhMulaSewa?.toIso8601String(),
      'tarikh_tamat_sewa': tarikhTamatSewa?.toIso8601String(),
      'harga_sewa': hargaSewa,
      'user_id': userId,
    };
  }

  factory Sawah.fromMap(Map<String, dynamic> map) {
    return Sawah(
      id: map['id'],
      createdAt: DateTime.parse(map['created_at']),
      nama: map['nama'],
      luasHektar: map['luas_hektar'].toDouble(),
      lokasi: map['lokasi'],
      disewakan: map['disewakan'] ?? false,
      penyewa: map['penyewa'],
      tarikhMulaSewa: map['tarikh_mula_sewa'] != null
          ? DateTime.parse(map['tarikh_mula_sewa'])
          : null,
      tarikhTamatSewa: map['tarikh_tamat_sewa'] != null
          ? DateTime.parse(map['tarikh_tamat_sewa'])
          : null,
      hargaSewa: map['harga_sewa']?.toDouble(),
      userId: map['user_id'],
    );
  }
}
