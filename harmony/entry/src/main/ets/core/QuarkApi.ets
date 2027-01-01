/**
 * 夸克接口层（骨架）：接口定义与 Flutter 版 docs/QUARK_API.md 一致。
 * TODO(鸿蒙对齐): 用 @kit.NetworkKit http 实现
 *  - GET  /1/clouddrive/config 验证登录
 *  - GET  /1/clouddrive/file/sort 列目录/递归扫描
 *  - POST /1/clouddrive/file/download 取直链
 * 播放请求头 Cookie + Referer https://pan.quark.cn + 夸克客户端 UA。
 * Cookie 存 AssetStoreKit，不明文落盘。
 */
export interface Track {
  fileId: string;
  fileName: string;
  title: string;
  artist: string;
  size: number;
}

export class QuarkApi {
  static readonly BASE_URL: string = 'https://drive-pc.quark.cn/1/clouddrive';
  private cookie: string = '';

  setCookie(cookie: string): void {
    this.cookie = cookie.trim();
  }

  isLoggedIn(): boolean {
    return this.cookie.length > 0;
  }
}
