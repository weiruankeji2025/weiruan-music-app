# 更新日志

## v0.1.2（2027-01-01）

- 修复安卓真机播放失败：Cookie 登录、扫描出歌正常，点播报
  「(0) Source error」、进度 0:00/0:00（guo 真机实测）。
  根因：just_audio 默认把带请求头（Cookie/Referer/UA）的播放
  经本机明文 HTTP 代理转发，安卓默认禁止明文流量，代理请求
  被系统拦截；夸克直链与请求头本身无误。
- 修法：AudioPlayer 关闭代理请求头、改走平台原生请求头
  （安卓 ExoPlayer）；AndroidManifest 注入 networkSecurityConfig，
  仅放行 localhost/127.0.0.1 明文兜底，直链仍 HTTPS。
- 待真机复测：点播出声、拖进度、切歌、后台锁屏。

## v0.1.1（2027-01-01）

- 三端换 A 声波柱 logo（红底白声波柱，用户拍板）：安卓 mipmap
  各密度 + 自适应图标（前景/背景）、Windows 多尺寸 .ico、
  鸿蒙 AppScope/entry 图标、仓库 assets/logo.png
- 功能与 v0.1.0 相同；夸克真实登录/扫描/串流仍未真机验证，
  招募帮测；鸿蒙为骨架未编译

## v0.1.0（2027-01-01）

- 首版：夸克 Cookie 登录、选文件夹扫曲库、串流播放拖进度、
  上下首/播放模式/队列、安卓后台与锁屏、歌词同步、
  深色/浅色/跟随系统；Windows/安卓/鸿蒙三端
