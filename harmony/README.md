# 威软音乐 · 鸿蒙版（骨架）

ArkTS 原生工程，组织方式参照 cnm13/harmony。
**本机无 DevEco，未编译验证**；图标暂为占位，待换专有图标。

## 当前状态

- AppScope/entry 配置、EntryAbility、曲库页与播放页占位 UI
- core/QuarkApi.ets 只有接口定义与登录态骨架

## 与 Flutter 版功能对齐计划

1. 夸克登录：粘贴 Cookie，存 AssetStoreKit；GET /config 验证
2. 目录浏览选音乐文件夹，递归扫描建曲库索引（本地只存元数据）
3. AVPlayer 串流播放直链（Cookie/Referer/UA 请求头），
   进度拖动、上下首、顺序/随机/单曲循环
4. AVSession 后台播放+锁屏控制，长时任务 audioPlayback
5. 黑白双模式：深/浅色资源（resources/dark）+ 跟随系统，设置可切换
6. .lrc 歌词同步、搜索（与 Flutter 版同一套解析逻辑移植）
