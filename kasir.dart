import 'dart:io';

/// Record produk di katalog. Semua field final -> objek tidak bisa diubah.
class Produk {
  final String kode;
  final String nama;
  final int harga;
  final String kategori;
  const Produk(this.kode, this.nama, this.harga, this.kategori);
}

/// Satu baris item yang valid di pesanan.
class ItemPesanan {
  final Produk produk;
  final int jumlah;
  const ItemPesanan(this.produk, this.jumlah);

  int get subtotal => produk.harga * jumlah;
}

/// Hasil penguraian satu baris pesanan.
class HasilParse {
  final List<ItemPesanan> item;
  final List<String> diabaikan;
  const HasilParse(this.item, this.diabaikan);
}

// Konstanta yang nilainya sudah pasti saat kompilasi.
const int batasDiskon = 100000;
const int persenDiskon = 10;

// Katalog: Map kode -> record Produk (6 produk).
const Map<String, Produk> katalog = {
  'P01': Produk('P01', 'Kopi Sidikalang 250 g', 45000, 'Minuman'),
  'P02': Produk('P02', 'Teh Tarik Instan', 30000, 'Minuman'),
  'P03': Produk('P03', 'Sambal Roa Botol', 28000, 'Makanan'),
  'P04': Produk('P04', 'Teh Celup Kayu Aro', 25000, 'Minuman'),
  'P05': Produk('P05', 'Bolu Meranti', 80000, 'Makanan'),
  'P06': Produk('P06', 'Keripik Sanjai', 35000, 'Makanan'),
};

void tampilkanKatalog() {
  print('=== KATALOG ===');
  print('${'Kode'.padRight(6)}${'Nama'.padRight(24)}Harga');
  for (final p in katalog.values) {
    print('${p.kode.padRight(6)}${p.nama.padRight(24)}${p.harga}');
  }
}

/// Mengurai "P01x2, P05x1" menjadi daftar item valid + token yang diabaikan.
HasilParse parsePesanan(String baris) {
  final item = <ItemPesanan>[];
  final diabaikan = <String>[];

  for (final token in baris.split(',')) {
    final t = token.trim();
    if (t.isEmpty) continue;

    final bagian = t.toLowerCase().split('x');
    if (bagian.length != 2) {
      diabaikan.add(t); // format salah, mis. "abc" atau "P01"
      continue;
    }

    final kode = bagian[0].trim().toUpperCase();
    final int? jumlah = int.tryParse(bagian[1].trim()); // null jika bukan angka

    if (jumlah == null || jumlah <= 0 || !katalog.containsKey(kode)) {
      diabaikan.add(t); // jumlah tidak valid atau kode tidak ada -> tidak crash
      continue;
    }

    // Operator `!` (null assertion): katalog[kode] bertipe Produk? karena
    // Map.[] bisa mengembalikan null. Di sini aman memakai `!` sebab
    // containsKey(kode) sudah dipastikan true di baris di atas.
    item.add(ItemPesanan(katalog[kode]!, jumlah));
  }
  return HasilParse(item, diabaikan);
}

void cetakStruk(String baris) {
  final hasil = parsePesanan(baris);
  print('\nPesanan: $baris\n');

  if (hasil.item.isEmpty) {
    print('Tidak ada item valid.');
    if (hasil.diabaikan.isNotEmpty) {
      print('Diabaikan: ${hasil.diabaikan.join(', ')}');
    }
    return;
  }

  // map: ubah tiap item menjadi satu baris teks struk.
  final barisStruk = hasil.item.map((i) {
    final nama = i.produk.nama.padRight(22);
    final qty = '${i.jumlah} x'.padLeft(5);
    final sub = '${i.subtotal}'.padLeft(9);
    return '$nama$qty$sub';
  });
  barisStruk.forEach(print);

  // fold: jumlahkan semua subtotal.
  final total = hasil.item.fold<int>(0, (sum, i) => sum + i.subtotal);
  final diskon = total >= batasDiskon ? total * persenDiskon ~/ 100 : 0;
  final bayar = total - diskon;

  print('${'Total'.padRight(27)}${'$total'.padLeft(9)}');
  print('${'Diskon $persenDiskon%'.padRight(27)}${'$diskon'.padLeft(9)}');
  print('${'Bayar'.padRight(27)}${'$bayar'.padLeft(9)}');

  // Set: kategori unik (duplikat otomatis hilang).
  final kategori = hasil.item.map((i) => i.produk.kategori).toSet();
  print('Kategori: ${kategori.join(', ')}');

  if (hasil.diabaikan.isNotEmpty) {
    print('Diabaikan: ${hasil.diabaikan.join(', ')}');
  }
}

void main() {
  tampilkanKatalog();
  stdout.write('\nMasukkan pesanan (contoh: P01x2, P05x1): ');

  // readLineSync() bertipe String? -> bisa null (mis. input ditutup).
  final String? masukan = stdin.readLineSync();
  final baris = (masukan == null || masukan.trim().isEmpty)
      ? 'P01x2, P05x1, P09x3'
      : masukan;

  cetakStruk(baris);
}
