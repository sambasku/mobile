/// Kumpulan string UI untuk editor & renderer Markdown.
///
/// Package tidak bergantung pada `AppLocalizations`; host app mengisi nilai
/// dari ARB masing-masing, sementara default bahasa Indonesia tersedia agar
/// test package bisa berjalan mandiri.
class SambaskuMarkdownStrings {
  const SambaskuMarkdownStrings({
    this.editorTitle = 'Tulis teks',
    this.editorHint = 'Tulis isi di sini...',
    this.editorDone = 'Selesai',
    this.editorPreview = 'Pratinjau',
    this.editorWrite = 'Tulis',
    this.editorEmptyPreview = 'Belum ada isi untuk ditampilkan.',
    this.editorUndo = 'Urungkan',
    this.editorRedo = 'Ulangi',
    this.editorBold = 'Tebal',
    this.editorItalic = 'Miring',
    this.editorStrike = 'Coret',
    this.editorHeading = 'Judul',
    this.editorHeadingPick = 'Pilih tingkat judul',
    this.editorHeading1 = 'Judul 1',
    this.editorHeading2 = 'Judul 2',
    this.editorHeading3 = 'Judul 3',
    this.editorList = 'Daftar',
    this.editorListPick = 'Pilih jenis daftar',
    this.editorListBullet = 'Daftar poin',
    this.editorListOrdered = 'Daftar nomor',
    this.editorTable = 'Tabel',
    this.editorTableCol1 = 'Kolom 1',
    this.editorTableCol2 = 'Kolom 2',
    this.editorTableRows = 'Baris',
    this.editorTableColumns = 'Kolom',
    this.editorTableAddRow = 'Tambah baris',
    this.editorTableRemoveRow = 'Hapus baris',
    this.editorTableAddCol = 'Tambah kolom',
    this.editorTableRemoveCol = 'Hapus kolom',
    this.editorTableApply = 'Terapkan tabel',
    this.editorTableEdit = 'Ubah tabel',
    this.editorTableRemove = 'Hapus tabel',
    this.editorTableSizeBuilder,
    this.editorQuote = 'Kutipan',
    this.editorCode = 'Kode',
    this.editorHr = 'Garis pemisah',
    this.editorLink = 'Tautan',
    this.editorLinkSheetTitle = 'Sisipkan tautan',
    this.editorLinkEditTitle = 'Ubah tautan',
    this.editorLinkLabel = 'Label tautan',
    this.editorLinkLabelHint = 'Teks yang tampil',
    this.editorLinkUrl = 'URL (https)',
    this.editorLinkUrlHint = 'https://contoh.com',
    this.editorLinkInvalid = 'Masukkan alamat https yang valid',
    this.editorLinkInsert = 'Sisipkan',
    this.editorLinkSave = 'Simpan',
    this.editorLinkEdit = 'Ubah tautan',
    this.editorLinkRemove = 'Hapus tautan',
    this.editorImage = 'Gambar',
    this.editorImageAlt = 'Gambar',
    this.editorImageEditTitle = 'Ubah gambar',
    this.editorImageAltLabel = 'Teks alternatif',
    this.editorImageSaveAlt = 'Simpan teks',
    this.editorImageReplace = 'Ganti gambar',
    this.editorImageEdit = 'Ubah gambar',
    this.editorImageRemove = 'Hapus gambar',
    this.editorUploadFailed = 'Gagal mengunggah gambar',
    this.editorExitConfirmTitle = 'Keluar dari editor?',
    this.editorExitConfirmBody = 'Isi yang kamu tulis disimpan sebagai draf.',
    this.editorExitSave = 'Keluar dan simpan draf',
    this.editorExitStay = 'Tetap di editor',
    this.editorExitDiscardConfirmBody =
        'Perubahan belum terkirim dan akan hilang.',
    this.editorExitDiscard = 'Buang',
    this.editorExitContinueWriting = 'Lanjut tulis',
    this.commonCancel = 'Batal',
    this.commonPaste = 'Tempel',
    this.commonClipboardEmpty = 'Papan klip kosong',
    this.linkChipFallback = 'Tautan',
    this.linkChipSemantics = 'Buka tautan',
    this.imagePreviewSemantics = 'Lihat gambar',
    this.fieldEmptyHint = 'Ketuk untuk menulis',
  });

  final String editorTitle;
  final String editorHint;
  final String editorDone;
  final String editorPreview;
  final String editorWrite;
  final String editorEmptyPreview;
  final String editorUndo;
  final String editorRedo;
  final String editorBold;
  final String editorItalic;
  final String editorStrike;
  final String editorHeading;
  final String editorHeadingPick;
  final String editorHeading1;
  final String editorHeading2;
  final String editorHeading3;
  final String editorList;
  final String editorListPick;
  final String editorListBullet;
  final String editorListOrdered;
  final String editorTable;
  final String editorTableCol1;
  final String editorTableCol2;
  final String editorTableRows;
  final String editorTableColumns;
  final String editorTableAddRow;
  final String editorTableRemoveRow;
  final String editorTableAddCol;
  final String editorTableRemoveCol;
  final String editorTableApply;
  final String editorTableEdit;
  final String editorTableRemove;
  final String Function(int rows, int cols)? editorTableSizeBuilder;
  final String editorQuote;
  final String editorCode;
  final String editorHr;
  final String editorLink;
  final String editorLinkSheetTitle;
  final String editorLinkEditTitle;
  final String editorLinkLabel;
  final String editorLinkLabelHint;
  final String editorLinkUrl;
  final String editorLinkUrlHint;
  final String editorLinkInvalid;
  final String editorLinkInsert;
  final String editorLinkSave;
  final String editorLinkEdit;
  final String editorLinkRemove;
  final String editorImage;
  final String editorImageAlt;
  final String editorImageEditTitle;
  final String editorImageAltLabel;
  final String editorImageSaveAlt;
  final String editorImageReplace;
  final String editorImageEdit;
  final String editorImageRemove;
  final String editorUploadFailed;
  final String editorExitConfirmTitle;
  final String editorExitConfirmBody;
  final String editorExitSave;
  final String editorExitStay;
  final String editorExitDiscardConfirmBody;
  final String editorExitDiscard;
  final String editorExitContinueWriting;
  final String commonCancel;
  final String commonPaste;
  final String commonClipboardEmpty;
  final String linkChipFallback;
  final String linkChipSemantics;
  final String imagePreviewSemantics;
  final String fieldEmptyHint;

  String tableSize(int rows, int cols) =>
      editorTableSizeBuilder?.call(rows, cols) ?? '${rows}x$cols';
}
