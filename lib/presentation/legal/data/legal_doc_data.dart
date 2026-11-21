import 'clever_legal_doc.dart';

/// One visual block of the full-text reader. The v1.0 documents are
/// Indonesian-only by design (Figma "Legal — Full Text (v1.0)"): they cite
/// UU PDP/Komdigi and the doc itself says the Indonesian version is the
/// binding one, so the copy lives here verbatim instead of in arb.
sealed class LegalBlock {
  const LegalBlock();
}

class LegalParagraph extends LegalBlock {
  const LegalParagraph(this.text);
  final String text;
}

class LegalSubheading extends LegalBlock {
  const LegalSubheading(this.text);
  final String text;
}

/// Bullet/numbered list. Items may carry a bold lead term (split at the
/// first colon/period in the source copy).
class LegalList extends LegalBlock {
  const LegalList({required this.ordered, required this.items});
  final bool ordered;
  final List<LegalListItem> items;
}

class LegalListItem {
  const LegalListItem(this.term, this.detail);
  final String term;
  final String? detail;
}

class LegalCallout extends LegalBlock {
  const LegalCallout(this.title, this.body);
  final String title;
  final String body;
}

/// One numbered section of a document: appears as a deck slide
/// ([slideTitle] + [summary] + [doodle]) and as a reader chapter
/// ([label] + [title] + [blocks]).
class LegalSectionData {
  const LegalSectionData({
    required this.number,
    required this.label,
    required this.title,
    required this.slideTitle,
    required this.summary,
    required this.doodle,
    required this.blocks,
  });

  final int number;

  /// Short name shown in the reader eyebrow ("BAGIAN 08 · RETENSI").
  final String label;

  /// Full section title in the reader.
  final String title;

  /// Punchier deck title (differs from [title] on several sections).
  final String slideTitle;

  /// One-paragraph deck summary.
  final String summary;

  /// Hand-drawn doodle asset under assets/images/legal/. The 10 derived
  /// terms slides reuse privacy doodles until they are designed in Figma.
  final String doodle;

  final List<LegalBlock> blocks;
}

class LegalDocData {
  const LegalDocData({
    required this.doc,
    required this.versionLine,
    required this.sections,
  });

  final CleverLegalDoc doc;
  final String versionLine;
  final List<LegalSectionData> sections;
}

const String _kDoodle = 'assets/images/legal/';

const LegalDocData kPrivacyDoc = LegalDocData(
  doc: CleverLegalDoc.privacy,
  versionLine: 'Versi 1.0  ·  Berlaku 1 November 2026',
  sections: [
    LegalSectionData(
      number: 1,
      label: 'Ringkasan',
      title: 'Ringkasan dalam 30 detik',
      slideTitle: 'Ringkasan dalam 30 detik',
      summary:
          'CleverCV memakai datamu untuk menyusun CV. Kami tidak menjualnya dan tidak mengirim CV-mu ke perekrut mana pun.',
      doodle: '${_kDoodle}legal_privacy_01.png',
      blocks: [
        LegalParagraph(
          'CleverCV membantu kamu menyusun dan menyesuaikan CV dengan bantuan AI. Agar bisa bekerja, kami perlu tahu siapa kamu, apa pengalamanmu, dan CV seperti apa yang kamu inginkan.',
        ),
        LegalParagraph(
          'Yang kami lakukan: memakai data itu untuk membuat, menyimpan, dan mengekspor CV-mu; memproses pembayaran; menjaga layanan tetap aman; dan memahami bagian mana yang perlu diperbaiki.',
        ),
        LegalParagraph(
          'Yang tidak kami lakukan: kami tidak menjual data pribadimu, tidak memakai isi CV-mu untuk melatih model AI publik, dan tidak mengirim CV-mu ke perusahaan atau perekrut mana pun. Kamu yang memutuskan kapan dan ke mana CV dikirim.',
        ),
        LegalParagraph(
          'Kami memproses data berdasarkan UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi (“UU PDP”), dan menyiapkan praktik kami agar selaras dengan Peraturan Pemerintah No. 33 Tahun 2026 yang mulai berlaku 16 Januari 2027.',
        ),
      ],
    ),
    LegalSectionData(
      number: 2,
      label: 'Kendali data',
      title: 'Siapa yang mengendalikan data kamu',
      slideTitle: 'Siapa yang memegang datamu',
      summary:
          'Clever Labs adalah Pengendali Data Pribadi menurut UU PDP. Semua permintaan privasi lewat cvfast-contact@gmail.com.',
      doodle: '${_kDoodle}legal_privacy_02.png',
      blocks: [
        LegalParagraph(
          'CleverCV dioperasikan oleh Clever Labs (“kami”). Dalam UU PDP, kami berperan sebagai Pengendali Data Pribadi: pihak yang menentukan tujuan dan cara pemrosesan data.',
        ),
        LegalParagraph(
          'Kontak untuk semua urusan privasi:\nEmail: cvfast-contact@gmail.com\nSubjek email yang disarankan: “Privasi CleverCV — [jenis permintaan]”',
        ),
        LegalParagraph(
          'Permintaan hak, pertanyaan, dan laporan insiden ditangani oleh tim privasi kami melalui alamat tersebut. Kami tidak memungut biaya untuk permintaan yang wajar.',
        ),
        LegalParagraph(
          'Batas yang perlu kamu tahu: saat dokumen ini diterbitkan, Clever Labs belum mencantumkan alamat badan usaha dan nomor registrasi penyelenggara sistem elektronik di halaman ini. Kami menandainya sebagai hal yang harus dilengkapi sebelum publikasi produksi dan tidak mengarangnya di sini.',
        ),
      ],
    ),
    LegalSectionData(
      number: 3,
      label: 'Data yang dikumpulkan',
      title: 'Data apa yang kami kumpulkan',
      slideTitle: 'Data apa yang kami ambil',
      summary:
          'Identitas akun, profil CV, transkrip, isi CV, dan data perangkat. Kami tidak mengambil kontak, SMS, atau lokasi GPS presisi.',
      doodle: '${_kDoodle}legal_privacy_03.png',
      blocks: [
        LegalSubheading('3.1  Data yang kamu berikan langsung'),
        LegalList(ordered: false, items: [
          LegalListItem(
              'Identitas akun',
              'nama, alamat email, nomor telepon (jika kamu mengisi), dan foto profil.'),
          LegalListItem(
              'Data profil CV',
              'tanggal lahir, jenis kelamin, alamat/kota, ringkasan diri, pengalaman kerja, pendidikan, sertifikasi, keterampilan, bahasa, dan prestasi.'),
          LegalListItem(
              'Data akademik',
              'IPK, nilai mata kuliah, dan transkrip atau Kartu Hasil Studi (KHS) yang kamu unggah.'),
          LegalListItem(
              'Isi CV dan lowongan',
              'teks CV yang kamu tulis atau impor, deskripsi lowongan yang kamu tempel, dan hasil yang dihasilkan AI.'),
          LegalListItem('Umpan balik',
              'jenis masukan, alamat kontak, dan isi pesan yang kamu kirim.'),
          LegalListItem(
              'Suara',
              'audio sementara saat kamu memakai fitur dikte. Audio diproses untuk diubah menjadi teks dan tidak kami simpan sebagai rekaman.'),
        ]),
        LegalSubheading('3.2  Data yang terbentuk saat kamu memakai aplikasi'),
        LegalList(ordered: false, items: [
          LegalListItem(
              'Perangkat',
              'pengenal perangkat yang dibuat aplikasi (bukan IMEI atau nomor seri), model perangkat, versi sistem operasi, dan versi aplikasi.'),
          LegalListItem(
              'Aktivitas',
              'layar yang dibuka, langkah onboarding yang dilihat, interaksi dengan penawaran langganan, dan ekspor CV.'),
          LegalListItem(
              'Perkiraan lokasi',
              'kota dan negara yang diperkirakan dari alamat IP. Kami tidak meminta izin lokasi presisi (GPS).'),
          LegalListItem('Notifikasi', 'token perangkat untuk mengirim pemberitahuan.'),
          LegalListItem(
              'Pembelian',
              'produk yang dibeli, status langganan, dan riwayat transaksi. Nomor kartu dan data pembayaran penuh tidak pernah sampai ke kami; pembayaran diproses oleh Google Play atau App Store.'),
        ]),
        LegalSubheading('3.3  Data yang kami terima dari pihak lain'),
        LegalList(ordered: false, items: [
          LegalListItem('Google',
              'alamat email, nama, foto profil, dan pengenal akun saat kamu masuk dengan Google.'),
          LegalListItem('Google Play / App Store',
              'konfirmasi pembelian dan status pengembalian dana.'),
          LegalListItem('RevenueCat',
              'status hak akses langganan yang tersinkron dari toko aplikasi.'),
        ]),
        LegalSubheading('3.4  Data yang tidak kami ambil'),
        LegalParagraph(
          'Kami tidak mengakses kontak, SMS, kalender, riwayat panggilan, file di perangkat selain yang kamu pilih sendiri, atau lokasi GPS presisi. Mikrofon hanya aktif selama kamu menekan tombol dikte.',
        ),
      ],
    ),
    LegalSectionData(
      number: 4,
      label: 'Dasar hukum',
      title: 'Mengapa kami memproses data kamu',
      slideTitle: 'Kenapa kami memprosesnya',
      summary:
          'Setiap pemrosesan punya dasar hukum: perjanjian, persetujuan, kewajiban hukum, dan kepentingan sah. Untuk data sensitif kami minta persetujuan.',
      doodle: '${_kDoodle}legal_privacy_04.png',
      blocks: [
        LegalParagraph('Setiap pemrosesan punya dasar hukum menurut Pasal 20 UU PDP. Ringkasnya:'),
        LegalList(ordered: false, items: [
          LegalListItem('Membuat akun dan menyediakan layanan CV',
              'Dasar hukum: pelaksanaan perjanjian.'),
          LegalListItem('Menyimpan draf dan riwayat CV',
              'Dasar hukum: pelaksanaan perjanjian.'),
          LegalListItem('Menghasilkan dan menyunting CV dengan AI',
              'Dasar hukum: pelaksanaan perjanjian, dan persetujuan untuk data pribadi spesifik.'),
          LegalListItem('Memproses pembayaran dan kewajiban pajak',
              'Dasar hukum: pelaksanaan perjanjian dan kewajiban hukum.'),
          LegalListItem('Menjaga keamanan, mendeteksi penyalahgunaan, memperbaiki kesalahan',
              'Dasar hukum: kepentingan sah.'),
          LegalListItem('Analitik produk untuk memperbaiki aplikasi',
              'Dasar hukum: kepentingan sah, dengan hak menolak.'),
          LegalListItem('Iklan berhadiah', 'Dasar hukum: persetujuan.'),
          LegalListItem('Notifikasi push',
              'Dasar hukum: persetujuan, dapat dimatikan kapan saja.'),
          LegalListItem('Menanggapi permintaan hukum yang sah',
              'Dasar hukum: kewajiban hukum.'),
        ]),
        LegalParagraph(
          'Data pribadi spesifik. Tanggal lahir, jenis kelamin, foto, nilai akademik, dan riwayat karier dapat tergolong data pribadi yang bersifat spesifik menurut UU PDP. Untuk data seperti ini kami mengandalkan persetujuanmu yang diberikan saat kamu mengisi formulir, dan kamu dapat menariknya kapan saja. Menarik persetujuan tidak membatalkan pemrosesan yang sudah dilakukan, tetapi kami akan berhenti memproses data tersebut untuk tujuan yang kamu tolak.',
        ),
        LegalParagraph(
          'Menolak atau menarik persetujuan. Kalau kamu menolak pemrosesan yang menjadi syarat layanan, sebagian fitur tidak bisa dipakai — misalnya kami tidak bisa membuat CV tanpa data pengalamanmu. Kami akan menjelaskan konsekuensinya saat kamu meminta.',
        ),
      ],
    ),
    LegalSectionData(
      number: 5,
      label: 'AI',
      title: 'AI, dan apa yang terjadi pada tulisanmu',
      slideTitle: 'Tulisanmu dan AI',
      summary:
          'Vertex AI menyusun dan menyunting CV. Google Cloud tidak memakai datamu untuk melatih model publik, tapi kesalahan AI tetap mungkin.',
      doodle: '${_kDoodle}legal_privacy_05.png',
      blocks: [
        LegalParagraph(
          'Kami memakai Vertex AI dari Google Cloud (model Gemini) untuk menyusun CV, menyesuaikan CV dengan lowongan, dan mengekstrak informasi dari CV atau KHS.',
        ),
        LegalList(ordered: false, items: [
          LegalListItem(
              'Yang dikirim ke model',
              'data profil yang relevan dengan permintaan, termasuk nama, alamat email, nomor telepon, tanggal lahir, jenis kelamin, tautan foto profil, riwayat pendidikan dan pekerjaan, teks CV, serta deskripsi lowongan.'),
          LegalListItem(
              'Konsekuensinya',
              'data pribadi spesifik bisa ikut terkirim. Saat ini kami belum memisahkan nama dan kontak secara otomatis sebelum mengirim permintaan ke model. Kami mencantumkan ini secara terbuka karena kamu berhak tahu, bukan karena kami menganggapnya ideal.'),
          LegalListItem('Pelatihan model',
              'berdasarkan ketentuan Google Cloud untuk Vertex AI, konten yang kami kirim tidak dipakai untuk melatih model AI publik.'),
          LegalListItem(
              'Pencarian Google',
              'sebagian permintaan memakai fitur Google Search untuk mengambil konteks lowongan. Kueri turunan dari permintaanmu dapat dikirim ke Google Search dan dicatat dalam log hingga 3 hari. Fitur ini tidak dapat kami matikan per permintaan.'),
          LegalListItem('Cache',
              'hasil AI disimpan sementara paling lama 24 jam agar permintaan berulang tidak diproses ulang dari awal.'),
          LegalListItem(
              'Keputusan otomatis',
              'kami tidak memakai hasil AI untuk mengambil keputusan otomatis yang berdampak hukum atau signifikan terhadapmu, seperti menolak lamaran kerja. Semua hasil AI adalah saran yang harus kamu periksa.'),
          LegalListItem(
              'Kesalahan AI',
              'model bahasa bisa menghasilkan informasi yang keliru, termasuk mengarang pengalaman atau angka. Kamu bertanggung jawab memeriksa CV sebelum mengirimkannya ke perekrut.'),
        ]),
      ],
    ),
    LegalSectionData(
      number: 6,
      label: 'Pihak ketiga',
      title: 'Siapa lagi yang memproses data kamu',
      slideTitle: 'Siapa lagi yang ikut memproses',
      summary:
          'Firebase, Vertex AI, PostHog, RevenueCat, AdMob, dan ipapi.co memproses data atas instruksi kami, bukan untuk tujuan mereka sendiri.',
      doodle: '${_kDoodle}legal_privacy_06.png',
      blocks: [
        LegalParagraph(
          'Kami memakai penyedia layanan yang memproses data atas nama kami (prosesor). Mereka hanya boleh memproses data sesuai instruksi kami dan tidak boleh memakainya untuk tujuan sendiri.',
        ),
        LegalList(ordered: false, items: [
          LegalListItem(
              'Google Firebase (Authentication, Firestore, Cloud Storage, Cloud Messaging)',
              'Untuk apa: akun, basis data, berkas CV, notifikasi.\nData utama: identitas, profil, CV, token perangkat.'),
          LegalListItem('Google Cloud Vertex AI',
              'Untuk apa: pembuatan dan penyuntingan CV.\nData utama: profil, teks CV, deskripsi lowongan.'),
          LegalListItem('Google Cloud Storage',
              'Untuk apa: menyimpan foto profil dan berkas CV.\nData utama: foto, berkas PDF.'),
          LegalListItem('PostHog',
              'Untuk apa: analitik penggunaan.\nData utama: peristiwa layar, perangkat, judul lowongan yang dicari.'),
          LegalListItem('RevenueCat',
              'Untuk apa: mengelola status langganan.\nData utama: pengenal pengguna, produk, status pembelian.'),
          LegalListItem('Google AdMob',
              'Untuk apa: iklan berhadiah di versi gratis.\nData utama: pengenal iklan, interaksi iklan.'),
          LegalListItem('Google ML Kit',
              'Untuk apa: membaca teks dari gambar CV/KHS.\nData utama: gambar diproses di perangkat, tidak dikirim ke Google.'),
          LegalListItem('ipapi.co (Kloudend, Inc.)',
              'Untuk apa: memperkirakan kota/negara dari IP.\nData utama: alamat IP.'),
          LegalListItem('Google Sheets',
              'Untuk apa: menerima umpan balik yang kamu kirim.\nData utama: jenis masukan, kontak, isi pesan.'),
          LegalListItem('Pengenal suara sistem (Google/Apple)',
              'Untuk apa: mengubah ucapan menjadi teks.\nData utama: audio sementara.'),
        ]),
        LegalParagraph(
          'Yang tidak kami lakukan: kami tidak menjual data pribadi, tidak membagikan isi CV ke jaringan perekrut, dan tidak mengizinkan penyedia iklan membaca isi CV-mu.',
        ),
        LegalParagraph(
          'Tautan pihak ketiga. Aplikasi dapat membuka tautan ke situs lain, misalnya situs lowongan atau kebijakan toko aplikasi. Situs tersebut punya kebijakan privasi sendiri yang tidak kami kendalikan.',
        ),
      ],
    ),
    LegalSectionData(
      number: 7,
      label: 'Transfer internasional',
      title: 'Data yang keluar dari Indonesia',
      slideTitle: 'Data yang keluar dari Indonesia',
      summary:
          'Data disimpan di Amerika Serikat dan wilayah lain. Transfer mengikuti Pasal 56 UU PDP, dengan klausul kontraktual standar untuk EEA dan UK.',
      doodle: '${_kDoodle}legal_privacy_07.png',
      blocks: [
        LegalParagraph(
          'Sebagian besar data disimpan dan diproses di Amerika Serikat dan wilayah lain tempat Google Cloud, PostHog, RevenueCat, dan AdMob beroperasi.',
        ),
        LegalParagraph(
          'Dasar transfer mengikuti Pasal 56 UU PDP: kami memastikan penerima terikat perjanjian pemrosesan data yang memberi tingkat pelindungan setara, termasuk klausul kontraktual standar Uni Eropa (SCC) untuk pengguna di EEA dan UK.',
        ),
        LegalParagraph(
          'Risiko yang jujur: hukum negara lain dapat meminta akses data. Kami memilih penyedia yang menolak permintaan tanpa dasar hukum yang sah dan mempublikasikan laporan transparansi, tetapi kami tidak bisa menjanjikan bahwa permintaan tersebut tidak akan pernah terjadi.',
        ),
        LegalParagraph(
          'Kamu dapat meminta informasi lebih lanjut tentang pengamanan transfer melalui kontak privasi.',
        ),
      ],
    ),
    LegalSectionData(
      number: 8,
      label: 'Retensi',
      title: 'Berapa lama kami menyimpannya',
      slideTitle: 'Berapa lama kami menyimpannya',
      summary:
          'Cache AI maksimal 24 jam, log server 30 hari, analitik 12 bulan. Setelah itu data dihapus atau dimusnahkan.',
      doodle: '${_kDoodle}legal_privacy_08.png',
      blocks: [
        LegalList(ordered: false, items: [
          LegalListItem('Akun dan profil',
              'Selama akun aktif, dihapus saat akun dihapus.'),
          LegalListItem('CV tersimpan dan draf di server',
              'Sampai kamu hapus sendiri atau akun dihapus.'),
          LegalListItem('Berkas CV dan foto di penyimpanan objek',
              'Sampai kamu hapus sendiri atau akun dihapus.'),
          LegalListItem('Cache hasil AI', 'Maksimal 24 jam.'),
          LegalListItem('Catatan status pemrosesan', 'Maksimal 30 hari.'),
          LegalListItem('Log server', 'Maksimal 30 hari.'),
          LegalListItem('Data analitik', 'Maksimal 12 bulan.'),
          LegalListItem('Umpan balik yang kamu kirim', 'Maksimal 24 bulan.'),
          LegalListItem('Data transaksi dan pajak',
              '10 tahun, sesuai kewajiban hukum.'),
          LegalListItem('Data iklan dan langganan di sisi penyedia',
              'Mengikuti kebijakan penyedia masing-masing.'),
        ]),
        LegalParagraph(
          'Setelah masa simpan berakhir, kami menghapus atau memusnahkan data dan memberitahukannya kepadamu sesuai Pasal 45 UU PDP.',
        ),
        LegalCallout(
          'Yang masih perlu diperbaiki',
          'Draf yang tersimpan di server dan catatan penggunaan perangkat belum selalu ikut terhapus saat akun dihapus. Kami mencantumkan ini di matriks kepatuhan internal sebagai pekerjaan yang harus selesai sebelum rilis, dan tidak mengklaim sebaliknya di sini.',
        ),
      ],
    ),
    LegalSectionData(
      number: 9,
      label: 'Hak pengguna',
      title: 'Hak kamu',
      slideTitle: 'Hak kamu atas datamu',
      summary:
          'Kamu berhak mengakses, memperbaiki, menghapus, menarik persetujuan, dan mengadu ke Komdigi. Kami menjawab dalam 3×24 jam.',
      doodle: '${_kDoodle}legal_privacy_09.png',
      blocks: [
        LegalParagraph('Sebagai Subjek Data Pribadi, kamu berhak:'),
        LegalList(ordered: true, items: [
          LegalListItem(
              'Mendapat informasi tentang identitas kami, tujuan pemrosesan, dan pihak yang menerima data.',
              null),
          LegalListItem('Mengakses dan mendapat salinan data pribadimu.', null),
          LegalListItem(
              'Memperbaiki data yang tidak akurat — kami tindak lanjuti paling lambat 3 × 24 jam sejak permintaan diterima.',
              null),
          LegalListItem('Menghapus data dan berhenti berlangganan pemrosesan.', null),
          LegalListItem('Menarik persetujuan kapan saja.', null),
          LegalListItem('Membatasi atau menolak pemrosesan tertentu.', null),
          LegalListItem(
              'Memindahkan data yang kamu berikan dalam format yang dapat dibaca mesin.',
              null),
          LegalListItem(
              'Mengajukan keberatan atas pemrosesan berbasis kepentingan sah.', null),
          LegalListItem(
              'Mengadu ke lembaga pengawas pelindungan data pribadi di Indonesia, saat ini Kementerian Komunikasi dan Digital (Komdigi).',
              null),
        ]),
        LegalParagraph(
          'Cara meminta: kirim email ke cvfast-contact@gmail.com dengan subjek “Privasi CleverCV — [jenis permintaan]”. Kami akan meminta bukti identitas secukupnya untuk memastikan data tidak diberikan kepada orang yang salah.',
        ),
        LegalParagraph(
          'Waktu tanggapan: 3 × 24 jam untuk perbaikan data, dan paling lambat 14 hari kerja untuk permintaan lain. Kalau kami butuh waktu lebih, kami akan memberi tahu alasannya.',
        ),
        LegalParagraph(
          'Pengguna di EEA dan UK. Kamu juga berhak berdasarkan GDPR dan UK GDPR untuk mengakses, memperbaiki, menghapus, membatasi, memindahkan data, menolak pemrosesan, dan mengajukan keluhan ke otoritas pelindungan data di negara tempatmu tinggal. Kami menanggapi permintaan GDPR dalam 1 bulan. Kami tidak melakukan pengambilan keputusan otomatis yang berdampak signifikan terhadapmu.',
        ),
      ],
    ),
    LegalSectionData(
      number: 10,
      label: 'Keamanan',
      title: 'Bagaimana kami menjaga keamanan',
      slideTitle: 'Cara kami menjaganya',
      summary:
          'Enkripsi saat transit, akses terbatas, dan log. Kalau terjadi kebocoran, kami memberi tahu kamu paling lambat 3×24 jam.',
      doodle: '${_kDoodle}legal_privacy_10.png',
      blocks: [
        LegalList(ordered: false, items: [
          LegalListItem('Data berpindah melalui koneksi terenkripsi (TLS).', null),
          LegalListItem(
              'Data disimpan pada layanan yang mengenkripsi penyimpanan saat istirahat (encryption at rest).',
              null),
          LegalListItem(
              'Akses ke basis data dibatasi melalui aturan keamanan Firebase dan otentikasi server.',
              null),
          LegalListItem(
              'Hanya personel yang membutuhkan akses yang dapat membuka data produksi.',
              null),
          LegalListItem(
              'Kami mencatat aktivitas sistem untuk mendeteksi penyalahgunaan.', null),
        ]),
        LegalParagraph(
          'Kalau terjadi kegagalan pelindungan data, kami akan memberi tahu kamu dan lembaga pengawas secara tertulis paling lambat 3 × 24 jam sejak diketahui, sesuai Pasal 46 UU PDP, dan menjelaskan data apa yang terdampak serta langkah yang bisa kamu ambil.',
        ),
        LegalParagraph(
          'Peranmu: jaga kerahasiaan kata sandi, aktifkan kunci layar perangkat, dan jangan membagikan tautan CV yang bersifat pribadi. Kalau kamu menduga akunmu diambil alih, hubungi kami segera.',
        ),
      ],
    ),
    LegalSectionData(
      number: 11,
      label: 'Usia minimum',
      title: 'Pengguna di bawah 18 tahun',
      slideTitle: 'Kalau kamu di bawah 18',
      summary:
          'Minimal 13 tahun. Di bawah 18 tahun butuh izin orang tua atau wali, dan orang tua ikut bertanggung jawab.',
      doodle: '${_kDoodle}legal_privacy_11.png',
      blocks: [
        LegalList(ordered: false, items: [
          LegalListItem(
              'CleverCV ditujukan untuk pengguna berusia 13 tahun ke atas.', null),
          LegalListItem(
              'Jika kamu berusia di bawah 18 tahun, kamu hanya boleh memakai CleverCV dengan persetujuan orang tua atau wali, sesuai Pasal 25 UU PDP. Persetujuan itu mencakup pemrosesan data pribadi spesifik seperti tanggal lahir, foto, dan nilai akademik.',
              null),
          LegalListItem('Anak di bawah 13 tahun tidak boleh memakai layanan ini.', null),
          LegalListItem(
              'Di Uni Eropa, batas usia persetujuan digital adalah 16 tahun, kecuali hukum negara anggota menetapkannya lebih rendah, tidak kurang dari 13 tahun.',
              null),
          LegalListItem(
              'Jika kami mengetahui bahwa data anak di bawah 13 tahun dikumpulkan tanpa dasar yang sah, kami akan menghapusnya.',
              null),
        ]),
        LegalCallout(
          'Yang perlu diperbaiki',
          'Aplikasi belum memiliki gerbang verifikasi usia. Kami mencantumkannya sebagai penghalang rilis, bukan sebagai kontrol yang sudah berjalan.',
        ),
      ],
    ),
    LegalSectionData(
      number: 12,
      label: 'Versi dokumen',
      title: 'Perubahan, versi, dan kontak',
      slideTitle: 'Versi dan perubahan',
      summary:
          'Perubahan material kami beritahukan sebelum berlaku. Versi dan tanggal efektif selalu tampil di aplikasi.',
      doodle: '${_kDoodle}legal_privacy_12.png',
      blocks: [
        LegalList(ordered: false, items: [
          LegalListItem(
              'Setiap versi punya nomor dan tanggal berlaku. Versi saat ini: 1.0, berlaku 1 November 2026.',
              null),
          LegalListItem(
              'Perubahan material akan diberitahukan di aplikasi paling lambat 14 hari sebelum berlaku, kecuali perubahan yang diwajibkan hukum.',
              null),
          LegalListItem('Versi lama dapat diminta melalui kontak privasi.', null),
          LegalListItem(
              'Melanjutkan penggunaan setelah tanggal berlaku berarti kamu menerima versi terbaru. Kalau kamu tidak setuju, kamu dapat berhenti memakai layanan dan menghapus akun.',
              null),
        ]),
        LegalParagraph('Kontak: cvfast-contact@gmail.com'),
        LegalSubheading('Rujukan hukum'),
        LegalList(ordered: false, items: [
          LegalListItem(
              'UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi — peraturan.bpk.go.id/Details/229798/uu-no-27-tahun-2022',
              null),
          LegalListItem(
              'PP No. 33 Tahun 2026 tentang Peraturan Pelaksanaan UU PDP — berlaku 16 Januari 2027',
              null),
          LegalListItem(
              'UU No. 1 Tahun 2024 tentang Perubahan Kedua UU ITE — peraturan.bpk.go.id/Details/274494',
              null),
          LegalListItem(
              'UU No. 8 Tahun 1999 tentang Perlindungan Konsumen, Pasal 18', null),
        ]),
      ],
    ),
  ],
);

const LegalDocData kTermsDoc = LegalDocData(
  doc: CleverLegalDoc.terms,
  versionLine: 'Versi 1.0  ·  Berlaku 1 November 2026',
  sections: [
    LegalSectionData(
      number: 1,
      label: 'Ringkasan',
      title: 'Ringkasan',
      slideTitle: 'Sebelum kamu mulai',
      summary:
          'CleverCV alat bantu menulis CV, bukan agen rekrutmen. Kami tidak menjanjikan pekerjaan, dan AI bisa salah.',
      doodle: '${_kDoodle}legal_terms_01.png',
      blocks: [
        LegalList(ordered: false, items: [
          LegalListItem(
              'CleverCV adalah alat bantu menulis dan menyesuaikan CV dengan AI. Kami bukan agen rekrutmen, bukan perusahaan penempatan kerja, dan tidak menjanjikan pekerjaan.',
              null),
          LegalListItem(
              'Kamu memiliki isi CV-mu. Kami hanya memprosesnya untuk menjalankan layanan.',
              null),
          LegalListItem(
              'Sebagian fitur berbayar. Harga dan ketentuan pembelian ditampilkan di Google Play atau App Store sebelum kamu membayar.',
              null),
          LegalListItem(
              'AI bisa salah. Periksa setiap CV sebelum dikirim ke perekrut.', null),
          LegalListItem(
              'Kamu dapat menghapus akun kapan saja dari dalam aplikasi.', null),
        ]),
      ],
    ),
    LegalSectionData(
      number: 2,
      label: 'Definisi',
      title: 'Definisi',
      slideTitle: 'Istilah yang kami pakai',
      summary:
          'Layanan, Akun, Konten Kamu, Keluaran AI, Job Hunter Pass, dan Toko Aplikasi punya arti khusus di dokumen ini.',
      doodle: '${_kDoodle}legal_privacy_02.png',
      blocks: [
        LegalList(ordered: false, items: [
          LegalListItem('Layanan',
              'aplikasi CleverCV, situs, dan fitur yang kami sediakan.'),
          LegalListItem('Akun',
              'akses yang kamu buat dengan email, kata sandi, atau akun Google.'),
          LegalListItem('Konten Kamu',
              'teks, data, foto, dan berkas yang kamu masukkan, termasuk isi CV, riwayat pekerjaan, dan deskripsi lowongan.'),
          LegalListItem('Keluaran AI',
              'teks yang dihasilkan model bahasa berdasarkan permintaanmu.'),
          LegalListItem('Job Hunter Pass', 'paket akses berbayar dengan durasi tertentu.'),
          LegalListItem('Toko Aplikasi', 'Google Play Store atau Apple App Store.'),
        ]),
      ],
    ),
    LegalSectionData(
      number: 3,
      label: 'Akun',
      title: 'Akun dan kelayakan',
      slideTitle: 'Akun dan kelayakan',
      summary:
          'Minimal 13 tahun, data harus akurat, dan kamu menjaga kerahasiaan akunmu.',
      doodle: '${_kDoodle}legal_terms_01.png',
      blocks: [
        LegalList(ordered: true, items: [
          LegalListItem(
              'Kamu harus berusia minimal 13 tahun. Jika kamu berusia di bawah 18 tahun, kamu hanya boleh memakai Layanan dengan persetujuan orang tua atau wali, dan orang tua atau wali tersebut ikut bertanggung jawab atas penggunaanmu.',
              null),
          LegalListItem(
              'Kamu wajib memberikan informasi yang akurat dan menjaganya tetap benar. CV yang dibuat dari data palsu adalah tanggung jawabmu.',
              null),
          LegalListItem(
              'Satu orang sebaiknya menggunakan satu akun. Kamu bertanggung jawab menjaga kerahasiaan kata sandi dan perangkatmu.',
              null),
          LegalListItem(
              'Kamu bertanggung jawab atas semua aktivitas yang terjadi melalui Akunmu. Beri tahu kami segera jika mencurigai akses tanpa izin.',
              null),
          LegalListItem(
              'Kami dapat meminta verifikasi tambahan jika terdapat indikasi penyalahgunaan, penipuan, atau pelanggaran syarat ini.',
              null),
        ]),
      ],
    ),
    LegalSectionData(
      number: 4,
      label: 'Layanan',
      title: 'Layanan yang kami sediakan',
      slideTitle: 'Layanan yang kami sediakan',
      summary:
          'Menyusun, menyesuaikan, dan mengekspor CV — tanpa jaminan ketersediaan atau hasil seleksi kerja.',
      doodle: '${_kDoodle}legal_privacy_05.png',
      blocks: [
        LegalParagraph('CleverCV membantu kamu:'),
        LegalList(ordered: false, items: [
          LegalListItem(
              'menyusun CV dari data profil, impor CV lama, atau unggahan transkrip;', null),
          LegalListItem('menyesuaikan CV dengan deskripsi lowongan tertentu;', null),
          LegalListItem('memilih templat dan mengekspor CV ke PDF;', null),
          LegalListItem('menyimpan draf dan riwayat CV;', null),
          LegalListItem('membeli akses tambahan melalui Job Hunter Pass.', null),
        ]),
        LegalSubheading('Yang tidak kami janjikan:'),
        LegalList(ordered: false, items: [
          LegalListItem(
              'ketersediaan tanpa gangguan. Kami dapat melakukan pemeliharaan, dan fitur dapat berubah atau dihentikan;',
              null),
          LegalListItem('hasil seleksi kerja dalam bentuk apa pun;', null),
          LegalListItem(
              'bahwa Keluaran AI bebas dari kesalahan atau cocok untuk posisi tertentu;',
              null),
          LegalListItem('bahwa templat tertentu akan tersedia selamanya.', null),
        ]),
        LegalParagraph(
          'Fitur uji coba. Sebagian fitur dapat ditandai sebagai beta. Fitur beta bisa berubah atau dihentikan tanpa pemberitahuan panjang, dan kami akan berusaha memberi tahu sebelum menghentikannya secara permanen.',
        ),
      ],
    ),
    LegalSectionData(
      number: 5,
      label: 'AI',
      title: 'AI dan Keluaran AI',
      slideTitle: 'AI dan Keluaran AI',
      summary:
          'Keluaran AI bisa salah dan bukan nasihat profesional. Periksa setiap hasil sebelum dipakai.',
      doodle: '${_kDoodle}legal_privacy_01.png',
      blocks: [
        LegalList(ordered: true, items: [
          LegalListItem(
              'Keluaran AI dihasilkan secara otomatis dan bisa salah, termasuk mengarang pengalaman, angka, atau sertifikasi. Kamu wajib memeriksa dan menyuntingnya sebelum digunakan.',
              null),
          LegalListItem(
              'Keluaran AI bukan nasihat hukum, pajak, imigrasi, atau karier profesional. Untuk keputusan penting, konsultasikan dengan manusia yang kompeten.',
              null),
          LegalListItem(
              'Kami tidak menggunakan hasil AI untuk membuat keputusan otomatis yang berdampak hukum terhadapmu, misalnya menolak akses atau menetapkan skor kelayakan kerja.',
              null),
          LegalListItem(
              'Kamu tidak boleh mengandalkan CleverCV sebagai satu-satunya sumber kebenaran atas riwayat hidupmu. Data yang kamu masukkan harus dapat kamu buktikan jika perekrut memintanya.',
              null),
          LegalListItem(
              'Kami dapat membatasi jumlah permintaan AI per akun untuk menjaga kestabilan layanan dan mencegah penyalahgunaan.',
              null),
        ]),
      ],
    ),
    LegalSectionData(
      number: 6,
      label: 'Langganan',
      title: 'Langganan, pembayaran, dan pengembalian dana',
      slideTitle: 'Langganan dan dana kembali',
      summary:
          'Harga tampil di Google Play atau App Store. Pembatalan lewat toko. Hakmu menurut hukum Indonesia tetap berlaku.',
      doodle: '${_kDoodle}legal_terms_06.png',
      blocks: [
        LegalList(ordered: true, items: [
          LegalListItem('Harga',
              'Harga Job Hunter Pass ditampilkan di Toko Aplikasi sebelum pembelian, dalam mata uang yang berlaku di akunmu. Kami tidak menetapkan atau menagih pembayaran secara langsung.'),
          LegalListItem('Penagihan',
              'Pembayaran diproses oleh Google Play atau Apple App Store sesuai ketentuan mereka. Langganan berulang diperpanjang otomatis sampai kamu membatalkannya melalui Toko Aplikasi, paling lambat sesuai tenggat yang ditetapkan toko (umumnya 24 jam sebelum periode berikutnya).'),
          LegalListItem('Pembatalan',
              'Kamu dapat membatalkan kapan saja melalui pengaturan langganan di Toko Aplikasi. Pembatalan menghentikan perpanjangan berikutnya; akses tetap berjalan sampai akhir periode yang sudah dibayar.'),
          LegalListItem('Pengembalian dana',
              'Permintaan pengembalian dana diajukan melalui Toko Aplikasi sesuai kebijakan mereka. Hakmu menurut hukum Indonesia tetap berlaku dan tidak dikurangi oleh syarat ini, termasuk hak atas barang atau jasa yang tidak sesuai dengan yang dijanjikan.'),
          LegalListItem('Perubahan harga',
              'Kami dapat mengubah harga untuk periode berikutnya. Perubahan tidak berlaku surut dan akan ditampilkan di Toko Aplikasi sebelum kamu membayar.'),
          LegalListItem('Penghapusan akun dengan langganan aktif',
              'Menghapus akun akan menghilangkan akses ke sisa periode yang sudah dibayar. Aplikasi akan memperingatkanmu sebelum melanjutkan. Pengembalian dana mengikuti kebijakan Toko Aplikasi dan hukum yang berlaku.'),
        ]),
      ],
    ),
    LegalSectionData(
      number: 7,
      label: 'Konten Kamu',
      title: 'Konten Kamu',
      slideTitle: 'Konten Kamu',
      summary:
          'Kamu tetap pemilik isi CV-mu. Kami hanya memprosesnya untuk menjalankan layanan.',
      doodle: '${_kDoodle}legal_privacy_03.png',
      blocks: [
        LegalParagraph(
          'Kamu tetap memiliki Konten Kamu. Kami tidak mengklaim kepemilikan atas isi CV, riwayat pekerjaan, atau berkas yang kamu unggah.',
        ),
        LegalList(ordered: true, items: [
          LegalListItem('Lisensi terbatas',
              'Kamu memberi kami lisensi non-eksklusif untuk menyimpan, menyalin, mengirim ke penyedia pemrosesan, dan menampilkan Konten Kamu hanya untuk menjalankan Layanan. Lisensi ini berakhir saat kamu menghapus konten atau akun, kecuali salinan yang wajib kami simpan menurut hukum.'),
          LegalListItem('Jaminan hak',
              'Kamu menyatakan bahwa kamu berhak atas Konten Kamu dan bahwa memasukkannya tidak melanggar hak orang lain. Jangan mengunggah CV, transkrip, atau data pribadi orang lain tanpa izin mereka.'),
          LegalListItem('Batas penggunaan',
              'Kami tidak memakai isi CV-mu untuk melatih model AI publik dan tidak menjualnya.'),
          LegalListItem('Penyimpanan',
              'Kamu bertanggung jawab menyimpan salinan CV yang penting. Kami bukan layanan pencadangan dan tidak menjamin pemulihan data yang telah kamu hapus.'),
        ]),
      ],
    ),
    LegalSectionData(
      number: 8,
      label: 'Penggunaan dilarang',
      title: 'Penggunaan yang dilarang',
      slideTitle: 'Penggunaan yang dilarang',
      summary:
          'Data palsu, rekayasa balik, scraping, dan penyalahgunaan lain dapat berujung pada penangguhan akun.',
      doodle: '${_kDoodle}legal_privacy_11.png',
      blocks: [
        LegalParagraph('Kamu tidak boleh:'),
        LegalList(ordered: false, items: [
          LegalListItem('melanggar hukum, termasuk UU ITE dan UU PDP;', null),
          LegalListItem(
              'membuat CV atau dokumen dengan data palsu, ijazah palsu, atau identitas orang lain;',
              null),
          LegalListItem('mengunggah data pribadi orang lain tanpa persetujuan mereka;', null),
          LegalListItem('menyalin, menjual, atau melisensikan ulang Layanan atau templat kami;', null),
          LegalListItem(
              'melakukan rekayasa balik, mengakses kode sumber, atau mencoba melewati pembatasan berbayar;',
              null),
          LegalListItem(
              'mengotomatiskan akses secara berlebihan, mengambil data secara massal (scraping), atau membebani server;',
              null),
          LegalListItem('mengunggah malware atau kode berbahaya;', null),
          LegalListItem(
              'menggunakan Layanan untuk spam, penipuan, atau menyamar sebagai pihak lain;',
              null),
          LegalListItem('mengganggu keamanan atau integritas Layanan.', null),
        ]),
        LegalParagraph(
          'Pelanggaran dapat menyebabkan penangguhan atau penghentian akun sesuai bagian 10.',
        ),
      ],
    ),
    LegalSectionData(
      number: 9,
      label: 'Kekayaan intelektual',
      title: 'Kekayaan intelektual',
      slideTitle: 'Kekayaan intelektual',
      summary:
          'Aplikasi, templat, dan maskot milik Clever Labs. Masukan yang kamu kirim kami pakai untuk memperbaiki layanan.',
      doodle: '${_kDoodle}legal_privacy_02.png',
      blocks: [
        LegalList(ordered: true, items: [
          LegalListItem(
              'Aplikasi, kode, desain antarmuka, maskot, ilustrasi, dan templat CV adalah milik Clever Labs dan dilindungi hukum.',
              null),
          LegalListItem(
              'Kami memberimu lisensi terbatas, tidak dapat dialihkan, dan tidak eksklusif untuk memakai Layanan sesuai syarat ini. Lisensi ini berhenti jika akunmu ditutup.',
              null),
          LegalListItem('Kamu tidak boleh menggunakan merek atau logo kami tanpa izin tertulis.', null),
          LegalListItem(
              'Masukan. Jika kamu mengirim saran atau laporan, kamu mengizinkan kami memakainya untuk memperbaiki Layanan tanpa kewajiban membayar. Kami tidak akan mempublikasikan identitasmu tanpa izin.',
              null),
        ]),
      ],
    ),
    LegalSectionData(
      number: 10,
      label: 'Penangguhan akun',
      title: 'Penangguhan, penghentian, dan penghapusan akun',
      slideTitle: 'Penangguhan dan penghapusan',
      summary:
          'Kamu dapat menghapus akun kapan saja; penangguhan tetap mendapat alasan dan kesempatan keberatan.',
      doodle: '${_kDoodle}legal_privacy_12.png',
      blocks: [
        LegalList(ordered: true, items: [
          LegalListItem(
              'Kamu dapat berhenti kapan saja. Hapus akun melalui menu profil di aplikasi, atau minta melalui kontak di bawah. Penghapusan mengikuti Kebijakan Privasi.',
              null),
          LegalListItem(
              'Kami dapat menangguhkan Akun jika ada indikasi pelanggaran berat, penipuan, ancaman keamanan, atau kewajiban hukum. Kecuali keadaan mendesak atau diwajibkan hukum, kami akan: memberi tahu alasan penangguhan; memberi kesempatan untuk memperbaiki dalam waktu yang wajar; menjelaskan cara mengajukan keberatan.',
              null),
          LegalListItem(
              'Penghentian Layanan. Jika kami menghentikan Layanan secara keseluruhan, kami akan memberi pemberitahuan paling lambat 30 hari sebelumnya dan, bila memungkinkan, membantumu mengekspor CV. Hak atas sisa periode berbayar diselesaikan sesuai hukum yang berlaku.',
              null),
          LegalListItem(
              'Kami tidak menghapus Akun hanya karena kamu menyampaikan keluhan atau meminta hak privasimu.',
              null),
        ]),
      ],
    ),
    LegalSectionData(
      number: 11,
      label: 'Batas tanggung jawab',
      title: 'Batas tanggung jawab',
      slideTitle: 'Kalau ada masalah',
      summary:
          'Layanan disediakan sebagaimana adanya, tetapi kami tidak membatasi tanggung jawab atas kelalaian berat atau hak konsumen.',
      doodle: '${_kDoodle}legal_terms_11.png',
      blocks: [
        LegalList(ordered: true, items: [
          LegalListItem(
              'Layanan disediakan sebagaimana adanya. Sejauh diizinkan hukum, kami tidak menjamin bahwa Layanan akan selalu tersedia, bebas kesalahan, atau sesuai dengan kebutuhan tertentu.',
              null),
          LegalListItem(
              'Kami tidak bertanggung jawab atas keputusan perekrut, hasil seleksi, atau kerugian yang timbul dari isi CV yang kamu buat atau setujui.',
              null),
          LegalListItem(
              'Yang tidak kami batasi. Tidak ada bagian dari syarat ini yang membatasi tanggung jawab kami atas: kerugian yang timbul dari kesengajaan atau kelalaian berat kami; kematian atau cedera badan; penipuan; hak konsumen yang tidak dapat dikesampingkan menurut UU No. 8 Tahun 1999.',
              null),
          LegalListItem(
              'Jika kami lalai menjalankan Layanan sesuai perjanjian, kami bertanggung jawab atas kerugian langsung yang wajar dan dapat dibuktikan, sejauh diizinkan hukum.',
              null),
          LegalListItem(
              'Kamu bertanggung jawab atas kerugian yang timbul karena kamu memberikan data yang melanggar hak orang lain atau memakai Layanan secara melanggar hukum.',
              null),
        ]),
      ],
    ),
    LegalSectionData(
      number: 12,
      label: 'Hukum yang berlaku',
      title: 'Hukum yang berlaku dan penyelesaian sengketa',
      slideTitle: 'Hukum dan sengketa',
      summary:
          'Diatur hukum Indonesia — musyawarah dulu 30 hari, lalu BPSK atau pengadilan.',
      doodle: '${_kDoodle}legal_privacy_04.png',
      blocks: [
        LegalList(ordered: true, items: [
          LegalListItem('Syarat ini diatur oleh hukum Republik Indonesia.', null),
          LegalListItem(
              'Sebelum berperkara, kami memintamu menghubungi kami lebih dulu di cvfast-contact@gmail.com agar sengketa dapat diselesaikan secara musyawarah dalam waktu 30 hari.',
              null),
          LegalListItem(
              'Jika tidak tercapai kesepakatan, kamu dapat menggunakan mekanisme penyelesaian sengketa konsumen, termasuk Badan Penyelesaian Sengketa Konsumen (BPSK) atau pengadilan yang berwenang di Indonesia, sesuai hakmu sebagai konsumen.',
              null),
          LegalListItem(
              'Bahasa. Versi Bahasa Indonesia adalah versi yang mengikat. Terjemahan, jika tersedia, hanya untuk kemudahan.',
              null),
          LegalListItem(
              'Keterpisahan. Jika satu ketentuan dinyatakan tidak sah, ketentuan lain tetap berlaku.',
              null),
          LegalListItem(
              'Perubahan syarat. Kami dapat memperbarui syarat ini. Perubahan material diberitahukan paling lambat 14 hari sebelum berlaku. Melanjutkan penggunaan berarti kamu menerima versi baru; jika tidak setuju, kamu dapat berhenti dan menghapus akun.',
              null),
        ]),
      ],
    ),
    LegalSectionData(
      number: 13,
      label: 'Kontak',
      title: 'Kontak',
      slideTitle: 'Kontak',
      summary:
          'Clever Labs — cvfast-contact@gmail.com. Gunakan subjek email yang jelas.',
      doodle: '${_kDoodle}legal_privacy_06.png',
      blocks: [
        LegalParagraph('Clever Labs — pengelola CleverCV'),
        LegalParagraph('Email: cvfast-contact@gmail.com'),
        LegalParagraph(
          'Untuk pertanyaan hukum, privasi, atau keberatan atas penangguhan akun, gunakan subjek email yang jelas agar permintaanmu cepat sampai ke orang yang tepat.',
        ),
        LegalSubheading('Rujukan hukum'),
        LegalList(ordered: false, items: [
          LegalListItem(
              'UU No. 8 Tahun 1999 tentang Perlindungan Konsumen, khususnya Pasal 18 tentang klausula baku',
              null),
          LegalListItem('UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi', null),
          LegalListItem('UU No. 1 Tahun 2024 tentang Perubahan Kedua atas UU ITE', null),
          LegalListItem(
              'Kitab Undang-Undang Hukum Perdata, Pasal 1320 dan Pasal 1338 tentang syarat sah dan kekuatan perjanjian',
              null),
        ]),
      ],
    ),
  ],
);

LegalDocData legalDocData(CleverLegalDoc doc) =>
    doc == CleverLegalDoc.privacy ? kPrivacyDoc : kTermsDoc;
