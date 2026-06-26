class DebtTransaction {
  final int? id;
  final String nama;
  final String jenis;
  final double nominal;
  final String tanggal;
  final String keterangan;
  final String status;

  const DebtTransaction({
    this.id,
    required this.nama,
    required this.jenis,
    required this.nominal,
    required this.tanggal,
    required this.keterangan,
    required this.status,
  });

  DebtTransaction copyWith({
    int? id,
    String? nama,
    String? jenis,
    double? nominal,
    String? tanggal,
    String? keterangan,
    String? status,
  }) {
    return DebtTransaction(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      jenis: jenis ?? this.jenis,
      nominal: nominal ?? this.nominal,
      tanggal: tanggal ?? this.tanggal,
      keterangan: keterangan ?? this.keterangan,
      status: status ?? this.status,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nama': nama,
      'jenis': jenis,
      'nominal': nominal,
      'tanggal': tanggal,
      'keterangan': keterangan,
      'status': status,
    };
  }

  factory DebtTransaction.fromMap(Map<String, Object?> map) {
    return DebtTransaction(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      jenis: map['jenis'] as String,
      nominal: (map['nominal'] as num).toDouble(),
      tanggal: map['tanggal'] as String,
      keterangan: map['keterangan'] as String,
      status: map['status'] as String,
    );
  }
}
