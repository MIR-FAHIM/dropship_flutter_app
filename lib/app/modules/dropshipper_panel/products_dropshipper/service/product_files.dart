import 'dart:io';

import 'package:gal/gal.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum SaveResult { saved, noPermission, failed }

/// Product photos and videos: into the phone's gallery, or to another app.
class ProductFiles {
  const ProductFiles();

  Future<SaveResult> save(List<String> urls, {bool video = false}) async {
    if (!await Gal.requestAccess()) return SaveResult.noPermission;
    final folder = await _folder();
    try {
      for (final (index, url) in urls.indexed) {
        final path = await _download(url, folder, index, video: video);
        await (video ? Gal.putVideo(path) : Gal.putImage(path));
      }
      return SaveResult.saved;
    } on GalException catch (error) {
      return error.type == GalExceptionType.accessDenied
          ? SaveResult.noPermission
          : SaveResult.failed;
    } catch (_) {
      return SaveResult.failed;
    } finally {
      // The gallery has its own copy now.
      await folder.delete(recursive: true).catchError((_) => folder);
    }
  }

  /// False when the photos could not be downloaded.
  Future<bool> share(List<String> urls, String text) async {
    try {
      final folder = await _folder();
      final files = [
        for (final (index, url) in urls.indexed)
          XFile(await _download(url, folder, index)),
      ];
      // The files stay: the other app reads them after this returns. Android
      // clears the cache folder itself.
      await SharePlus.instance.share(ShareParams(files: files, text: text));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Directory> _folder() async =>
      (await getTemporaryDirectory()).createTemp('product_');

  /// Written piece by piece, so a big video does not fill the memory.
  Future<String> _download(
    String url,
    Directory folder,
    int index, {
    bool video = false,
  }) async {
    final client = http.Client();
    try {
      final response = await client
          .send(http.Request('GET', Uri.parse(url)))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw HttpException('Status ${response.statusCode}');
      }
      final name = Uri.parse(url).pathSegments.lastOrNull ?? '';
      final ending =
          RegExp(r'\.(\w{2,4})$').firstMatch(name)?[1]?.toLowerCase() ??
          (video ? 'mp4' : 'jpg');
      final file = File('${folder.path}/resellerbrain_$index.$ending');
      await response.stream
          .timeout(const Duration(seconds: 30))
          .pipe(file.openWrite());
      return file.path;
    } finally {
      client.close();
    }
  }
}
