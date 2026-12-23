# Ring Toy: Thiết kế hệ thống

20/12/2026 · Trạng thái: bản nháp, đã sửa theo kế hoạch build năm mốc

Tài liệu này mô tả stack, cấu trúc code và cách các phần nối với nhau. Luật chơi và các con số vật lý nằm ở [02-game-spec.md](02-game-spec.md). Token và component nằm ở [04-design-system.md](04-design-system.md).

Mỗi phần được đánh dấu theo mốc mà nó thuộc về: **(mốc 1)** là lõi cảm giác trên Android, **(mốc 2)** là chế độ và màn hình, **(mốc 3)** là kiếm tiền. Năm mốc của MVP nằm ở [01-product-brief.md](01-product-brief.md).

## Stack

Phiên bản dưới đây là bản mới nhất trên pub.dev vào ngày 20/12/2026. Ràng buộc SDK của từng gói đều khớp với Flutter đang cài trên máy phát triển. Các gói của mốc 1 đã được thêm vào dự án và `flutter pub get` giải ra đúng các phiên bản trong bảng, không có xung đột; `pubspec.lock` ghi lại phiên bản thực dùng.

| Thành phần | Lựa chọn | Phiên bản | Mốc |
| --- | --- | --- | --- |
| SDK | Flutter, Dart | 3.50.1, 3.14.0 | Mốc 1 |
| Widget Material | `material_ui`, mặc định của `flutter create` từ Flutter 3.50 | 1.14.0 | Mốc 1 |
| Game engine | `flame` | 1.38.2 | Mốc 1 |
| Vật lý 2D | `flame_forge2d` (kéo theo `forge2d` 0.15, binding FFI tới Box2D v3 viết bằng C) | 0.20.0 | Mốc 1 |
| Gia tốc kế | `sensors_plus` | 7.1.1 | Mốc 1 |
| Âm thanh | `flutter_soloud`, không kèm codec Xiph (`no_xiph_libs`) vì mọi tệp là WAV | 5.6.1 | Mốc 1 |
| Rung | Kênh Kotlin trong `MainActivity`, gọi hiệu ứng dựng sẵn của `VibrationEffect` | không cần gói | Mốc 1 |
| Số phiên bản | `package_info_plus` | 10.2.2 | Mốc 2 |
| Giữ màn hình sáng | `wakelock_plus`, bọc trong `services/screen_awake.dart` | 1.8.2 | Mốc 1 |
| Lưu trữ | `shared_preferences` | 2.5.6 | Mốc 2 |
| Mua trong app | `in_app_purchase` | 3.3.2 | Mốc 3 |
| Quảng cáo | `google_mobile_ads` | 9.3.0 | Mốc 3 |
| Mở trang web trong trình duyệt | `url_launcher` | 6.3.3 | Mốc 3 |
| Song ngữ | `flutter_localizations`, `intl` và công cụ gen-l10n có sẵn | theo SDK | Mốc 2 |

Không dùng gói quản lý trạng thái, gói điều hướng, Firebase hay máy chủ.

Application id là `com.xocami.ringtoy`, tên package Dart là `ring_toy`. Phiên bản Android tối thiểu là API 24 (Android 7.0), theo mặc định `flutter.minSdkVersion` của Flutter 3.50; các gói của mốc 1 không đòi cao hơn. `google_mobile_ads` 9.3.0 cũng đòi đúng API 24. Phiên bản iOS tối thiểu ghi lại ở mốc 5, khi phần iOS của dự án được dựng trên máy Mac.

## Vì sao chọn Flutter + Flame + Forge2D

Quyết định này đã chốt và được ghi ở [ADR 0001](adr/0001-flutter-flame-forge2d.md). Lựa chọn còn lại là Unity. Ring Toy không dùng lại gì của Tile Toy, nên lợi thế “đã có sẵn khung” không được tính.

| Tiêu chí | Flutter + Flame + Forge2D | Unity |
| --- | --- | --- |
| Vật lý 2D cho khoảng 12 vật thể | Đủ dùng; Forge2D gọi thẳng Box2D v3 native | Mạnh hơn mức cần |
| Chỉnh cảm giác | Bảng thanh trượt trong app, chỉnh ngay trên máy thật | Chỉnh trực quan trong Editor, nhưng nghiêng máy và rung không thử được trong Editor |
| Làm việc với Claude Code | Toàn bộ là code | Nhiều thao tác trong Editor |
| Dung lượng app | Nhỏ hơn | Lớn hơn |
| Quy trình sẵn có | Xocami đã có nhiều dự án Flutter, quy trình build và phát hành đã quen | Phải dựng lại quy trình build và phát hành |

Điểm quyết định: nghiêng máy và rung là hai phần chính của cảm giác chơi, và chỉ thử được trên máy thật. Vì vậy công cụ chỉnh trong Editor của Unity mất phần lớn giá trị, còn một bảng chỉnh thông số chạy ngay trong app thì dùng được ở mọi nơi.

## Cấu trúc thư mục

```
lib/
  main.dart                  Khởi động, khóa chiều dọc, vẽ dưới thanh hệ thống
  app.dart                   MaterialApp, theme, điều hướng bằng Navigator    (mốc 2)
  game/
    ring_toy_game.dart       Lớp game Forge2D: dựng bể, nối input với vật lý  (mốc 1)
    physics_params.dart      Mọi thông số vật lý và bố cục, ở một chỗ         (mốc 1)
    jet.dart                 Tính lực nhịp bơm tại một điểm, hàm thuần        (mốc 1)
    tilt.dart                Bộ lọc nghiêng và đổi gia tốc kế thành trọng lực (mốc 1)
    peg_detection.dart       Kiểm tra vòng trên cọc, hàm thuần                (mốc 1)
    floor.dart               Độ cao đáy bể tại một điểm, hàm thuần            (mốc 1)
    tach.dart                Âm lượng và giới hạn tần suất của tiếng “tách”   (mốc 1)
    ring_group.dart          Hai nhóm màu của vòng                            (mốc 2)
    components/
      tank.dart              Hai thành bên và đỉnh bể; vẽ nước                (mốc 1)
      tank_floor.dart        Đáy bể, phẳng hoặc dốc; vẽ đáy dốc               (mốc 1)
      body_params.dart       Đặt lực cản và bề mặt của một thân theo thông số (mốc 1)
      ring.dart              Thân vòng hai mép; RingFront vẽ nửa trước        (mốc 1)
      peg.dart               Cọc                                              (mốc 1)
      bubbles.dart           Bọt nước, chỉ là hình vẽ                         (mốc 1)
    modes/
      game_mode.dart         Trạng thái ván và luật chung                     (mốc 2)
      classic_mode.dart      Luật Cổ điển                                     (mốc 2)
      relax_mode.dart        Luật Thư giãn                                    (mốc 2)
      color_mode.dart        Luật Xếp màu                                     (mốc 2)
  services/
    audio.dart               Phát “bụp”, “tách”, “cạch”; nhạc thắng ở mốc 2   (mốc 1)
    haptics.dart             Rung nhẹ, vừa và mạnh qua kênh Kotlin            (mốc 1)
    screen_awake.dart        Giữ màn hình sáng, trừ lúc tạm dừng và khi thắng (mốc 1)
    storage.dart             Kỷ lục, cài đặt, quyền bản đầy đủ                (mốc 2)
    settings.dart            ChangeNotifier cài đặt, đọc và ghi qua storage   (mốc 2)
    purchases.dart           Mua và khôi phục bản đầy đủ                      (mốc 3)
    ads.dart                 Banner, quảng cáo toàn màn hình, xin đồng ý      (mốc 3)
  ui/
    tokens.dart              Mọi token màu, chữ, khoảng cách, chuyển động     (mốc 1)
    theme.dart               ThemeData dựng từ token                          (mốc 2)
    components/              Nút chính và nút phụ, nút biểu tượng, công tắc,  (mốc 2)
                             hộp thoại (AppDialog, showAppDialog), dòng chọn
                             (AppRow), Pressable,
                             khung chung của các trang (AppPage), vỏ máy (Shell),
                             ô quảng cáo (AdSlot, mốc 3)
    plastic.dart             Cách vẽ nhựa trong cho vòng, cọc, nút bơm        (mốc 1)
    game_screen.dart         GameWidget, hai nút bơm, HUD                     (mốc 1)
    clock_text.dart          Chữ và câu đọc của đồng hồ, hàm thuần            (mốc 2)
    tuning_panel.dart        Bảng chỉnh thông số, bật bằng cờ build           (mốc 1)
    home_screen.dart         Chọn chế độ                                      (mốc 2)
    page_route.dart          Chuyển trang mờ dần, dùng chung cho các trang    (mốc 2)
    settings_screen.dart     Công tắc, ngôn ngữ, bản đầy đủ, quyền riêng tư   (mốc 2)
    language_dialog.dart     Danh sách chọn ngôn ngữ                          (mốc 2)
    pause_dialog.dart        Tạm dừng                                         (mốc 2)
    result_dialog.dart       Kết quả ván Cổ điển và Xếp màu                   (mốc 2)
    paywall_dialog.dart      Mua và khôi phục bản đầy đủ                      (mốc 3)
  l10n/
    app_en.arb, app_vi.arb   Mọi chuỗi giao diện; code sinh ra không commit    (mốc 2)
assets/
  audio/                     Ba tệp ở mốc 1, nhạc thắng ở mốc 2               (mốc 1)
  images/                    Ảnh từ Asset House: vỏ máy, thẻ chế độ, nền      (mốc 2)
  fonts/                     Nunito (một tệp biến thiên) và giấy phép OFL     (mốc 2)
test/
  jet_test.dart, tilt_test.dart, peg_detection_test.dart                     (mốc 1)
  floor_test.dart, tach_test.dart                                           (mốc 1)
  ring_toy_game_test.dart    Mô phỏng vật lý thật, không cần màn hình         (mốc 1)
  physics_params_test.dart, tuning_panel_test.dart, game_screen_test.dart    (mốc 1)
  classic_mode_test.dart, clock_text_test.dart, storage_test.dart            (mốc 2)
  relax_mode_test.dart, home_screen_test.dart, settings_screen_test.dart      (mốc 2)
  shell_test.dart            Vẽ ảnh vỏ máy thật ở năm cỡ màn hình             (mốc 2)
  home_pictures_test.dart    Vẽ ảnh nền màn hình chính thật ở năm cỡ đó       (mốc 2)
  drawn.dart                 Năm cỡ màn hình và cách đo điểm ảnh, dùng chung  (mốc 2)
  app_icon_test.dart         Vùng an toàn và cỡ của các tệp biểu tượng app    (mốc 2)
  launch_screen_test.dart    Màu nền màn hình khởi động ở chế độ sáng và tối  (mốc 2)
```

App mở `home_screen.dart`. Bấm một thẻ thì `HomeScreen` tạo chế độ, gọi `gameBuilder` để dựng màn hình chơi và đẩy trang đó lên; `app.dart` truyền `gameBuilder` vào, nên `HomeScreen` không biết các dịch vụ của màn hình chơi. Nút bánh răng mở màn hình cài đặt theo cùng cách, qua `settingsBuilder`. Nút Thoát của Tạm dừng, nút Màn hình chính và nút quay lại ở Kết quả đều đóng trang chơi. Khi trang chơi đóng, `HomeScreen` đọc lại kỷ lục từ `storage.dart`. Nút quay lại ở màn hình chính thoát app.

## Các phần và trách nhiệm

**Lớp game.** Giữ thế giới vật lý, tạo bể, vòng và cọc theo `physics_params.dart`. Lúc bắt đầu và mỗi lần được yêu cầu đặt lại, nó rải các vòng ngẫu nhiên gần đáy bể: nằm ngang, không chạm đáy dốc, thấp hơn đỉnh cọc và không có cọc nào giữa hai mép, nên không vòng nào bắt đầu ở trên cọc. Mỗi khung hình nó làm năm việc theo thứ tự: đặt trọng lực theo `tilt.dart`, áp lực nhịp bơm lên từng mép vòng theo `jet.dart`, cho vật lý tiến một bước, phát tiếng “tách” theo các va chạm của bước đó qua `tach.dart`, rồi kiểm tra vòng trên cọc bằng `peg_detection.dart`. Sau năm việc đó, lớp game báo số vòng được tính cho chế độ chơi, ngay trong khung hình ấy. Bước thời gian mỗi khung hình bị chặn trên ở 1/30 giây, để một khung hình bị khựng không làm vòng xuyên qua cọc. Khi công tắc `middleJet` bật, lớp game có thêm một vòi ở giữa hai cọc, với `Pulse` riêng; nhịp của vòi này bắt đầu khi mọi nút bơm được bấm xuống cách nhau không quá `pressedTogetherWindow` (0,15 giây), nên bơm thường với một ngón tay còn đè trên nút kia không làm nó phun. Đáy bể không dốc về phía vòi giữa.

**Năm file hàm thuần.** `jet.dart`, `tilt.dart`, `peg_detection.dart`, `floor.dart` và `tach.dart` không phụ thuộc Flame, Forge2D hay cảm biến; chúng chỉ nhận số và trả số. Đây là nơi chứa mọi công thức của spec, và là phần được test tự động.

- `jet.dart`: nhận vị trí một điểm, vị trí vòi, thời gian từ lúc bấm và các thông số; trả về gia tốc tại điểm đó. File này cũng chứa lớp `Pulse`, giữ thời gian đã trôi và độ mạnh của nhịp bơm ở một vòi. Mỗi vòi chỉ có một `Pulse`, nên bấm lại là bắt đầu lại từ đầu và lực không cộng dồn. File này còn trả về hướng của lực tại một điểm: thẳng lên, hoặc dọc tia của hình nón cụt khi công tắc lực xòe bật.
- `tilt.dart`: nhận số đọc gia tốc kế và trạng thái bộ lọc; trả về vectơ trọng lực trong bể.
- `peg_detection.dart`: nhận hai tâm mép vòng và hai đầu trục cọc; trả về vòng có ở trên cọc hay không. Phần đếm 0,3 giây liên tục nằm trong lớp game.
- `floor.dart`: nhận một x và các thông số; trả về độ cao của đáy bể tại đó. Đáy thấp nhất tại mỗi vòi và cao dần theo độ dốc với khoảng cách tới vòi gần nhất. File này cũng cho biết những x mà đáy đổi độ dốc, để dựng thân va chạm và vẽ đáy, và y thấp nhất của một vòng nằm ngang tại một x, để rải vòng không chạm đáy.
- `tach.dart`: nhận tốc độ va chạm của các mép vòng trong một khung hình và thời gian của khung hình; trả về âm lượng của tiếng “tách” cần phát, hoặc không phát. Mỗi khung hình phát tối đa một tiếng, theo va chạm nhanh nhất, và hai tiếng cách nhau ít nhất `tachMinGap`. Thời gian là thời gian của game, nên đứng yên khi game dừng.

**Thông số.** `physics_params.dart` là một lớp duy nhất chứa mọi con số trong bảng “Thông số khởi điểm” của spec, cùng vị trí cọc và vòi. Không con số vật lý nào được viết ở nơi khác. Lớp này còn giữ vài con số không thuộc bảng của spec vì chúng không đổi cảm giác chơi: độ dày thành bể, mật độ vòng, bước thời gian tối đa, số vòng và khoảng thời gian để hai lần bấm nút bơm được coi là cùng lúc. Ba con số của tiếng “tách” (`tachMinSpeed`, `tachFullSpeed`, `tachMinGap`) cũng nằm ở đây để có thanh trượt trên máy thật, dù chúng không phải số vật lý; `hitEventThreshold` là mức thấp nhất của `tachMinSpeed`, vì Box2D chỉ đọc ngưỡng va chạm lúc tạo thế giới. Kích thước của vòng và cọc, cùng ma sát của cọc, ở mục “Vật thể” của spec cũng nằm ở lớp này.

**Bảng chỉnh thông số.** Bật bằng cờ lúc build, `--dart-define=TUNING=true`, nên chạy được ở cả bản debug lẫn bản profile. Bản phát hành không bật cờ này và không chứa bảng chỉnh. Việc chỉnh cảm giác và đo khung hình làm ở bản profile, vì bản debug của Flutter chậm hơn bản thật. Mỗi thông số có một thanh trượt, thay đổi có hiệu lực ngay. Vị trí của từng cọc và từng vòi có thanh trượt riêng, tên theo chỉ số, ví dụ `pegXs[0]`. Có một công tắc đổi giữa nhịp bơm theo lần bấm và phun liên tục khi giữ, một công tắc tắt nghiêng máy, hai công tắc cho phương án đang thử ở mục “Vùng chết” của spec (lực xòe `fanJets` và vòi giữa `middleJet`), và một nút chép toàn bộ giá trị hiện tại ra clipboard dạng JSON. Khi đã ưng, giá trị được dán lại thành giá trị mặc định trong `physics_params.dart`.

Bảng dựng thanh trượt từ danh sách `tunables` và công tắc từ danh sách `toggles` của `PhysicsParams`. Thêm một thông số chỉnh được là thêm một trường và một dòng trong danh sách đó; code của bảng không đổi. Sau mỗi lần đổi, bảng báo cho màn hình chơi. Màn hình chơi đăng ký hoặc hủy đăng ký gia tốc kế theo công tắc nghiêng máy, và gọi `applyParams()` của lớp game để dời cọc tới vị trí mới, dựng lại đáy bể theo độ dốc và vị trí vòi mới, và đẩy trọng lực, lực cản, ma sát và độ nảy vào các thân đang có. Cọc giữ ma sát riêng của nó, không nhận ma sát của thanh trượt `friction`; đáy bể nhận ma sát của thanh trượt `floorFriction`. Lực của vòi đọc vị trí vòi và các thông số của nhịp bơm mỗi khung hình nên không cần bước này; đáy bể thì chỉ theo vị trí vòi mới sau `applyParams()`. JSON dùng tên thanh trượt làm khóa: tên trường, kèm chỉ số với phần tử của list. Cờ là hằng số lúc compile và chỉ `main.dart` nhắc tới `TuningPanel`, nên bản build không có cờ loại bỏ toàn bộ bảng. Bảng mở ra phủ nửa trên của bể, để nút bơm và các vòng ở đáy vẫn dùng được trong lúc chỉnh. Bản có cờ này còn vẽ viền vùng lực của các vòi lên trên bể, để thấy tác dụng của các thanh trượt `forceZone*`.

**Chế độ chơi.** Mỗi chế độ nhận số vòng đang được tính từ lớp game và quyết định trạng thái ván: khi nào chạy đồng hồ, khi nào thắng, khi nào xáo lại. Chế độ không chạm vào vật lý, trừ bốn việc:
- Yêu cầu lớp game đặt lại vị trí các vòng, và cho biết độ đục khi vẽ vòng. Thư giãn tự xáo lại vòng. Khi chơi lại, lớp game tự đặt lại vòng rồi mới đưa chế độ về Sẵn sàng.
- Báo cho lớp game khi ván đang ở trạng thái Sẵn sàng hoặc Hoàn thành. Lớp game khi đó giữ trọng lực hướng xuống đáy bể.
- Báo cho lớp game khi ván đã Hoàn thành. Lớp game khi đó bỏ qua nút bơm, và các vòi thôi đẩy.
- Báo cho lớp game khi ván đang Tạm dừng. Lớp game khi đó bỏ qua nút bơm và bỏ trọn mỗi khung hình: vật lý, nhịp bơm, bọt nước và đồng hồ đứng yên.

Cách nối chế độ với lớp game:
- Chế độ không phụ thuộc Flame, Forge2D hay cảm biến; nó chỉ dùng `ValueNotifier` của `package:flutter/foundation.dart`, `RingGroup` của `ring_group.dart`, và token `AppMotion.fade` ở Thư giãn.
- Lớp game nhận chế độ qua constructor.
- Mỗi khung hình, sau khi đếm vòng, lớp game gọi `update` của chế độ với bước thời gian và số vòng được tính.
- Mỗi lần nút bơm được bấm xuống, lớp game hỏi chế độ có bỏ qua nút bơm không. Nếu không, nó gọi `pumped` rồi phát nhịp bơm. Ở Hoàn thành và Tạm dừng, lần bấm không sinh ra nhịp bơm, tiếng hay rung. Ở Hoàn thành, nhịp đang đẩy dở cũng thôi tác dụng; ở Tạm dừng, nó đứng yên cùng ván và đẩy nốt khi ván tiếp tục.
- Không truyền chế độ thì không có luật ván: nghiêng máy và nút bơm luôn có tác dụng, như trong các test vật lý.
- `game_mode.dart` giữ phần chung của cả ba chế độ: trạng thái ván, việc mở ván ở lần bơm đầu, việc giữ trọng lực hướng xuống, việc bỏ qua nút bơm ở Hoàn thành và Tạm dừng, việc tạm dừng và tiếp tục, và việc về Sẵn sàng khi chơi lại. `pause()` nhớ trạng thái đang có rồi chuyển sang Tạm dừng; `resume()` trả ván về đúng trạng thái đó.
- `classic_mode.dart` thêm đồng hồ và luật thắng. Đồng hồ cộng dồn các bước vật lý đã bị chặn ở 1/30 giây, tức thời gian mà vật lý thực sự chạy; game dừng thì đồng hồ đứng yên, và một khung hình bị khựng không làm người chơi mất thời gian. Đồng hồ giữ thời gian tới micro giây. HUD cắt xuống phần mười giây. Kỷ lục lưu theo mili giây, ở khóa `best_time_classic_ms` của bảng dưới.
- `relax_mode.dart` thêm việc mừng và xáo lại. Nó cộng dồn các bước vật lý từ lúc đủ vòng, nên ván dừng thì việc chờ và mờ cũng đứng yên. Sau mỗi lần gọi `update`, lớp game đọc `wantsShuffle` để rải lại vòng và `ringOpacity` để vẽ vòng mờ. `celebrating` báo cho `game_screen.dart` phát tiếng chuông, rung nhẹ và bọt nước. Nút “Xáo lại” gọi `resetRings()` của lớp game rồi `endCelebration()` của chế độ.
- `color_mode.dart` kế thừa Cổ điển và chỉ thêm `pegGroups`: nhóm màu của từng cọc, từ trái sang phải. Lớp game đọc `pegGroups` khi đếm vòng, để vòng ở trên cọc khác màu không được tính và không phát tiếng “cạch”, và khi dựng bể, để tô màu cọc và vẽ hoa văn của nhóm B. Các chế độ khác trả về `null`: cọc nào cũng nhận mọi vòng. Mỗi nhóm có 5 vòng, nên luật thắng của Cổ điển dùng lại được nguyên vẹn. Kỷ lục nằm ở khóa `best_time_color_ms`.
- `GameScreen` nhận chế độ qua constructor, mặc định là Cổ điển.
- Chơi lại là `restart()` của lớp game: lớp game rải lại các vòng rồi đưa chế độ về Sẵn sàng.

**Dịch vụ.** Mỗi dịch vụ là một lớp nhỏ, được tạo một lần lúc khởi động và truyền xuống qua constructor. `audio.dart` và `haptics.dart` được truyền tới lớp game, vì ba sự kiện của mốc 1 đều do lớp game biết: bấm nút bơm (“bụp”, rung nhẹ), mép vòng va chạm (“tách”) và vòng được tính (“cạch”, rung vừa). Việc thắng ván thì màn hình chơi biết qua trạng thái ván: khi ván chuyển sang Hoàn thành, `game_screen.dart` phát nhạc thắng và rung mạnh, gửi thời gian cho `storage.dart`, rồi mở hộp thoại Kết quả ngay. Khi đủ vòng ở Thư giãn, nó phát tiếng chuông và rung nhẹ. `submitTime` trả lời ngay có phải kỷ lục mới không và ghi xuống máy ở nền, nên hộp thoại không phải chờ. Không truyền hai dịch vụ này thì game im lặng và không rung, như trong test. Chỉ các mép vòng báo va chạm (`enableHitEvents`); va chạm giữa hai vòng bị bỏ qua. `audio.dart` khởi động SoLoud và nạp các tệp âm thanh ở nền, không chặn lúc mở app; chưa nạp xong hoặc khởi động lỗi thì không có tiếng.

## Luồng dữ liệu

```
Nút bơm ──────────────► Lớp game ──► jet.dart ──► lực lên mép vòng
Gia tốc kế ► tilt.dart ► Lớp game ──► trọng lực của thế giới vật lý
                        Lớp game ──► peg_detection.dart ──► số vòng được tính
                        Lớp game ──► audio.dart, haptics.dart (bụp, tách, cạch)
                                                              │
                             Chế độ chơi ◄────────────────────┘
                                  │
                                  ├──► ValueNotifier ──► HUD (đồng hồ, “7/10”)
                                  └──► game_screen.dart, khi Hoàn thành
                                         ├──► audio.dart, haptics.dart (nhạc thắng)
                                         ├──► storage.dart (kỷ lục)
                                         └──► result_dialog.dart
```

## Trạng thái

- Trạng thái của ván (vị trí vòng, đồng hồ, số vòng được tính) nằm trong lớp game và chế độ chơi, không lưu xuống máy. Thoát giữa ván là mất ván.
- Phần HUD của Flutter đọc trạng thái qua `ValueNotifier`. HUD không ghi ngược vào game, trừ bốn lệnh: bấm và nhả nút bơm, tạm dừng, chơi lại, xáo lại.
- Cài đặt là một `ChangeNotifier` đọc và ghi qua `storage.dart`. Mỗi lần mở ván, `app.dart` đọc cài đặt và không truyền cho `GameScreen` thứ đang tắt: âm thanh, rung hoặc gia tốc kế. Trong ván không có lối vào cài đặt, nên cài đặt không đổi giữa ván.

## Dữ liệu lưu trên máy (mốc 2 và mốc 3)

| Khóa | Kiểu | Ý nghĩa |
| --- | --- | --- |
| `best_time_classic_ms` | int | Kỷ lục Cổ điển, mili giây |
| `best_time_color_ms` | int | Kỷ lục Xếp màu, mili giây |
| `settings_sound` | bool | Âm thanh bật hay tắt, mặc định bật |
| `settings_haptics` | bool | Rung bật hay tắt, mặc định bật |
| `settings_tilt` | bool | Nghiêng máy bật hay tắt, mặc định bật |
| `settings_locale` | string | `vi`, `en`, hoặc trống để theo máy |
| `entitlement_full` | bool | Đã mua bản đầy đủ |
| `rounds_completed` | int | Số ván Cổ điển đã hoàn thành ở bản miễn phí, dùng cho quy tắc tần suất quảng cáo |
| `rounds_at_last_ad` | int | Giá trị của `rounds_completed` lúc quảng cáo toàn màn hình gần nhất hiện |

## Mua trong app và quảng cáo (mốc 3)

- Có đúng một sản phẩm không tiêu hao, mã `ringtoy_full_unlock`.
- Quyền bản đầy đủ được lưu ở `entitlement_full` và được đối chiếu lại với store mỗi lần mở app. Có nút khôi phục giao dịch trong cài đặt.
- Đối chiếu chỉ chạy lúc khởi động và không chặn khởi động: app mở với giá trị đã lưu, rồi hỏi store. Store trả lời và có sản phẩm thì quyền là true; store trả lời và không có sản phẩm, như sau khi hoàn tiền, thì quyền là false; store không trả lời được thì giữ giá trị đã lưu. Quyền mất giữa một ván Xếp màu thì ván chạy tiếp, và thẻ bị khóa khi về màn hình chính.
- `purchases.dart` là một `ChangeNotifier` như cài đặt: nó giữ quyền, giá, việc đang xử lý và dòng thông báo của hộp thoại, nên hộp thoại không giữ trạng thái nào của giao dịch. Nó dùng phần chung của `in_app_purchase`, trừ một chỗ: Google Play liệt kê cả giao dịch chưa thanh toán khi khôi phục, nên nó đọc trạng thái thanh toán của Android để không mở bản đầy đủ cho giao dịch ấy. Mọi giao dịch đã thanh toán đều được xác nhận với store (`completePurchase`).
- Test dùng `FakeStore` trong `test/fakes.dart` thay cho store, và chạy lớp `Purchases` thật.
- Không có máy chủ xác thực hóa đơn. Giới hạn đã biết: máy đã root có thể giả quyền này. Với giá 2,99 USD và không có nội dung trực tuyến, rủi ro này được chấp nhận.
- `ads.dart` không bao giờ được gọi khi `entitlement_full` là true.
- Màn hình chơi không chứa quảng cáo khi ván đang ở trạng thái Đang chơi.
- `ads.dart` chỉ khởi tạo và tải quảng cáo sau khi luồng đồng ý báo là được phép.
- Các hàm của `google_mobile_ads` là hàm static nên không thay được trong test. `ads.dart` vì thế có `AdsSdk`, một interface nhỏ gồm chín việc app cần ở SDK, và `GoogleAdsSdk` là bản thật. Lớp `Ads` giữ thứ tự của luồng đồng ý. Test dùng `FakeAdsSdk` trong `test/fakes.dart` và chạy lớp `Ads` thật.
- `main()` chờ `Ads.start()` xong rồi mới `runApp`, nên biểu mẫu đồng ý hiện trên màn hình khởi động, trước màn hình chính. `start()` không bao giờ ném lỗi. `Ads` là lớp thường, không phải `ChangeNotifier`: `canRequestAds` đã cố định khi giao diện được dựng. `privacyOptionsRequired` chỉ đổi thêm một lần, khi câu trả lời của bước cập nhật tới sau thời hạn; màn hình cài đặt đọc nó mỗi lần mở.
- Quảng cáo toàn màn hình: quy tắc tần suất là hàm thuần `shouldShowInterstitial` trong `ads.dart`. `Ads` nhận `Storage` để đếm ván và một đồng hồ để test điều khiển thời gian. `GameScreen` gọi `Ads.roundCompleted()` khi ván thắng, và chờ `Ads.showAfterRound()` sau khi người chơi rời hộp thoại kết quả, rồi mới chơi lại hoặc về màn hình chính. `Ads` chỉ tải quảng cáo khi ván hoàn thành kế tiếp có thể hiện nó: lúc một ván kết thúc và lúc mở app. Tải lỗi thì ván kết thúc sau đó thử lại. `Ads` không theo dõi hạn một giờ của quảng cáo đã tải; quảng cáo quá hạn không hiện được thì người chơi đi tiếp.
- `app.dart` chỉ đưa `Ads` cho ván Cổ điển của người chưa có bản đầy đủ, đọc `Purchases` mỗi lần mở ván. Thư giãn, Xếp màu và người mua giữa phiên vì thế không bao giờ tới quảng cáo toàn màn hình. `GameScreen` đọc lại `Purchases` trước mỗi lần gọi `Ads`, vì quyền có thể tới khi ván đang mở.
- Mã đơn vị quảng cáo (banner và toàn màn hình) đặt bằng `resValue` trong `android/app/build.gradle.kts`: mã thử nghiệm của Google ở `defaultConfig`, mã thật trong [admob-ids.md](admob-ids.md) ở kiểu build `release`. `GoogleAdsSdk` hỏi chúng qua kênh `com.xocami.ringtoy/ads` của `MainActivity`. Code Dart không chứa mã nào, vì bản debug nhúng cả source Dart.
- `Ads` nhận quyền bản đầy đủ theo giá trị đã lưu lúc mở app và không chờ store. Người đã có quyền thì `Ads` không gọi SDK lần nào. Mua giữa phiên thì SDK đã khởi tạo vẫn còn tới khi app đóng; các ô quảng cáo và dòng “Tùy chọn quyền riêng tư” tự ẩn theo `Purchases`.
- `Ads.newBanner()` trả về một `AdBanner`, hoặc `null` khi chưa được phép tải quảng cáo. `AdBanner` là một `ChangeNotifier` giữ một banner từ lúc yêu cầu tới lúc hiện; `load()` chỉ gửi yêu cầu khi chưa có quảng cáo và không có yêu cầu nào đang chờ, nên gọi lại sau khi lỗi là thử lại. SDK khởi tạo xong mới có yêu cầu đầu tiên. Không có bộ hẹn giờ thử lại.
- `HomeScreen` tải banner của nó khi mở app, và thử lại mỗi lần người chơi quay về nếu lần trước lỗi. `GameScreen` tải banner của hộp thoại kết quả khi mở ván Cổ điển và sau mỗi lần “Chơi lại”, để lúc ván xong đã biết có quảng cáo hay không. `AdSlot` hủy banner của nó khi rời màn hình.
- Mức nội dung PG được đặt trong `GoogleAdsSdk.initialize()`, trước `MobileAds.initialize()`, ngoài cấu hình trên AdMob.
- Cờ build `--dart-define=UMP_TEST_DEVICE=<mã băm của máy>` làm UMP SDK coi máy đó là ở châu Âu, để thử biểu mẫu. Mã băm được UMP SDK in ra logcat ở lần chạy đầu. Bản phát hành không bật cờ này.
- SDK quảng cáo mặc định bắt đầu đo lường ngay khi app mở, trước cả `main()`. Manifest đặt `com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT` là `true` để việc đó chờ tới `MobileAds.initialize()`, tức là sau luồng đồng ý, và không bao giờ xảy ra với người đã có bản đầy đủ.
- Mã app AdMob trong manifest là `${admobAppId}`, đặt trong `android/app/build.gradle.kts`: mã thử nghiệm ở `defaultConfig`, mã thật ở kiểu build `release`. `test/ad_ids_test.dart` giữ cả hai điều này.
- Quy tắc tần suất, vị trí từng quảng cáo và luồng đồng ý nằm ở [06-release.md](06-release.md). Bố cục ô quảng cáo nằm ở [05-screens.md](05-screens.md).

## Vòng đời app

- App mất focus khi ván đang chơi: vào nền, kéo thanh thông báo xuống, hoặc cửa sổ khác được focus khi chia đôi màn hình. Ván chuyển sang Tạm dừng và màn hình chơi mở hộp thoại Tạm dừng. Ván ở trạng thái khác thì không đổi.
- App vào nền: hủy đăng ký gia tốc kế, dừng âm thanh.
- App quay lại: ván giữ trạng thái Tạm dừng cho đến khi người chơi bấm Tiếp tục; gia tốc kế được đăng ký lại khi ván rời Tạm dừng.
- Màn hình chơi giữ màn hình sáng suốt lúc mở, trừ khi ván đang Tạm dừng hoặc đã Hoàn thành, và không phụ thuộc cài đặt nghiêng máy, vì gia tốc kế không tính là thao tác chạm. Khi app vào nền, vật lý tự dừng nhờ `FlameGame.pauseWhenBackgrounded`.
- Gia tốc kế chỉ được đăng ký khi màn hình chơi đang mở, cài đặt nghiêng máy đang bật và ván không ở Tạm dừng. Ngoài ra màn hình cài đặt nghe nó tới số đọc hoặc lỗi đầu tiên, để biết máy có cảm biến không.
- Máy không có gia tốc kế: dòng “Nghiêng máy” trong cài đặt hiện tắt và bị vô hiệu, giá trị đã lưu giữ nguyên, trọng lực cố định hướng xuống đáy bể.

## Hiệu năng

- Tổng số vật thể vật lý: 10 vòng, 2 cọc, 4 thành bể. Giới hạn trên cho mọi kiểu máy sau này là 30 vật thể.
- Bọt nước là hình vẽ, không có thân vật lý.
- Mục tiêu 60 khung hình mỗi giây ở bản profile, trên máy Android yếu nhất mượn được. Model của máy được ghi lại lúc kiểm.

## Test

| Loại | Phạm vi | Chạy bằng |
| --- | --- | --- |
| Test tự động | Năm file hàm thuần, luật của từng chế độ, đọc ghi kỷ lục. Ứng với tiêu chí 1 đến 6, 14 và 15 của spec. | `flutter test` |
| Mô phỏng không màn hình | Lớp game chạy trên Box2D thật trong `flutter test`: vòng không lọt ra ngoài bể và không xuyên qua cọc, thời gian rơi của tiêu chí 7, nhịp bơm đẩy và lộn vòng, vòng luồn vào cọc và chồng lên nhau, vòng rơi ngang không đọng lại trên đỉnh cọc. Test này bắt lỗi khi đổi thông số, không thay cho việc thử tay. | `flutter test` |
| Thử tay trên máy thật | Cảm giác, nghiêng máy, rung, độ trễ âm thanh, hiệu năng. Ứng với tiêu chí 7 đến 13 của spec. | Danh sách kiểm trong spec |

Mỗi ticket làm trên một nhánh riêng và mở PR vào `main`. Một workflow GitHub Actions chạy `flutter analyze` và `flutter test` trên mỗi PR và mỗi lần push lên `main`. Trước mỗi commit, hai lệnh này cũng được chạy trên máy phát triển.

Cảm giác chơi không test tự động được. Máy ảo không có gia tốc kế và rung thật, nên mọi tiêu chí về cảm giác phải kiểm trên điện thoại thật. Trong issue, các tiêu chí này được đánh dấu “(kiểm trên máy thật)”.

## Giới hạn đã biết và điểm cần kiểm tra

| Điểm | Tình trạng | Khi nào xử lý |
| --- | --- | --- |
| Đối chiếu với API của `flame_forge2d` 0.20 | Đã xong ở lát đầu. Thân hai mép là một `BodyDef` với hai hình `Circle`. Trọng lực đổi lúc đang chạy bằng setter `Forge2DWorld.gravity`, setter này đánh thức mọi thân | Xong |
| `forge2d` 0.15 là thư viện C, build bằng hook lúc compile | Build Android cần NDK, build iOS cần Xcode. `flutter test` cần trình biên dịch C trên máy chạy test; máy phát triển và CI đều đã có | Kiểm lại phần iOS ở mốc 5 |
| Thế giới vật lý native không tự giải phóng | Lớp game hủy nó trong `onDispose`. Hot restart bỏ qua bước này nên rò một thế giới mỗi lần; Box2D cho tối đa 128 thế giới trong một tiến trình. Gặp lỗi tạo thế giới thì chạy lại app | Chỉ ảnh hưởng lúc phát triển |
| Bước thời gian đi theo khung hình | Chỉ chặn trên ở 1/30 giây, không dùng bước cố định. Cùng một nhịp bơm đẩy vòng lên 6,3 đơn vị ở 30 khung hình mỗi giây, 5,9 ở 60 và 5,7 ở 120 (đo trong mô phỏng không màn hình, độ lệch ngẫu nhiên tắt) | Ticket đo khung hình của mốc 1 |
| Mặc định của Box2D được giữ nguyên | 4 bước con mỗi khung hình, thân đứng yên thì ngủ, va chạm chậm hơn 1 đơn vị/giây không nảy. Các số này không nằm trong lớp thông số. Riêng ngưỡng báo va chạm được hạ từ 1 xuống 0,5 đơn vị/giây (`hitEventThreshold`), để thanh trượt `tachMinSpeed` xuống được tới đó | Xem lại nếu việc chỉnh thông số cần tới |
| `ChainDef` của Box2D v3 chỉ va chạm một phía | Thành bể dùng bốn hộp dày và đáy dốc dùng các đa giác lồi, không dùng chuỗi đoạn thẳng | Lưu ý khi thêm vật cản tĩnh |
| Box2D từ chối đa giác quá mỏng | Hai vòi gần như trùng nhau cho một đoạn đáy dốc rất hẹp. `tank_floor.dart` bỏ qua đoạn hẹp hơn 0,02 đơn vị; con số này không nằm trong lớp thông số vì nó là giới hạn của Box2D, không phải của game | Chấp nhận |
| Thân tĩnh bị dời không đánh thức thân đang ngủ | `applyParams()` dời cọc và đặt lại trọng lực; setter trọng lực đánh thức mọi thân, nên vòng bị cọc đè lên được đẩy ra | Lưu ý khi dời vật cản tĩnh |
| Vòng dựng nghiêng tựa vào cọc | Vòng rơi ngang, lệch tâm một cọc khoảng 0,58 đến 0,72 đơn vị về phía cọc kia thì trượt khỏi đỉnh cọc rồi dừng ở thế dựng nghiêng: một mép trên đáy bể, mép kia tựa vào cọc kia, do ma sát của đáy bể giữ. Thế này nằm giữa hai cọc, ngoài vùng lực của cả hai vòi. Có cả khi cọc có ma sát (đo trong mô phỏng) | Buổi thử máy thật sau khi có nghiêng máy |
| Vòng dựng đứng đúng trục cọc | Mép dưới nằm đúng trục cọc thì vòng đứng cân bằng trên đỉnh cọc rồi ngủ; lệch 0,0005 đơn vị là đã trượt xuống | Chấp nhận |
| Rải vòng bằng cách thử lại | Mỗi vòng thử tối đa 100 vị trí; hết lượt thì nhận vị trí cuối, có thể đè lên vòng khác hoặc cắt trục cọc. Với bố cục mặc định chưa gặp | Khi có kiểu máy chật hơn |
| Elip của vòng cao hơn thân va chạm | Vòng được vẽ như nhìn từ hơi cao: nửa trục đứng của elip là 0,3 đơn vị, trong khi thân va chạm chỉ cao 0,4 (hai mép bán kính 0,2). Vì vậy vòng nằm ở đáy lấn xuống dưới đáy bể khoảng 0,1 đơn vị, và phần đó bị cửa sổ bể cắt | Chấp nhận: đã thử trên máy thật, giữ 0,3 và 0,1 |
| Độ trễ của tiếng “bụp” trên Android | `flutter_soloud` được chọn thẳng, không qua `flame_audio`: `FlameAudio.createPool` dùng chế độ `mediaPlayer`, còn `FlameAudio.play` tạo một player mới, qua 3 đến 4 lần gọi kênh nền tảng, ở mỗi tiếng; tiếng “tách” lại phát dày với âm lượng riêng mỗi lần. SoLoud phát bằng một lệnh FFI đồng bộ, `bufferSize` mặc định 2048 mẫu (khoảng 46 ms). Mặc định SoLoud dừng đầu ra 0,5 s sau tiếng cuối; trên Xiaomi 13T (Android 16), logcat cho thấy lần bấm sau đó phải chờ khoảng 185 ms để đầu ra chạy lại, dù Dart gọi phát chỉ 2 ms sau khi chạm. Vì vậy `audio.dart` giữ đầu ra chạy (im lặng) khi app hiện trên màn hình và cho dừng khi app ẩn; đổi lại, app giữ đầu ra âm thanh suốt lúc đang mở. Thử tay trên Xiaomi 13T ngày 21/12/2026, bản profile: tiếng “bụp” và rung đến ngay khi chạm, không cảm thấy trễ, nên giữ `flutter_soloud` và `bufferSize` 2048. Chưa có số trung vị từ chạm tới tiếng. Nếu một máy khác thấy trễ: gõ nút bơm bằng móng tay 20 lần, ghi âm bằng máy khác, đo từ tiếng móng tay tới đầu tiếng “bụp” trong Audacity, lấy trung vị; trên 80 ms thì hạ `bufferSize` xuống 1024 rồi 512 | Xong trên Xiaomi 13T; kiểm lại trên máy yếu ở ticket đo khung hình |
| Mức rung trên Android | Không dùng `HapticFeedback`: trên Android, `lightImpact` và `mediumImpact` của Flutter gọi `VIRTUAL_KEY` và `KEYBOARD_TAP`, mà theo hiểu biết của nhóm (chưa kiểm chứng) Android gốc cho ra cùng một hiệu ứng. Kênh Kotlin dùng `EFFECT_CLICK` cho rung nhẹ và `EFFECT_HEAVY_CLICK` cho rung vừa. Rung mạnh khi thắng ván là một nhịp 250 ms ở cường độ tối đa, vì không có hiệu ứng dựng sẵn nào mạnh hơn mức vừa (Android 7 không chỉnh được cường độ); thử tay trên Xiaomi 13T ngày 22/12/2026: đạt. Thử tay trên Xiaomi 13T ngày 21/12/2026: hai mức nhẹ và vừa phân biệt được. Máy Android 9 trở xuống dùng rung một lần với thời lượng và cường độ dự phòng, chưa thử | Xong trên Xiaomi 13T |
| Rung không theo cài đặt phản hồi chạm trên Android 10 đến 12 | Từ Android 13, rung gắn `USAGE_TOUCH` nên tắt phản hồi chạm của máy thì game không rung; máy cũ hơn vẫn rung. Công tắc rung riêng của game ở mốc 2 | Chấp nhận |
| iOS chưa có rung | Kênh rung chỉ có ở `MainActivity`; trên iOS lời gọi không có ai trả lời nên máy không rung | Mốc 5 |
| Màn hình tự tắt khi người chơi chỉ nghiêng máy | Chưa kiểm tra. Nếu xảy ra thì thêm một gói giữ màn hình sáng | Trong mốc 1 |
| Không có phân tích sử dụng và báo lỗi | Chỉ có số liệu của Play Console và App Store Connect | Xem lại sau khi phát hành |
| Máy phát triển là Windows, không build được iOS | Chờ có máy Mac | Mốc 5 |

## Tạo ảnh bằng Asset House

Asset House được gọi bằng đường dẫn đầy đủ, không thêm vào PATH. Ứng dụng phải đang mở, và khóa Google AI Studio nằm trong ứng dụng. Trong PowerShell:

```powershell
$ah = "$env:LOCALAPPDATA\Programs\Asset House\resources\asset-house.cmd"
& $ah --json targets
& $ah --target <id> capabilities
& $ah --target <id> run workspace.tree
& $ah --target <id> run --canvas <số> --params-file batch.json generation.submit
& $ah --target <id> wait --canvas <số> <id của đợt>
& $ah --target <id> run --canvas <số> --params-file asset.json --out anh.png assets.render
```

- `targets` còn liệt kê các phiên cũ ở trạng thái `unresolved`, nên `--target desktop` báo lỗi. Lấy `id` của phiên có trạng thái `active`.
- `capabilities` in mọi lệnh cùng tham số của nó. `batch.json` có dạng `{"id": "<32 ký tự hex>", "items": [{"model": "gemini-nano-banana-3", "prompt": "…", "refs": ["<id ảnh>"], "ratio": "9:16", "quality": "2K"}]}`; `asset.json` có dạng `{"id": "<id ảnh>"}`.
- `refs` chỉ nhận ảnh nằm cùng canvas; ảnh ở canvas khác làm đợt tạo ảnh báo lỗi “Reference image not found.” và không tạo ảnh nào. Muốn dùng ảnh concept ở canvas mới thì lưu nó ra tệp bằng `assets.render`, rồi nhập vào bằng `run --canvas <số> --in concept.png assets.import`.
- Ảnh của Ring Toy nằm trong project `ring_toy`, mỗi nhóm ảnh một canvas. Ảnh gốc ở lại Asset House; chỉ ảnh đã xử lý mới vào `assets/images/`. Biểu tượng app không nằm ở đó: các cỡ cho Android ở thư mục `res` của Android, còn ảnh cho trang store ở `docs/store/`, để không bị đóng vào app.
- Mỗi lần tạo ảnh có thể tốn tiền trên khóa của tác giả.

## Thứ tự dựng mốc 1

Mốc 1 được dựng theo lát dọc: mỗi lát chạy được trên điện thoại thật khi xong. Mỗi hàm thuần được viết cùng test của nó, trong lát đầu tiên dùng tới nó.

1. Tạo dự án Flutter với id `com.xocami.ringtoy`, thay `.gitignore`, khóa chiều dọc, thêm workflow CI.
2. Lát đầu: bể, vài vòng rơi dưới trọng lực cố định, và một nút bơm nối với nhịp bơm. `jet.dart` và test của nó được viết ở đây.
3. Bảng chỉnh thông số. Từ lát này, mọi lát sau đều chỉnh được ngay trên máy.
4. Đủ 10 vòng, 2 cọc và nút bơm thứ hai; vẽ nước, vòng hai lớp và cọc theo design system.
5. Nghiêng máy: `tilt.dart` cùng test, nối gia tốc kế với trọng lực.
6. Vòng trên cọc: `peg_detection.dart` cùng test, và bộ đếm trên màn hình.
7. Tiếng, rung và bọt nước.
8. Chỉnh trên máy thật, trả lời bảy câu hỏi của spec, khóa bộ thông số, rồi ký duyệt mốc 1.
