/// Foto orang di kartu node.
const double kPedigreeAvatarSize = 44;

/// Ring seleksi di luar foto.
const double kPedigreeAvatarSelectionRing = 2;

/// Foto plus ring. Kartu lebih lebar dari ini; foto duduk di tengah.
const double kPedigreeAvatarOuterSize =
    kPedigreeAvatarSize + kPedigreeAvatarSelectionRing * 2;

/// Lebar kartu. Lebih lebar dari foto supaya nama dua baris dan tahun
/// lahir-mati terbaca. Foto tetap di tengah.
const double kPedigreeNodeWidth = 104;

/// Jarak antara tepi foto dan ring supaya konten tidak menempel border.
const double kPedigreeAvatarSelectionGap = 3;

const double kPedigreeAvatarBandHeight = kPedigreeAvatarOuterSize;

const double kPedigreeLabelGap = 2;

/// Sudut container nama, tanggal lahir, dan umur.
const double kPedigreePersonCardRadius = 6;

/// Dua baris nama, sekitar 12px.
const double kPedigreePrimaryLabelHeight = 28;

/// Satu baris tahun lahir-mati.
const double kPedigreeSecondaryLabelHeight = 16;

/// Tinggi blok konten (avatar + label) dari [PedigreeDefaultNodeCard].
/// Harus selaras dengan widget supaya ujung garis menempel kartu.
const double kPedigreeNodeContentHeight =
    kPedigreeAvatarBandHeight +
    kPedigreeLabelGap +
    kPedigreePrimaryLabelHeight +
    kPedigreeSecondaryLabelHeight;

const double kPedigreeNodeHeight = kPedigreeNodeContentHeight;

/// Ketebalan garis relasi (tegak/horizontal) di kanvas.
const double kPedigreeEdgeStrokeWidth = 1;

/// Garis jalur keturunan aktif (lebih tebal dari garis biasa).
const double kPedigreeActiveEdgeStrokeWidth = 1.25;

/// Tinggi satu tombol toolbar (tambah, edit, hapus).
const double kPedigreeNodeActionSize = 28;

/// Jarak antara bawah tombol toolbar dan avatar.
const double kPedigreeNodeActionsGap = 8;
