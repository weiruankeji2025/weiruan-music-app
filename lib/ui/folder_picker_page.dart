/// 浏览夸克目录、选定音乐文件夹。
library;

import 'package:flutter/material.dart';

import '../core/models.dart';
import '../sources/music_source.dart';

class FolderPickerPage extends StatefulWidget {
  const FolderPickerPage({super.key, required this.source});
  final MusicSource source;

  @override
  State<FolderPickerPage> createState() => _FolderPickerPageState();
}

class _FolderPickerPageState extends State<FolderPickerPage> {
  // 面包屑：(folderId, name)
  final List<(String, String)> _stack = [];
  List<CloudEntry> _entries = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _stack.add((widget.source.rootFolderId, '夸克网盘'));
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final entries = await widget.source.listFolder(_stack.last.$1);
      if (!mounted) return;
      setState(() {
        _entries = entries.where((e) => e.isDir).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _stack.last;
    return Scaffold(
      appBar: AppBar(
        title: Text(current.$2),
        leading: _stack.length > 1
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  _stack.removeLast();
                  _load();
                },
              )
            : null,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '进入你放歌曲的文件夹，点下方按钮选定为音乐库（会递归扫描子文件夹）。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(child: Text(_error!))
                : _entries.isEmpty
                ? const Center(child: Text('此文件夹下没有子文件夹'))
                : ListView.builder(
                    itemCount: _entries.length,
                    itemBuilder: (context, i) {
                      final e = _entries[i];
                      return ListTile(
                        leading: const Icon(Icons.folder),
                        title: Text(e.name),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          _stack.add((e.id, e.name));
                          _load();
                        },
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                icon: const Icon(Icons.library_music),
                label: Text('选定「${current.$2}」为音乐库'),
                onPressed: _loading
                    ? null
                    : () => Navigator.pop(context, current),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
