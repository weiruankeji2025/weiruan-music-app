/// 设置页：夸克 Cookie 登录（图文步骤）、登录验证、退出。
library;

import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.loggedIn,
    required this.onSaveCookie,
    required this.onVerify,
    required this.onLogout,
    required this.themeMode,
    required this.onThemeModeChanged,
  });
  final bool loggedIn;
  final Future<void> Function(String cookie) onSaveCookie;
  final Future<String> Function() onVerify;
  final Future<void> Function() onLogout;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _controller = TextEditingController();
  bool _busy = false;
  late bool _loggedIn = widget.loggedIn;
  String? _message;

  Future<void> _save() async {
    var cookie = _controller.text.trim();
    // 容错：用户可能连「Cookie:」前缀一起复制。
    if (cookie.toLowerCase().startsWith('cookie:')) {
      cookie = cookie.substring(7).trim();
    }
    if (cookie.isEmpty) {
      setState(() => _message = '请先粘贴 Cookie');
      return;
    }
    if (!cookie.contains('__puus') && !cookie.contains('__pus')) {
      setState(() => _message =
          '这串 Cookie 里没找到夸克登录字段（__puus/__pus），'
          '请确认复制的是 pan.quark.cn 请求头的完整 Cookie');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await widget.onSaveCookie(cookie);
      final result = await widget.onVerify();
      if (!mounted) return;
      setState(() {
        _loggedIn = true;
        _message = result;
      });
      _controller.clear();
    } catch (e) {
      if (!mounted) return;
      setState(() => _message = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: Icon(
              _loggedIn ? Icons.cloud_done : Icons.cloud_off,
              color: _loggedIn ? Colors.green : Colors.grey,
            ),
            title: Text(_loggedIn ? '夸克已登录' : '夸克未登录'),
            subtitle: const Text('登录态保存在系统安全存储，不上传任何服务器'),
          ),
          const Divider(),
          const Text(
            '外观（黑白模式）',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto),
                label: Text('跟随系统'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode),
                label: Text('浅色'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode),
                label: Text('深色'),
              ),
            ],
            selected: {widget.themeMode},
            onSelectionChanged: (sel) => widget.onThemeModeChanged(sel.first),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const Text(
            '夸克登录（粘贴 Cookie）',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            '获取步骤：\n'
            '1. 电脑浏览器打开 pan.quark.cn 并登录你的夸克账号\n'
            '2. 按 F12 打开开发者工具，切到「网络」(Network) 标签\n'
            '3. 刷新页面，点任意一个请求，在请求头里找到 Cookie 一行\n'
            '4. 复制整行 Cookie 内容，粘贴到下面输入框保存\n\n'
            '说明：夸克没有开放第三方登录接口，这是 AList/OpenList 等'
            '成熟工具通用的登录方式。Cookie 会过期，失效时重新粘贴即可。'
            '不要把 Cookie 发给任何人。',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 4,
            obscureText: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '粘贴夸克 Cookie（整串）',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? '验证中…' : '保存并验证登录'),
          ),
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(_message!),
          ],
          if (_loggedIn) ...[
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () async {
                      await widget.onLogout();
                      if (mounted) {
                        setState(() {
                          _loggedIn = false;
                          _message = '已退出登录';
                        });
                      }
                    },
              child: const Text('退出夸克登录'),
            ),
          ],
          const SizedBox(height: 24),
          const Text(
            '威软音乐 v0.1.1\n歌曲只存在你的夸克网盘，本地只缓存曲库索引。',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
