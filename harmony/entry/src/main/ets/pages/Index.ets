/**
 * 曲库页（骨架占位）：与 Flutter 版主页对齐——
 * 搜索、曲库列表、底部播放条。数据层接通后替换占位列表。
 */
import { Track } from '../core/QuarkApi';

@Entry
@Component
struct Index {
  @State tracks: Track[] = [];
  @State query: string = '';

  build() {
    Column() {
      Row() {
        Text('威软音乐')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        Blank()
        Text('设置')
          .fontColor($r('app.color.text_muted'))
      }
      .width('100%')
      .padding(16)

      Search({ placeholder: '搜索歌名 / 歌手' })
        .width('92%')
        .onChange((value: string) => { this.query = value; })

      if (this.tracks.length === 0) {
        Column() {
          Text('先登录夸克网盘')
            .fontSize(18)
            .fontColor($r('app.color.text_primary'))
          Text('歌曲存在你的夸克网盘里，本地不存歌。\n鸿蒙版数据层对齐中，见 harmony/README.md')
            .fontColor($r('app.color.text_muted'))
            .textAlign(TextAlign.Center)
            .margin({ top: 8 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.tracks, (t: Track) => {
            ListItem() {
              Row() {
                Column() {
                  Text(t.title).fontColor($r('app.color.text_primary'))
                  Text(t.artist).fontColor($r('app.color.text_muted')).fontSize(13)
                }
                .alignItems(HorizontalAlign.Start)
              }
              .padding(12)
            }
          }, (t: Track) => t.fileId)
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background'))
  }
}
