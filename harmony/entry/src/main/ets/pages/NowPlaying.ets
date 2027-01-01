/**
 * 播放页（骨架占位）：封面占位、歌词、进度、控制。
 * 播放核心后续用 @kit.MediaKit AVPlayer 串流直链（带请求头），
 * 后台/锁屏用 AVSession，见 harmony/README.md。
 */
@Entry
@Component
struct NowPlaying {
  @State title: string = '还没有播放的歌曲';
  @State artist: string = '';
  @State playing: boolean = false;

  build() {
    Column() {
      Text('正在播放').fontSize(18).fontColor($r('app.color.text_primary'))
      Text('威软音乐')
        .fontSize(40)
        .fontColor('#E03131')
        .margin({ top: 48, bottom: 24 })
      Text(this.title).fontSize(20).fontColor($r('app.color.text_primary'))
      Text(this.artist).fontColor($r('app.color.text_muted')).margin({ top: 4 })
      Text('暂无歌词')
        .fontColor($r('app.color.text_muted'))
        .margin({ top: 32 })
      Row() {
        Text('上一首').fontSize(18).fontColor($r('app.color.text_primary'))
        Text(this.playing ? '暂停' : '播放')
          .fontSize(24)
          .fontColor($r('app.color.text_primary'))
          .margin({ left: 32, right: 32 })
          .onClick(() => { this.playing = !this.playing; })
        Text('下一首').fontSize(18).fontColor($r('app.color.text_primary'))
      }
      .margin({ top: 48 })
    }
    .width('100%')
    .height('100%')
    .padding(24)
    .backgroundColor($r('app.color.page_background'))
  }
}
