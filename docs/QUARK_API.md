# 夸克网盘接口确认记录（2027-01-01）

夸克没有官方开放的第三方文件/音乐接口。以下为成熟开源实现
实际在用的非官方接口，威软音乐按此实现。

## 来源

1. **AList / OpenList 夸克驱动**（drivers/quark、drivers/quark_uc）
   - Init 用 `GET /config` 探活验证 Cookie
   - Link 用 `POST /file/download`，body `{"fids":[fileId]}`，
     取 `data[0].download_url`
   - 直链请求头：`Cookie`（整串）、`Referer: https://pan.quark.cn`、
     `User-Agent: ... quark-cloud-drive/2.5.20 ... Channel/pckk_other_ch`
   - 代理模式按 10MB 分片发 Range 请求，CDN 返回 206，
     证明直链支持 Range（可拖进度/边下边播）
2. **medianexapp/plugins 夸克插件**（DeepWiki 文档）
   - API 基址 `https://drive-pc.quark.cn/1/clouddrive`
   - 每请求固定参数 `pr=ucpro&fr=pc`，自限速约 1 请求/秒
   - 目录列表 `GET /file/sort`：`pdir_fid`（根目录 "0"）、
     `_page`、`_size`（上限约 50–100）、`_fetch_total=1`
   - File 字段：fid / file_name / size / dir / created_at / updated_at
3. **EchoNest（github.com/lauranthao/EchoNest）**
   - iOS 云盘音乐播放器，夸克为「国内云盘直连」非官方接口，
     App 内登录或手动填 Cookie，凭证只存本机钥匙串；
     明确提示可能随改版失效/触发风控。威软音乐的登录与
     凭证保存方式与此一致（粘贴 Cookie + 系统安全存储）。
4. 其他交叉验证（QuarkPanTool、goquark、catvod QuarkApi）：
   - `_sort=file_type:asc,file_name:asc`、`_fetch_sub_dirs=0`
   - Cookie 关键字段 `__puus/__pus/__kps/__uid`，域 `.quark.cn`
   - 统一响应包 `{status, code, message, data}`，
     status=200 且 code=0 为成功

## 本项目采用的接口

| 用途 | 接口 |
|---|---|
| 验证登录 | `GET /1/clouddrive/config?pr=ucpro&fr=pc` |
| 列目录 | `GET /1/clouddrive/file/sort?pdir_fid=&_page=&_size=100&_fetch_total=1&_fetch_sub_dirs=0&_sort=file_type:asc,file_name:asc` |
| 取直链 | `POST /1/clouddrive/file/download` body `{"fids":["<fid>"]}` → `data[0].download_url` |
| 播放请求头 | Cookie 整串 + Referer https://pan.quark.cn + 夸克客户端 UA |

## 已知限制（未实测项如实标注）

- **直链有效期**：各实现均按「点播时现取」处理，未见公开的
  确切有效期数字；本项目同样现取、不缓存直链。确切时长待真机验证。
- **限速**：非会员账号直链速度由夸克策略决定，FLAC 大文件
  是否流畅拖动待真账号实测。
- **Cookie 有效期**：会过期（社区经验数天到数周），失效后
  重新粘贴；接口返回 401/403 或「登录」相关错误时 APP 提示重登。
- **风控**：扫描时本项目主动放慢请求（每目录间隔 300ms），
  避免高频请求触发账号风控。
- 接口为非官方，夸克改版可能导致失效，届时按上游驱动更新。
