"""CI 生成安卓脚手架后注入 audio_service 所需声明。

- 权限：INTERNET / FOREGROUND_SERVICE /
  FOREGROUND_SERVICE_MEDIA_PLAYBACK / POST_NOTIFICATIONS / WAKE_LOCK
- AudioService 前台服务（mediaPlayback）+ MediaButtonReceiver
- MainActivity 改为继承 AudioServiceActivity（audio_service 要求）
"""
import pathlib
import re

manifest = pathlib.Path("android/app/src/main/AndroidManifest.xml")
text = manifest.read_text()

perms = """
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
"""
if "FOREGROUND_SERVICE_MEDIA_PLAYBACK" not in text:
    text = text.replace("<application", perms + "    <application", 1)

service = """
        <service android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback"
            android:exported="true">
            <intent-filter>
                <action android:name="android.media.session.MediaButtonReceiver"/>
            </intent-filter>
        </service>
        <receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON"/>
            </intent-filter>
        </receiver>
"""
if "AudioService" not in text:
    text = text.replace("</application>", service + "    </application>", 1)
manifest.write_text(text)

# MainActivity: FlutterActivity -> AudioServiceActivity
for kt in pathlib.Path("android/app/src/main/kotlin").rglob("MainActivity.kt"):
    src = kt.read_text()
    src = src.replace(
        "import io.flutter.embedding.android.FlutterActivity",
        "import com.ryanheise.audioservice.AudioServiceActivity",
    ).replace(": FlutterActivity()", ": AudioServiceActivity()")
    kt.write_text(src)
    print("patched", kt)
# 网络安全配置：仅放行 localhost 明文（just_audio 本地代理兜底），
# 夸克直链仍走 HTTPS，不全开 usesCleartextTraffic。
xml_dir = pathlib.Path("android/app/src/main/res/xml")
xml_dir.mkdir(parents=True, exist_ok=True)
(xml_dir / "network_security_config.xml").write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<network-security-config>\n'
    '    <domain-config cleartextTrafficPermitted="true">\n'
    '        <domain includeSubdomains="false">localhost</domain>\n'
    '        <domain includeSubdomains="false">127.0.0.1</domain>\n'
    '    </domain-config>\n'
    '    <base-config cleartextTrafficPermitted="false"/>\n'
    '</network-security-config>\n')
mtext = manifest.read_text()
if "networkSecurityConfig" not in mtext:
    mtext = mtext.replace("<application",
        '<application android:networkSecurityConfig="@xml/network_security_config"', 1)
    manifest.write_text(mtext)
print("network security config patched")
print("manifest patched")

# 启动图标：把 assets/icons/android 的 mipmap 覆盖进脚手架 res，
# 并写自适应图标 anydpi-v26 xml + 背景色（A 声波柱 logo，v0.1.1）
import shutil
src_icons = pathlib.Path("assets/icons/android")
res = pathlib.Path("android/app/src/main/res")
if src_icons.exists():
    for d in src_icons.glob("mipmap-*"):
        dst = res / d.name
        dst.mkdir(parents=True, exist_ok=True)
        for f in d.glob("*.png"):
            shutil.copyfile(f, dst / f.name)
    bg = (src_icons / "ic_launcher_background.txt").read_text().strip()
    values = res / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{bg}</color>\n</resources>\n')
    anydpi = res / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    adaptive = ('<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n')
    (anydpi / "ic_launcher.xml").write_text(adaptive)
    (anydpi / "ic_launcher_round.xml").write_text(adaptive)
    print("launcher icons patched, bg", bg)
    # 圆形图标属性（脚手架默认只有 android:icon）
    mtext = manifest.read_text()
    if "roundIcon" not in mtext and 'android:icon="@mipmap/ic_launcher"' in mtext:
        mtext = mtext.replace('android:icon="@mipmap/ic_launcher"',
            'android:icon="@mipmap/ic_launcher" android:roundIcon="@mipmap/ic_launcher_round"', 1)
        manifest.write_text(mtext)
        print("roundIcon patched")

else:
    print("WARN assets/icons/android missing, icons not patched")
