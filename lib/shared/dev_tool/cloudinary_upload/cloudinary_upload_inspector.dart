import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/network_providers.dart';
import '../../widgets/simple_list.dart';
import '../dev_tool_inspector.dart';
import '../dev_tool_list_section.dart';

/// Uji unggah foto privat Bejelujor (Cloudinary, type=authenticated) lewat
/// endpoint dev API. Hanya staging; endpoint tidak ada di production.
class CloudinaryUploadInspector extends DevToolInspector {
  @override
  Color get color => const Color(0xFF3448C5);

  @override
  String get description => 'Uji unggah foto privat Bejelujor';

  @override
  IconData get icon => FLucideIcons.cloudUpload;

  @override
  String get name => 'Cloudinary Upload';

  @override
  Widget buildPage(BuildContext context) => const _CloudinaryUploadPage();
}

const _basePath = '/api/v1/bejelujor/dev/cloudinary/uploads';

/// Spec Bejelujor: sisi terpanjang 1024 px, JPEG kualitas 90.
const _maxSide = 1024.0;
const _jpegQuality = 90;

class _UploadResult {
  _UploadResult({
    required this.id,
    required this.publicId,
    required this.bytes,
    required this.width,
    required this.height,
    required this.format,
    required this.downloadUrl,
  });

  factory _UploadResult.fromJson(Map<String, dynamic> json) => _UploadResult(
    id: json['id'] as String,
    publicId: json['public_id'] as String,
    bytes: (json['bytes'] as num).toInt(),
    width: (json['width'] as num).toInt(),
    height: (json['height'] as num).toInt(),
    format: json['format'] as String,
    downloadUrl: json['download_url'] as String,
  );

  final String id;
  final String publicId;
  final int bytes;
  final int width;
  final int height;
  final String format;
  String downloadUrl;
}

class _CloudinaryUploadPage extends ConsumerStatefulWidget {
  const _CloudinaryUploadPage();

  @override
  ConsumerState<_CloudinaryUploadPage> createState() =>
      _CloudinaryUploadPageState();
}

class _CloudinaryUploadPageState extends ConsumerState<_CloudinaryUploadPage> {
  final _picker = ImagePicker();
  final List<_UploadResult> _results = [];
  bool _busy = false;
  String? _sizeInfo;
  String? _error;

  Dio get _dio => ref.read(dioProvider);

  String _kb(int bytes) => '${(bytes / 1024).toStringAsFixed(1)} KB';

  String _describeError(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['error_code'] != null) {
        return 'HTTP ${e.response?.statusCode} ${data['error_code']}: '
            '${data['message'] ?? ''}';
      }
      return 'HTTP ${e.response?.statusCode ?? '-'} ${e.type.name}';
    }
    return e.toString();
  }

  Future<void> _pickAndUpload() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final originalBytes = await File(picked.path).length();
      final Uint8List? jpeg = await FlutterImageCompress.compressWithFile(
        picked.path,
        quality: _jpegQuality,
        minWidth: _maxSide.round(),
        minHeight: _maxSide.round(),
        format: CompressFormat.jpeg,
      );
      if (jpeg == null || jpeg.isEmpty) {
        throw StateError('Kompres JPEG gagal');
      }
      if (mounted) {
        setState(() {
          _sizeInfo =
              'Hasil pilih ${_kb(originalBytes)} -> kompres ${_kb(jpeg.length)}';
        });
      }
      final res = await _dio.post<Map<String, dynamic>>(
        _basePath,
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(jpeg, filename: 'devtool.jpg'),
        }),
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          headers: {Headers.contentTypeHeader: null},
        ),
      );
      final data = res.data?['data'] as Map<String, dynamic>?;
      if (data == null) throw StateError('Respons tanpa data');
      if (mounted) {
        setState(() => _results.insert(0, _UploadResult.fromJson(data)));
      }
    } catch (e) {
      if (mounted) setState(() => _error = _describeError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refreshUrl(_UploadResult item) async {
    setState(() => _error = null);
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_basePath/${item.id}/url',
        queryParameters: {'format': item.format},
      );
      final url = (res.data?['data'] as Map?)?['download_url'] as String?;
      if (url != null && mounted) setState(() => item.downloadUrl = url);
    } catch (e) {
      if (mounted) setState(() => _error = _describeError(e));
    }
  }

  Future<void> _delete(_UploadResult item) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                FTile(
                  title: const Text('Hapus dari Cloudinary?'),
                  subtitle: Text(item.publicId),
                ),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    variant: FButtonVariant.destructive,
                    onPress: () => Navigator.of(sheetContext).pop(true),
                    child: const Text('Hapus'),
                  ),
                ),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    onPress: () => Navigator.of(sheetContext).pop(false),
                    child: const Text('Batal'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _error = null);
    try {
      await _dio.delete<void>('$_basePath/${item.id}');
      if (mounted) setState(() => _results.remove(item));
    } catch (e) {
      if (mounted) setState(() => _error = _describeError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final sizeInfo = _sizeInfo;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const Text(
          'Pilih foto, dikecilkan ke 1024 px JPEG q90, lalu diunggah ke '
          'bejelujor/_devtool/{userId}/ (type=authenticated). Wajib login. '
          'Preview memakai link unduh 10 menit.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const Gap(12),
        FButton(
          onPress: _busy ? null : _pickAndUpload,
          prefix: _busy ? const FCircularProgress() : null,
          child: Text(_busy ? 'Mengunggah...' : 'Pilih dan unggah foto'),
        ),
        if (sizeInfo != null) ...[
          const Gap(8),
          Text(sizeInfo, style: const TextStyle(fontSize: 12)),
        ],
        if (error != null) ...[
          const Gap(8),
          Text(error, style: const TextStyle(fontSize: 12, color: Colors.red)),
        ],
        const Gap(16),
        if (_results.isNotEmpty)
          devToolListSection(
            context,
            label: 'Unggahan sesi ini',
            children: [
              for (final item in _results)
                SimpleListRow(
                  title: item.publicId,
                  subtitle: Text(
                    '${_kb(item.bytes)} - ${item.width}x${item.height} '
                    '${item.format}',
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      item.downloadUrl,
                      key: ValueKey(item.downloadUrl),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox(
                        width: 56,
                        height: 56,
                        child: Icon(FLucideIcons.imageOff),
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FButton.icon(
                        onPress: () => _refreshUrl(item),
                        child: const Icon(FLucideIcons.refreshCw),
                      ),
                      const Gap(4),
                      FButton.icon(
                        onPress: () => _delete(item),
                        child: const Icon(FLucideIcons.trash2),
                      ),
                    ],
                  ),
                  showChevron: false,
                ),
            ],
          ),
      ],
    );
  }
}
