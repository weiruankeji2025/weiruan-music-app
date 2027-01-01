/// 夸克网盘非官方接口客户端。
///
/// 接口确认来源见 docs/QUARK_API.md（AList/OpenList drivers/quark、
/// medianexapp/plugins quark 插件、EchoNest 夸克直连说明）。
/// 要点：
/// - API 基址 https://drive-pc.quark.cn/1/clouddrive，固定参数 pr=ucpro&fr=pc
/// - 登录态是浏览器 Cookie（关键字段 __puus/__pus/__kps/__uid 等，
///   域 .quark.cn），整串 Cookie 透传
/// - GET /file/sort 列目录，POST /file/download 取直链
/// - 直链播放必须带 Cookie + Referer: https://pan.quark.cn + 夸克客户端 UA
/// - 直链支持 Range（AList 代理按 10MB 分片 Range 拉取验证过 206）
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/models.dart';
import '../music_source.dart';

class QuarkApi {
  QuarkApi(this.cookie, {http.Client? client})
    : _client = client ?? http.Client();

  String cookie;
  final http.Client _client;

  static const baseUrl = 'https://drive-pc.quark.cn/1/clouddrive';
  static const userAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) quark-cloud-drive/2.5.20 '
      'Chrome/100.0.4896.160 Electron/18.3.5.4-b478491100 '
      'Safari/537.36 Channel/pckk_other_ch';
  static const referer = 'https://pan.quark.cn';

  Map<String, String> get _headers => {
    'Cookie': cookie,
    'Referer': referer,
    'User-Agent': userAgent,
    'Content-Type': 'application/json',
  };

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.parse('$baseUrl$path')
        .replace(queryParameters: {'pr': 'ucpro', 'fr': 'pc', ...?query});
  }

  /// 解析统一响应包：{status, code, message, data}。
  /// status!=200 或 code!=0 视为失败；登录失效类错误抛 Auth 异常。
  static Map<String, dynamic> unwrap(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      throw SourceException('夸克接口返回了无法解析的内容');
    }
    if (decoded is! Map<String, dynamic>) {
      throw SourceException('夸克接口返回格式异常');
    }
    final status = (decoded['status'] as num?)?.toInt() ?? 0;
    final code = (decoded['code'] as num?)?.toInt() ?? 0;
    if (status != 200 || code != 0) {
      final msg = decoded['message']?.toString() ?? '请求失败';
      if (status == 401 || status == 403 || msg.contains('登录')) {
        throw SourceAuthException('夸克登录已失效，请重新登录（$msg）');
      }
      throw SourceException('夸克接口错误：$msg');
    }
    return decoded;
  }

  static CloudEntry parseEntry(Map<String, dynamic> j) {
    return CloudEntry(
      id: j['fid']?.toString() ?? '',
      name: j['file_name']?.toString() ?? '',
      isDir: j['dir'] == true,
      size: (j['size'] as num?)?.toInt() ?? 0,
      updatedAtMs: (j['updated_at'] as num?)?.toInt() ?? 0,
      parentId: j['pdir_fid']?.toString() ?? '',
    );
  }

  static List<CloudEntry> parseListResponse(String body) {
    final decoded = unwrap(body);
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) return const [];
    final list = data['list'];
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(parseEntry)
        .where((e) => e.id.isNotEmpty)
        .toList();
  }

  static String parseDownloadUrl(String body) {
    final decoded = unwrap(body);
    final data = decoded['data'];
    if (data is List && data.isNotEmpty) {
      final first = data.first;
      if (first is Map<String, dynamic>) {
        final url = first['download_url']?.toString() ?? '';
        if (url.isNotEmpty) return url;
      }
    }
    throw SourceException('夸克未返回下载直链（可能文件过大或账号受限）');
  }

  /// 验证登录：AList 驱动 Init 用 GET /config 探活。
  Future<void> verify() async {
    final resp = await _client
        .get(_uri('/config'), headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (resp.statusCode == 401 || resp.statusCode == 403) {
      throw SourceAuthException('夸克登录已失效，请重新登录');
    }
    if (resp.statusCode != 200) {
      throw SourceException('夸克接口异常（HTTP ${resp.statusCode}）');
    }
    unwrap(resp.body);
  }

  /// 列一页目录。_size 上限按成熟实现取 100，翻页由调用方处理。
  Future<List<CloudEntry>> listPage(String folderId, int page) async {
    final resp = await _client
        .get(
          _uri('/file/sort', {
            'pdir_fid': folderId,
            '_page': '$page',
            '_size': '100',
            '_fetch_total': '1',
            '_fetch_sub_dirs': '0',
            '_sort': 'file_type:asc,file_name:asc',
          }),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 20));
    return parseListResponse(resp.body);
  }

  Future<List<CloudEntry>> listAll(String folderId) async {
    final all = <CloudEntry>[];
    for (var page = 1; page <= 100; page++) {
      final items = await listPage(folderId, page);
      all.addAll(items);
      if (items.length < 100) break;
    }
    return all;
  }

  /// 取直链。播放时请求头必须带上 Cookie/Referer/UA，否则 CDN 拒绝。
  Future<StreamLink> downloadLink(String fileId) async {
    final resp = await _client
        .post(
          _uri('/file/download'),
          headers: _headers,
          body: jsonEncode({
            'fids': [fileId],
          }),
        )
        .timeout(const Duration(seconds: 20));
    final url = parseDownloadUrl(resp.body);
    return StreamLink(
      url,
      headers: {'Cookie': cookie, 'Referer': referer, 'User-Agent': userAgent},
    );
  }

  Future<String> fetchText(String fileId) async {
    final link = await downloadLink(fileId);
    final resp = await _client
        .get(Uri.parse(link.url), headers: link.headers)
        .timeout(const Duration(seconds: 20));
    if (resp.statusCode != 200) {
      throw SourceException('拉取歌词失败（HTTP ${resp.statusCode}）');
    }
    // .lrc 常见 UTF-8，个别 GBK：UTF-8 解码失败时退 latin1 保底显示。
    try {
      return utf8.decode(resp.bodyBytes);
    } catch (_) {
      return latin1.decode(resp.bodyBytes);
    }
  }
}
