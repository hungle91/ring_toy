# Ring Toy: Phát hành và tuân thủ

20/12/2026 · Trạng thái: bản nháp, đã sửa theo kế hoạch build năm mốc

Tài liệu này chốt sản phẩm mua trong app, quy tắc quảng cáo, và danh sách việc phải xong trước khi nộp lên Google Play và App Store. Android phát hành trước, ở mốc 4. iOS phát hành sau, ở mốc 5, khi có máy Mac để build.

Chính sách của store thay đổi thường xuyên. Các yêu cầu có ghi nguồn đã được tra vào ngày 20/12/2026; mọi yêu cầu cần được kiểm tra lại ngay trước khi nộp.

## Định danh

| Mục | Giá trị |
| --- | --- |
| Tên trên store | Ring Toy: Water Ring Toss (25 ký tự) |
| Tên dưới biểu tượng app | Ring Toy |
| Application id và bundle id | `com.xocami.ringtoy` |
| Phiên bản đầu | 1.0.0, số build 2 trở lên; số 1 đã dùng cho bản thử nội bộ đầu tiên |
| Danh mục | Trò chơi, nhóm Casual |
| Giá app | Miễn phí |

## Sản phẩm mua trong app

| Mục | Giá trị |
| --- | --- |
| Mã sản phẩm | `ringtoy_full_unlock`, giống nhau trên cả hai store |
| Loại | Mua một lần, không tiêu hao (non-consumable) |
| Giá gốc | 2,99 USD; các nước khác theo bảng giá tự quy đổi của store |
| Tên hiển thị | Bản đầy đủ / Full version |
| Mô tả | Gỡ toàn bộ quảng cáo và mở chế độ Xếp màu / Remove all ads and unlock Color Match |

Quy tắc:

- Người đã mua không bao giờ thấy quảng cáo, kể cả banner.
- Nút khôi phục giao dịch có ở cài đặt và ở hộp thoại bản đầy đủ. App Store yêu cầu có nút này cho sản phẩm không tiêu hao.
- Giá hiển thị trong app luôn lấy từ store, không viết cứng.

## Quy tắc quảng cáo

Chỉ áp dụng cho người chưa mua bản đầy đủ.

**Banner**

- Xuất hiện ở hai nơi: đáy màn hình chính và đáy hộp thoại kết quả.
- Không bao giờ xuất hiện trên màn hình chơi khi ván chưa kết thúc.
- Cách mọi phần tử bấm được ít nhất 24 điểm.
- Cỡ cố định 320 × 50.

**Quảng cáo toàn màn hình**

- Chỉ hiện sau khi một ván Cổ điển kết thúc và người chơi đã bấm “Chơi lại” hoặc “Màn hình chính”.
- Nhiều nhất một lần cho mỗi 3 ván hoàn thành: chỉ hiện khi đã có ít nhất 3 ván hoàn thành kể từ lần hiện trước. Một lần bị bỏ qua thì ván hoàn thành kế tiếp thử lại, không chờ thêm 3 ván.
- Hai lần hiện cách nhau ít nhất 3 phút, tính từ lúc quảng cáo trước đóng. Mốc này chỉ giữ trong một lần mở app; số ván thì lưu trên máy.
- Không hiện trong 2 ván hoàn thành đầu tiên sau khi cài app.
- Không bao giờ hiện ở Thư giãn, khi đang giữa ván, khi mở app, hoặc khi thoát app.
- Nếu quảng cáo chưa tải xong hoặc không hiện được tại thời điểm cần hiện thì bỏ qua, không bắt người chơi chờ.
- Người không cho phép yêu cầu quảng cáo vẫn được đếm số ván, nhưng không có quảng cáo nào được tải.

Xếp màu là chế độ của bản đầy đủ nên không có quảng cáo.

**Cấu hình AdMob**

- Không đánh dấu app là hướng tới trẻ em, vì đối tượng là 13+.
- Giới hạn nội dung quảng cáo ở mức PG, cả trên AdMob và trong code.
- Bản debug chỉ dùng mã quảng cáo thử nghiệm của Google. Mã thật chỉ có trong bản release.
- Đặt file `app-ads.txt` trên website của Xocami.

## Đồng ý và quyền riêng tư

**Biểu mẫu đồng ý quảng cáo.** Google yêu cầu dùng một nền tảng quản lý đồng ý đã được chứng nhận khi phục vụ quảng cáo cho người dùng ở Khu vực Kinh tế châu Âu, Vương quốc Anh và Thụy Sĩ. Ring Toy dùng UMP SDK của Google, đã có sẵn trong gói `google_mobile_ads`.

Thứ tự bắt buộc mỗi lần mở app:

1. Yêu cầu cập nhật thông tin đồng ý.
2. Hiện biểu mẫu đồng ý nếu SDK báo là cần.
3. Chỉ khởi tạo và tải quảng cáo sau khi SDK báo là được phép yêu cầu quảng cáo.

App chờ bước 1 nhiều nhất 2 giây, để mạng chậm không giữ người chơi ở màn hình khởi động. Hết 2 giây hoặc bước 1 lỗi thì lần mở đó không hiện biểu mẫu và không thử lại; câu trả lời tới muộn không mở biểu mẫu, để biểu mẫu không bật lên giữa ván, và chỉ được dùng để biết cài đặt có cần dòng “Tùy chọn quyền riêng tư” hay không. Bước 3 vẫn chạy: SDK trả lời theo đồng ý đã lưu từ lần mở trước, nên người đã trả lời biểu mẫu vẫn có quảng cáo, còn người chưa trả lời thì lần mở đó không có quảng cáo. Bước 2 không có thời hạn.

Người đã có bản đầy đủ lúc mở app không đi qua bước nào trong ba bước trên.

Trên Android, manifest đặt `com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT` để SDK quảng cáo không đo lường gì trước bước 3.

Thử biểu mẫu trên máy thật: build với `--dart-define=UMP_TEST_DEVICE=<mã băm của máy>` để UMP SDK coi máy là ở châu Âu, và xóa dữ liệu app để quay lại lần mở đầu tiên.

Ngoài biểu mẫu cho châu Âu, AdMob cần thêm biểu mẫu cho các bang Hoa Kỳ có luật quyền riêng tư, để người chơi ở đó từ chối việc bán hoặc chia sẻ dữ liệu. Chính sách riêng tư dựa vào biểu mẫu này.

Nếu SDK báo là cần lối vào tùy chọn quyền riêng tư, dòng “Tùy chọn quyền riêng tư” hiện trong cài đặt và mở lại biểu mẫu.

**Hộp thoại theo dõi của iOS.** Thông báo App Tracking Transparency được cấu hình chung với biểu mẫu đồng ý trong mục Privacy & messaging của AdMob, để UMP SDK hiện biểu mẫu đồng ý trước và hộp thoại của iOS sau. Dự án iOS cần khai báo lý do xin quyền theo dõi trong `Info.plist`.

**Dữ liệu app thu thập**

| Dữ liệu | Ai thu thập | Mục đích |
| --- | --- | --- |
| Địa chỉ IP và vị trí gần đúng suy ra từ đó; mã định danh quảng cáo, thiết bị và tài khoản; tương tác với app và quảng cáo; dữ liệu chẩn đoán và nhật ký lỗi | SDK quảng cáo của Google | Hiển thị và đo lường quảng cáo, chống gian lận |
| Thông tin giao dịch | Google Play và App Store | Xử lý việc mua bản đầy đủ |
| Kỷ lục và cài đặt | Chỉ lưu trên máy | Không rời khỏi máy |

Ring Toy không có tài khoản, không thu thập tên hay email, không có máy chủ riêng, và không gắn công cụ phân tích nào.

**Chính sách riêng tư và điều khoản sử dụng.** Bản gốc nằm trong [legal/](legal/), mỗi văn bản có tiếng Anh và tiếng Việt; bản tiếng Anh có giá trị pháp lý:

- Chính sách riêng tư: [en.md](legal/privacy-policy/en.md), [vi.md](legal/privacy-policy/vi.md).
- Điều khoản sử dụng: [en.md](legal/terms-of-use/en.md), [vi.md](legal/terms-of-use/vi.md).

Địa chỉ công khai của hai văn bản:

- Chính sách riêng tư: `https://ringtoy.xocami.com/privacy/`
- Điều khoản sử dụng: `https://ringtoy.xocami.com/terms/`

Thêm `?language=vi` để mở bản tiếng Việt; app mở hai trang kèm `?language=<locale>`. Cả hai store và AdMob đều yêu cầu đường dẫn tới chính sách riêng tư. Trang dựng trong [website/](../website/README.md) và đã công khai. Hai văn bản mô tả bản 1.0 theo thiết kế, gồm cả quảng cáo, mua trong app và iOS.

**Khi nào phải sửa hai văn bản này.** Một thay đổi làm hai văn bản không còn đúng thì phải sửa chúng trong cùng PR với thay đổi đó. Các thay đổi thuộc diện này:

- Thêm, bỏ hoặc nâng cấp một SDK hay dịch vụ có gửi dữ liệu ra khỏi máy: quảng cáo, phân tích, báo lỗi, thông báo, máy chủ.
- App xin thêm quyền, đọc thêm cảm biến, hoặc lưu thêm loại dữ liệu trên máy.
- Đổi vị trí, loại hay mức nội dung của quảng cáo, hoặc đổi luồng đồng ý.
- Đổi nội dung của bản đầy đủ, kiểu bán (ví dụ thành gói thuê bao), cách khôi phục hay cách hoàn tiền.
- Đổi độ tuổi, bên phát hành, email liên hệ, tên miền, nơi lưu trữ website, hoặc bật công cụ thống kê trên website.
- Đổi tên một mục cài đặt được nhắc tới trong văn bản: “Nghiêng máy”, “Tùy chọn quyền riêng tư”, “Khôi phục giao dịch”.
- Thêm tài khoản, bảng xếp hạng, chia sẻ, hoặc nội dung do người chơi tạo.

Khi sửa:

1. Sửa cả bản tiếng Anh và bản tiếng Việt, và đổi ngày “Cập nhật lần cuối” ở cả hai.
2. Sửa bảng “Dữ liệu app thu thập” ở trên cho khớp.
3. Chạy lại `node website/tools/build.mjs`, commit các file sinh ra trong cùng PR, rồi đăng bản mới lên `ringtoy.xocami.com`, ở cùng địa chỉ.
4. Sửa biểu mẫu an toàn dữ liệu trên Play Console và nhãn quyền riêng tư trên App Store Connect, nếu dữ liệu thu thập thay đổi.
5. Nếu app bắt đầu thu thập một loại dữ liệu mới, hỏi người chơi trước khi thu thập, như chính sách đã hứa.

## Xếp hạng tuổi

- **Google Play:** chọn nhóm tuổi mục tiêu từ 13 trở lên, không chọn nhóm nào dưới 13. Trả lời bảng hỏi xếp hạng nội dung: không bạo lực, không cờ bạc, không nội dung do người dùng tạo, có quảng cáo, có mua trong app.
- **App Store:** hệ xếp hạng hiện có các mức 4+, 9+, 13+, 16+ và 18+. Apple gán mức theo câu trả lời trong bảng hỏi. Với nội dung của Ring Toy, mức tự động nhiều khả năng thấp hơn 13+, nên cần đặt mức cao hơn bằng tay trong phần App Information.
- Trang store, ảnh chụp màn hình và mô tả không được nhắm tới trẻ nhỏ: không dùng từ như “cho bé”, không dùng hình nhân vật hoạt hình trẻ em.

## Trang store

| Mục | Giới hạn | Nội dung |
| --- | --- | --- |
| Tên | 30 ký tự | Ring Toy: Water Ring Toss |
| Phụ đề (App Store) | 30 ký tự | Tilt, pump, land the rings |
| Mô tả ngắn (Google Play) | 80 ký tự | The water ring toss toy from your childhood, now on your phone. |
| Mô tả ngắn, tiếng Việt | 80 ký tự | Máy bắn vòng nước tuổi thơ, giờ nằm trong điện thoại của bạn. |

Quy tắc viết:

- Không dùng chữ “Waterful”, “TOMY” hay tên một hãng đồ chơi nào, trong mọi ô kể cả ô từ khóa.
- Không dùng ảnh chụp đồ chơi thật.
- Không nêu tên game đối thủ.

Tài nguyên cần chuẩn bị, làm bằng Asset House theo [04-design-system.md](04-design-system.md): biểu tượng app (đã có ảnh gốc `docs/store/icon_1024.png`; Google Play nhận cỡ 512 × 512), ảnh nổi bật 1024 × 500 cho Google Play, ít nhất 4 ảnh chụp màn hình điện thoại cho mỗi store (màn hình chơi, vòng vào cọc, màn hình chính, Xếp màu), mô tả đầy đủ bằng hai ngôn ngữ. Kích thước ảnh chụp màn hình mà App Store yêu cầu cần xem lại lúc nộp.

## Việc làm được ngay

Bốn việc dưới đây không phụ thuộc code và có thời gian chờ, nên được làm song song với mốc 1. Mỗi việc là một issue `ready-for-human`.

- Tra nhãn hiệu “Ring Toy” trên cơ sở dữ liệu của USPTO, WIPO và Cục Sở hữu trí tuệ Việt Nam. Nếu tên bị vướng thì đổi tên trước khi làm biểu tượng và trang store.
- Kiểm tra tài khoản Google Play của Xocami có thuộc diện phải thử nghiệm kín 12 người trong 14 ngày hay không.
- Tạo trang chính sách riêng tư và trang điều khoản sử dụng tại `ringtoy.xocami.com`, và đặt file `app-ads.txt` trên website của Xocami.
- Hoàn tất thỏa thuận Paid Apps, thông tin thuế và ngân hàng trên App Store Connect.

## Việc phải xong trước khi nộp

### Chung

- [ ] Mốc 1, mốc 2 và mốc 3 đã được ký duyệt; xem [01-product-brief.md](01-product-brief.md).
- [ ] 15 tiêu chí nghiệm thu trong [02-game-spec.md](02-game-spec.md) đều đạt.
- [ ] Tra nhãn hiệu “Ring Toy” trên cơ sở dữ liệu của USPTO, WIPO và Cục Sở hữu trí tuệ Việt Nam.
- [ ] Chính sách riêng tư và điều khoản sử dụng trong [legal/](legal/) đã đối chiếu với code của bản sắp nộp.
- [x] Trang chính sách riêng tư và trang điều khoản sử dụng đã công khai tại `ringtoy.xocami.com`.
- [ ] File `app-ads.txt` đã đặt trên website.
- [ ] Biểu mẫu đồng ý cho châu Âu, biểu mẫu cho các bang Hoa Kỳ và thông báo theo dõi của iOS đã cấu hình trong AdMob.
- [ ] Bản release chỉ chứa mã quảng cáo thật; bản debug chỉ chứa mã thử nghiệm.
- [ ] Mua, hủy mua và khôi phục giao dịch đã thử bằng tài khoản thử nghiệm trên store sắp nộp.
- [ ] Người đã mua không thấy quảng cáo nào sau khi cài lại app và khôi phục giao dịch.
- [ ] `docs/credits.md` ghi đủ nguồn và giấy phép của mọi ảnh và âm thanh, trong app và trên trang store.

### Google Play

- [ ] App nhắm tới Android 16 (API 36) trở lên. Đây là yêu cầu cho app mới và bản cập nhật từ ngày 31/08/2026.
- [ ] Khóa ký tải lên được giữ ngoài repo; bật Play App Signing.
- [ ] Nếu tài khoản nhà phát triển là tài khoản cá nhân tạo sau ngày 13/11/2023: chạy thử nghiệm kín với ít nhất 12 người thử tham gia liên tục 14 ngày, rồi mới xin quyền phát hành chính thức. Cần kiểm tra tài khoản Xocami có thuộc diện này không; nếu có, lịch phát hành dài thêm ít nhất hai tuần.
- [ ] Điền biểu mẫu an toàn dữ liệu theo bảng “Dữ liệu app thu thập”.
- [ ] Khai báo app có quảng cáo.
- [ ] Hoàn thành bảng hỏi xếp hạng nội dung và chọn nhóm tuổi mục tiêu.
- [ ] Tạo sản phẩm `ringtoy_full_unlock` và kích hoạt.

### App Store

- [ ] Đăng ký bundle id `com.xocami.ringtoy`.
- [ ] Thỏa thuận Paid Apps, thông tin thuế và ngân hàng đã hoàn tất; thiếu thì sản phẩm mua trong app không hoạt động.
- [ ] Tạo sản phẩm `ringtoy_full_unlock` loại non-consumable và gửi duyệt cùng bản đầu tiên.
- [ ] Điền nhãn quyền riêng tư theo bảng “Dữ liệu app thu thập”.
- [ ] Trả lời bảng hỏi xếp hạng tuổi và đặt mức 13+.
- [ ] Kiểm tra các SDK có kèm tệp khai báo quyền riêng tư mà Apple yêu cầu.
- [ ] Chạy thử qua TestFlight trên ít nhất một iPhone thật.

## Build bản Android đã ký

Khóa tải lên là một file `.jks` nằm ngoài repo. Khóa ký app do Google giữ (Play App Signing). Mỗi máy build cần file `android/key.properties`, đã có trong `.gitignore`:

```properties
storeFile=<đường dẫn tuyệt đối tới file .jks, dùng dấu />
storePassword=<mật khẩu>
keyAlias=<tên khóa>
keyPassword=<mật khẩu>
```

Build app bundle:

```powershell
flutter build appbundle --release
```

Kết quả là `build/app/outputs/bundle/release/app-release.aab`. Xem khóa đã ký nó:

```powershell
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

Nếu `Owner` là `CN=Android Debug` thì Gradle không đọc được `key.properties` và đã ký bằng khóa debug; Google Play từ chối bản đó. Mỗi lần tải lên phải tăng số build, là số sau dấu `+` của `version` trong `pubspec.yaml`, kể cả với bản thử nội bộ.

## Thứ tự phát hành

**Mốc 4: Android**

1. Thử nội bộ trên Google Play.
2. Thử nghiệm kín 14 ngày trên Google Play, nếu tài khoản thuộc diện bắt buộc.
3. Nộp duyệt.
4. Phát hành.

**Mốc 5: iOS**, bắt đầu khi có máy Mac

1. Build bản iOS và sửa các khác biệt nền tảng: rung, âm thanh, hộp thoại theo dõi.
2. Thử qua TestFlight trên ít nhất một iPhone thật.
3. Nộp duyệt cùng sản phẩm `ringtoy_full_unlock`.
4. Phát hành.

## Chưa xác minh

- Tài khoản nhà phát triển Google Play của Xocami có thuộc diện phải thử nghiệm kín 12 người hay không.
- Kích thước ảnh chụp màn hình và yêu cầu tệp khai báo quyền riêng tư hiện hành của App Store.
- Phụ đề và mô tả ngắn là bản nháp, chưa qua nghiên cứu từ khóa.

## Nguồn

- [Yêu cầu về cấp API mục tiêu của Google Play](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en)
- [Yêu cầu thử nghiệm với tài khoản cá nhân mới trên Google Play](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- [Thiết lập UMP SDK cho Flutter](https://developers.google.com/admob/flutter/privacy)
- [Yêu cầu đồng ý của người dùng châu Âu, AdMob cho Flutter](https://developers.google.com/admob/flutter/privacy/gdpr)
- [Cập nhật xếp hạng tuổi trong App Store Connect](https://developer.apple.com/news/?id=ks775ehf)
- [Bảng xếp hạng tuổi của App Store Connect](https://developer.apple.com/help/app-store-connect/reference/age-ratings)
