# Ring Toy: Thiết kế hệ thống

20/12/2026 · Trạng thái: bản nháp, viết trước bản thử cảm giác

Tài liệu này mô tả stack, cấu trúc code và cách các phần nối với nhau. Luật chơi và các con số vật lý nằm ở [02-game-spec.md](02-game-spec.md). Token và component nằm ở [04-design-system.md](04-design-system.md).

Phần đánh dấu **(bản thử)** cần có ngay trong bản thử cảm giác. Phần đánh dấu **(MVP)** chỉ làm sau khi bản thử đạt.

## Stack

Phiên bản dưới đây là bản mới nhất trên pub.dev vào ngày 20/12/2026. Ràng buộc SDK của từng gói đều khớp với Flutter đang cài trên máy phát triển. Chưa chạy `flutter pub get` với cả bộ, nên chưa biết các gói có xung đột phụ thuộc với nhau hay không.

| Thành phần | Lựa chọn | Phiên bản | Giai đoạn |
| --- | --- | --- | --- |
| SDK | Flutter, Dart | 3.50.1, 3.14.0 | Bản thử |
| Game engine | `flame` | 1.38.2 | Bản thử |
| Vật lý 2D | `flame_forge2d` (kéo theo `forge2d` 0.15) | 0.20.0 | Bản thử |
| Gia tốc kế | `sensors_plus` | 7.1.1 | Bản thử |
| Âm thanh | `flame_audio` | 2.12.2 | Bản thử |
| Rung | `HapticFeedback` có sẵn của Flutter | không cần gói | Bản thử |
| Lưu trữ | `shared_preferences` | 2.5.6 | MVP |
| Mua trong app | `in_app_purchase` | 3.3.2 | MVP |
| Quảng cáo | `google_mobile_ads` | 9.3.0 | MVP |
| Song ngữ | `flutter_localizations` và công cụ gen-l10n có sẵn | theo SDK | MVP |

Không dùng gói quản lý trạng thái, gói điều hướng, Firebase hay máy chủ.

Phiên bản Android và iOS tối thiểu sẽ ghi lại khi tạo dự án, theo mặc định của Flutter 3.50 và yêu cầu của `google_mobile_ads`.

## Vì sao chọn Flutter + Flame + Forge2D

Lựa chọn còn lại là Unity. Ring Toy không dùng lại gì của Tile Toy, nên lợi thế “đã có sẵn khung” không được tính.

| Tiêu chí | Flutter + Flame + Forge2D | Unity |
| --- | --- | --- |
| Vật lý 2D cho khoảng 12 vật thể | Đủ dùng; Forge2D là bản Dart của Box2D | Mạnh hơn mức cần |
| Chỉnh cảm giác | Bảng thanh trượt trong app, chỉnh ngay trên máy thật | Chỉnh trực quan trong Editor, nhưng nghiêng máy và rung không thử được trong Editor |
| Làm việc với Claude Code | Toàn bộ là code | Nhiều thao tác trong Editor |
| Dung lượng app | Nhỏ hơn | Lớn hơn |
| Quy trình sẵn có | Xocami đã có nhiều dự án Flutter, quy trình build và phát hành đã quen | Phải dựng lại quy trình build và phát hành |

Điểm quyết định: nghiêng máy và rung là hai phần chính của cảm giác chơi, và chỉ thử được trên máy thật. Vì vậy công cụ chỉnh trong Editor của Unity mất phần lớn giá trị, còn một bảng chỉnh thông số chạy ngay trong app thì dùng được ở mọi nơi.

## Cấu trúc thư mục

```
lib/
  main.dart                  Khởi động, khóa chiều dọc
  app.dart                   MaterialApp, theme, ngôn ngữ, điều hướng        (MVP)
  game/
    ring_toy_game.dart       Lớp game Forge2D: dựng bể, nối input với vật lý  (bản thử)
    physics_params.dart      Mọi thông số vật lý và bố cục, ở một chỗ         (bản thử)
    jet.dart                 Tính lực nhịp bơm tại một điểm, hàm thuần        (bản thử)
    tilt.dart                Bộ lọc nghiêng và đổi gia tốc kế thành trọng lực (bản thử)
    peg_detection.dart       Kiểm tra vòng trên cọc, hàm thuần                (bản thử)
    components/
      tank.dart              Bốn thành bể                                     (bản thử)
      ring.dart              Thân vòng hai mép, vẽ hai lớp                    (bản thử)
      peg.dart               Cọc                                              (bản thử)
      bubbles.dart           Bọt nước, chỉ là hình vẽ                         (bản thử)
    modes/
      game_mode.dart         Trạng thái ván và luật chung                     (MVP)
      classic_mode.dart      Luật Cổ điển                                     (MVP)
      relax_mode.dart        Luật Thư giãn                                    (MVP)
      color_mode.dart        Luật Xếp màu                                     (MVP)
  services/
    audio.dart               Phát âm thanh, giới hạn tần suất                 (bản thử)
    haptics.dart             Rung theo ba mức                                 (bản thử)
    storage.dart             Kỷ lục, cài đặt, quyền bản đầy đủ                (MVP)
    purchases.dart           Mua và khôi phục bản đầy đủ                      (MVP)
    ads.dart                 Banner, quảng cáo toàn màn hình, xin đồng ý      (MVP)
  ui/
    tokens.dart              Mọi token màu, chữ, khoảng cách, chuyển động     (MVP)
    game_screen.dart         GameWidget, hai nút bơm, HUD                     (bản thử)
    tuning_panel.dart        Bảng chỉnh thông số, chỉ có ở bản debug          (bản thử)
    home_screen.dart         Chọn chế độ                                      (MVP)
    settings_screen.dart     Âm thanh, rung, nghiêng máy, ngôn ngữ            (MVP)
    pause_dialog.dart        Tạm dừng                                         (MVP)
    result_dialog.dart       Kết quả ván Cổ điển và Xếp màu                   (MVP)
    paywall_dialog.dart      Mua và khôi phục bản đầy đủ                      (MVP)
  l10n/
    app_en.arb, app_vi.arb                                                    (MVP)
assets/
  audio/                     Bốn tệp âm thanh                                 (bản thử)
  fonts/                     Nunito                                           (MVP)
test/
  jet_test.dart, tilt_test.dart, peg_detection_test.dart                     (bản thử)
  classic_mode_test.dart, storage_test.dart                                  (MVP)
```

Trong bản thử, `main.dart` mở thẳng `game_screen.dart`.

## Các phần và trách nhiệm

**Lớp game.** Giữ thế giới vật lý, tạo bể, vòng và cọc theo `physics_params.dart`. Mỗi khung hình nó làm bốn việc theo thứ tự: đặt trọng lực theo `tilt.dart`, áp lực nhịp bơm lên từng mép vòng theo `jet.dart`, cho vật lý tiến một bước, rồi kiểm tra vòng trên cọc bằng `peg_detection.dart`. Bước thời gian mỗi khung hình bị chặn trên ở 1/30 giây, để một khung hình bị khựng không làm vòng xuyên qua cọc.

**Ba hàm thuần.** `jet.dart`, `tilt.dart` và `peg_detection.dart` không phụ thuộc Flame, Forge2D hay cảm biến; chúng chỉ nhận số và trả số. Đây là nơi chứa mọi công thức của spec, và là phần được test tự động.

- `jet.dart`: nhận vị trí một điểm, vị trí vòi, thời gian từ lúc bấm và các thông số; trả về gia tốc tại điểm đó.
- `tilt.dart`: nhận số đọc gia tốc kế và trạng thái bộ lọc; trả về vectơ trọng lực trong bể.
- `peg_detection.dart`: nhận hai tâm mép vòng và hai đầu trục cọc; trả về vòng có ở trên cọc hay không. Phần đếm 0,3 giây liên tục nằm trong lớp game.

**Thông số.** `physics_params.dart` là một lớp duy nhất chứa mọi con số trong bảng “Thông số khởi điểm” của spec, cùng vị trí cọc và vòi. Không con số vật lý nào được viết ở nơi khác.

**Bảng chỉnh thông số.** Chỉ có trong bản debug. Mỗi thông số có một thanh trượt, thay đổi có hiệu lực ngay. Có một công tắc đổi giữa nhịp bơm theo lần bấm và phun liên tục khi giữ, và một nút chép toàn bộ giá trị hiện tại ra clipboard dạng JSON. Khi đã ưng, giá trị được dán lại thành giá trị mặc định trong `physics_params.dart`.

**Chế độ chơi.** Mỗi chế độ nhận số vòng đang được tính từ lớp game và quyết định trạng thái ván: khi nào chạy đồng hồ, khi nào thắng, khi nào xáo lại. Chế độ không chạm vào vật lý, trừ việc yêu cầu lớp game đặt lại vị trí các vòng.

**Dịch vụ.** Mỗi dịch vụ là một lớp nhỏ, được tạo một lần lúc khởi động và truyền xuống qua constructor.

## Luồng dữ liệu

```
Nút bơm ──────────────► Lớp game ──► jet.dart ──► lực lên mép vòng
Gia tốc kế ► tilt.dart ► Lớp game ──► trọng lực của thế giới vật lý
                        Lớp game ──► peg_detection.dart ──► số vòng được tính
                                                              │
                             Chế độ chơi ◄────────────────────┘
                                  │
                                  ├──► ValueNotifier ──► HUD (đồng hồ, “7/10”)
                                  ├──► audio.dart, haptics.dart
                                  └──► storage.dart (kỷ lục)
```

## Trạng thái

- Trạng thái của ván (vị trí vòng, đồng hồ, số vòng được tính) nằm trong lớp game và chế độ chơi, không lưu xuống máy. Thoát giữa ván là mất ván.
- Phần HUD của Flutter đọc trạng thái qua `ValueNotifier`. HUD không ghi ngược vào game, trừ ba lệnh: bấm nút bơm, tạm dừng, chơi lại.
- Cài đặt là một `ChangeNotifier` đọc và ghi qua `storage.dart`.

## Dữ liệu lưu trên máy (MVP)

| Khóa | Kiểu | Ý nghĩa |
| --- | --- | --- |
| `best_time_classic_ms` | int | Kỷ lục Cổ điển, mili giây |
| `best_time_color_ms` | int | Kỷ lục Xếp màu, mili giây |
| `settings_sound` | bool | Âm thanh bật hay tắt, mặc định bật |
| `settings_haptics` | bool | Rung bật hay tắt, mặc định bật |
| `settings_tilt` | bool | Nghiêng máy bật hay tắt, mặc định bật |
| `settings_locale` | string | `vi`, `en`, hoặc trống để theo máy |
| `entitlement_full` | bool | Đã mua bản đầy đủ |
| `rounds_completed` | int | Số ván Cổ điển đã hoàn thành, dùng cho quy tắc tần suất quảng cáo |

## Mua trong app và quảng cáo (MVP)

- Có đúng một sản phẩm không tiêu hao, mã `ringtoy_full_unlock`.
- Quyền bản đầy đủ được lưu ở `entitlement_full` và được đối chiếu lại với store mỗi lần mở app. Có nút khôi phục giao dịch trong cài đặt.
- Không có máy chủ xác thực hóa đơn. Giới hạn đã biết: máy đã root có thể giả quyền này. Với giá 2,99 USD và không có nội dung trực tuyến, rủi ro này được chấp nhận.
- `ads.dart` không bao giờ được gọi khi `entitlement_full` là true.
- Màn hình chơi không chứa quảng cáo khi ván đang ở trạng thái Đang chơi.
- `ads.dart` chỉ khởi tạo và tải quảng cáo sau khi luồng đồng ý báo là được phép.
- Quy tắc tần suất, vị trí từng quảng cáo và luồng đồng ý nằm ở [06-release.md](06-release.md). Bố cục ô quảng cáo nằm ở [05-screens.md](05-screens.md).

## Vòng đời app

- App vào nền: tạm dừng ván, dừng vật lý, hủy đăng ký gia tốc kế, dừng âm thanh.
- App quay lại: giữ trạng thái Tạm dừng cho đến khi người chơi bấm tiếp tục; đăng ký lại gia tốc kế.
- Gia tốc kế chỉ được đăng ký khi màn hình chơi đang mở và cài đặt nghiêng máy đang bật.
- Máy không có gia tốc kế: cài đặt nghiêng máy tự tắt, trọng lực cố định hướng xuống đáy bể.

## Hiệu năng

- Tổng số vật thể vật lý: 10 vòng, 2 cọc, 4 thành bể. Giới hạn trên cho mọi kiểu máy sau này là 30 vật thể.
- Bọt nước là hình vẽ, không có thân vật lý.
- Mục tiêu 60 khung hình mỗi giây trên máy Android giá rẻ dùng để thử.

## Test

| Loại | Phạm vi | Chạy bằng |
| --- | --- | --- |
| Test tự động | Ba hàm thuần, luật của từng chế độ, đọc ghi kỷ lục. Ứng với tiêu chí 1 đến 6 của spec. | `flutter test` |
| Thử tay trên máy thật | Cảm giác, nghiêng máy, rung, độ trễ âm thanh, hiệu năng. Ứng với tiêu chí 7 đến 13 của spec. | Danh sách kiểm trong spec |

Trước mỗi commit chạy `flutter analyze` và `flutter test`. Chưa có CI.

Cảm giác chơi không test tự động được. Máy ảo không có gia tốc kế và rung thật, nên bản thử phải chạy trên điện thoại thật.

## Giới hạn đã biết và điểm cần kiểm tra

| Điểm | Tình trạng | Khi nào xử lý |
| --- | --- | --- |
| Tài liệu này chưa đối chiếu với API của `flame_forge2d` 0.20 | Phần đổi trọng lực lúc đang chạy và cách tạo thân hai mép cần đọc tài liệu của gói | Khi dựng khung bản thử |
| Độ trễ của `flame_audio` trên Android | Chưa đo. Nếu tiếng “bụp” trễ thấy rõ thì đổi sang gói âm thanh độ trễ thấp | Trong bản thử |
| `HapticFeedback` chỉ có vài mức rung cố định | Nếu ba mức không đủ phân biệt thì thêm một gói rung | Trong bản thử |
| Màn hình tự tắt khi người chơi chỉ nghiêng máy | Chưa kiểm tra. Nếu xảy ra thì thêm một gói giữ màn hình sáng | Trong bản thử |
| Không có phân tích sử dụng và báo lỗi | Chỉ có số liệu của Play Console và App Store Connect | Xem lại sau khi phát hành |
| `.gitignore` hiện tại là mẫu của repo Flutter SDK, không phải mẫu cho app; nó bỏ qua `*.lock`, tức là cả `pubspec.lock` | Cần thay bằng `.gitignore` do `flutter create` sinh ra | Khi tạo dự án |

## Thứ tự dựng bản thử

1. Tạo dự án Flutter với id `com.xocami.ringtoy`, thay `.gitignore`, khóa chiều dọc.
2. Viết ba hàm thuần cùng test của chúng.
3. Dựng bể, vòng, cọc; cho vòng rơi dưới trọng lực cố định.
4. Nối hai nút bơm với nhịp bơm.
5. Nối gia tốc kế với trọng lực.
6. Thêm kiểm tra vòng trên cọc và bộ đếm trên màn hình.
7. Thêm tiếng, rung và bọt nước.
8. Thêm bảng chỉnh thông số, rồi chỉnh trên máy thật.
