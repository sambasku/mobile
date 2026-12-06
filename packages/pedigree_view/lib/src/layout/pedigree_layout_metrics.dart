/// Lebar kartu. Foto memenuhi lebar ini.
const double kPedigreeNodeWidth = 104;

/// Tinggi foto. Rasio 1:1 dengan lebar kartu.
const double kPedigreePhotoHeight = kPedigreeNodeWidth;

/// Lebar foto = lebar kartu, supaya garis pasangan menempel tepi kartu.
const double kPedigreeAvatarOuterSize = kPedigreeNodeWidth;

/// Celah antar dua orang dalam satu perkawinan. Cukup untuk garis nikah
/// dan garis cerai kelihatan. Saudara tetap lebih rapat.
const double kPedigreeSpouseGap = 16;

/// Jarak antar kartu saudara kandung (satu unit orang tua yang sama).
const double kPedigreeSiblingGap = 12;

/// Jarak antar kelompok anak dari unit ortu berbeda (mis. saudara tiri, ibu beda).
const double kPedigreeParentUnitGap = 32;

/// Jarak antar cabang keluarga (sepupu). Harus lebih lebar dari [kPedigreeParentUnitGap].
const double kPedigreeCousinFamilyGap = 56;

/// Sisi foto yang dipakai placeholder LOD (zoom jauh).
const double kPedigreeAvatarSize = kPedigreePhotoHeight;

const double kPedigreeAvatarBandHeight = kPedigreePhotoHeight;

/// Padding kiri-kanan isi kartu supaya teks tidak menempel tepi.
const double kPedigreeLabelPaddingH = 8;

/// Padding atas (di bawah foto) dan bawah (di atas garis aksen) isi kartu.
const double kPedigreeContentPaddingV = 4;

/// Sudut kartu.
const double kPedigreePersonCardRadius = 8;

/// Satu baris nama.
const double kPedigreePrimaryLabelHeight = 16;

/// Jarak antara nama dan baris usia/tanggal.
const double kPedigreeLabelGap = 2;

/// Satu baris: usia di kiri, tanggal lahir di kanan.
const double kPedigreeMetaRowHeight = 16;

/// Garis warna di dasar kartu.
const double kPedigreeAccentStripeHeight = 3;

/// Tinggi blok konten dari [PedigreeDefaultNodeCard].
/// Harus selaras dengan widget supaya ujung garis menempel kartu.
const double kPedigreeNodeContentHeight =
    kPedigreeAvatarBandHeight +
    kPedigreeContentPaddingV +
    kPedigreePrimaryLabelHeight +
    kPedigreeLabelGap +
    kPedigreeMetaRowHeight +
    kPedigreeContentPaddingV +
    kPedigreeAccentStripeHeight;

const double kPedigreeNodeHeight = kPedigreeNodeContentHeight;

/// Ketebalan garis relasi (tegak/horizontal) di kanvas.
const double kPedigreeEdgeStrokeWidth = 1;

/// Garis jalur keturunan aktif (lebih tebal dari garis biasa).
const double kPedigreeActiveEdgeStrokeWidth = 1.25;

/// Tinggi satu tombol toolbar (tambah, edit, hapus).
const double kPedigreeNodeActionSize = 28;

/// Jarak antara bawah tombol toolbar dan avatar.
const double kPedigreeNodeActionsGap = 8;
