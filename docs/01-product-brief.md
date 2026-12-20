# Ring Toy: Tóm tắt sản phẩm

20/12/2026 · Trạng thái: bản nháp, đã sửa theo kế hoạch build năm mốc

Tài liệu này chốt làm gì, không làm gì, và làm theo thứ tự nào. Các tài liệu còn lại:

- [02-game-spec.md](02-game-spec.md): luật chơi, điều khiển, mô hình vật lý.
- [03-system-design.md](03-system-design.md): stack và cấu trúc code.
- [04-design-system.md](04-design-system.md): token và component.
- [05-screens.md](05-screens.md): màn hình và luồng.
- [06-release.md](06-release.md): mua trong app, quảng cáo, việc phải xong trước khi nộp store.
- [GLOSSARY.md](../GLOSSARY.md): thuật ngữ.
- [adr/](adr/): các quyết định khó đảo ngược.

Kích thước bể, số vòng và thông số vật lý chỉ được khóa khi mốc 1 được ký duyệt. Nếu mốc 1 làm đổi các giá trị này, tài liệu 02, 04 và 05 phải sửa theo.

## Đã chốt

| Mục | Giá trị |
| --- | --- |
| Tên hiển thị | Ring Toy: Water Ring Toss |
| Application id / bundle id | `com.xocami.ringtoy` |
| Repo | `hungle91/ring_toy` |
| Tên package Dart | `ring_toy` |
| Nền tảng | Android trước, iOS sau; điện thoại trước, tablet chỉ co giãn bố cục |
| Engine | Flutter + Flame + Forge2D; xem [ADR 0001](adr/0001-flutter-flame-forge2d.md) |
| Phân tích và báo lỗi | Không dùng Firebase; chỉ dùng số liệu của Play Console và App Store Connect |
| Thương hiệu | Phát hành dưới Xocami; không bán chéo với game khác |
| Chế độ miễn phí của MVP | Cổ điển và Thư giãn |
| Bản đầy đủ | Gỡ quảng cáo và chế độ Xếp màu |
| Thời hạn | Không có hạn chót; ưu tiên sản phẩm chỉn chu |

## Sản phẩm là gì

Ring Toy là bản điện thoại của đồ chơi bắn vòng nước cầm tay: một bể nước, vài chiếc vòng, hai cọc và hai nút bơm. Người chơi bấm nút để luồng nước đẩy vòng lên, nghiêng máy để vòng trôi, và cố đưa vòng vào cọc.

Lý do game tồn tại là cảm giác của đồ chơi thật: vòng rơi lững lờ, nút bấm có tiếng và có rung. Vì vậy phần lõi cảm giác được làm và ký duyệt trước mọi phần khác.

## Người chơi

- Từ 13 tuổi trở lên. Game không đăng ký vào chương trình Families của Google Play.
- Người lớn từng chơi đồ chơi này hồi nhỏ, muốn một thứ để nghịch trong 1 đến 5 phút.

## Ba nguyên tắc trải nghiệm

1. **Giống đồ chơi trước, giống game sau.** Không đồng hồ đếm ngược, không hệ màn, không đồng xu, không vật phẩm hỗ trợ.
2. **Mỗi lần bấm phải “đã”.** Tiếng, rung và phản ứng của vòng xuất hiện ngay khi chạm.
3. **Quảng cáo không chen vào lúc chơi.** Không có quảng cáo nào trên màn hình chơi khi ván đang diễn ra.

## Phạm vi

| Giai đoạn | Nội dung |
| --- | --- |
| MVP | Chế độ Cổ điển và Thư giãn (miễn phí). Bản đầy đủ mua một lần: gỡ quảng cáo và chế độ Xếp màu. Màn hình chính, cài đặt, song ngữ Việt và Anh, quảng cáo AdMob. |
| v1.1 | Thử thách mỗi ngày, thêm kiểu máy (rổ, cọc di động), hai người một máy, tối ưu bố cục tablet. |
| Không làm | Hệ hàng trăm màn, đồng xu, vật phẩm hỗ trợ, tài khoản, máy chủ, bảng xếp hạng trực tuyến. |

v1.1 chưa được lên kế hoạch; việc đó làm sau khi MVP phát hành.

## Các mốc của MVP

MVP được làm theo năm mốc. Mỗi mốc là một epic trên GitHub và kết thúc bằng một lần ký duyệt của tác giả. Mốc sau chỉ bắt đầu khi mốc trước được ký duyệt.

| # | Mốc | Nội dung | Xong khi |
| --- | --- | --- | --- |
| 1 | Lõi cảm giác trên Android | Bể, 10 vòng, 2 cọc, 2 nút bơm, nghiêng máy, tiếng, rung, bọt nước, bảng chỉnh thông số. Phần vẽ trong bể theo design system. Chỉ có màn hình chơi, không lưu dữ liệu. | Đạt ba điều kiện ở mục “Ký duyệt mốc 1” |
| 2 | Chế độ và màn hình | Ba chế độ, màn hình chính, cài đặt, tạm dừng, kết quả, kỷ lục, song ngữ, vỏ máy và các ảnh tĩnh. | Tiêu chí 1 đến 6, 14 và 15 của spec đạt; cả ba chế độ chơi được từ màn hình chính trên máy thật, bằng hai ngôn ngữ |
| 3 | Kiếm tiền | Bản đầy đủ, quảng cáo AdMob, biểu mẫu đồng ý. | Mua, hủy mua, khôi phục và các quy tắc quảng cáo trong [06-release.md](06-release.md) đã thử bằng tài khoản thử nghiệm trên Android |
| 4 | Phát hành Android | Trang store, ảnh, các biểu mẫu khai báo, thử nghiệm, nộp duyệt. | Ring Toy có trên Google Play |
| 5 | iOS | Build iOS, TestFlight, các biểu mẫu khai báo, nộp duyệt. Bắt đầu khi có máy Mac. | Ring Toy có trên App Store |

Mốc 1 đi trước vì kích thước bể và cảm giác chơi quyết định bố cục của mọi màn hình. Không có cổng dừng dự án và không có ngân sách giờ: mốc 1 kéo dài đến khi cảm giác đạt.

Một số việc chỉ người làm được và có thời gian chờ, ví dụ tra nhãn hiệu. Chúng được làm song song với mốc 1; danh sách nằm ở [06-release.md](06-release.md).

### Ký duyệt mốc 1

Mốc 1 được ký duyệt khi cả ba điều kiện đạt:

1. Tiêu chí 7 đến 13 trong [02-game-spec.md](02-game-spec.md) đạt trên điện thoại thật. Ở mốc 1 chưa có màn hình cài đặt và đồng hồ, nên tiêu chí 9 được kiểm bằng công tắc tắt nghiêng máy trong bảng chỉnh thông số, và tiêu chí 10 chỉ kiểm việc vật lý dừng khi app vào nền.
2. Bảy câu hỏi trong mục “Câu hỏi mốc 1 phải trả lời” của spec có câu trả lời, ghi vào spec.
3. Bộ thông số vật lý cuối cùng đã thành giá trị mặc định trong code, và bảng “Thông số khởi điểm” của spec đã cập nhật theo.

Cho người khác chơi thử là việc nên làm nhưng không bắt buộc.

## Kiếm tiền

- **Mua một lần 2,99 USD:** gỡ toàn bộ quảng cáo và mở chế độ Xếp màu.
- **Quảng cáo AdMob cho bản miễn phí:** banner ở màn hình chính và màn hình kết quả; quảng cáo toàn màn hình chỉ giữa hai ván và có giới hạn số lần.

Ring Toy không giới thiệu game Xocami khác, và không được game khác giới thiệu. Thu nhập của game chỉ đến từ hai nguồn trên.

Chi tiết mã sản phẩm, quy tắc quảng cáo và biểu mẫu đồng ý nằm ở [06-release.md](06-release.md).

## Ràng buộc

- Không dùng lại code, asset hay thiết kế của Tile Toy. Ring Toy có nhận diện thị giác riêng.
- Quy trình làm asset thì dùng lại của Tile Toy: ảnh tĩnh làm bằng Asset House do Claude Code điều khiển, âm thanh lấy từ nguồn miễn phí do tác giả chọn, và mọi nguồn được ghi ở `docs/credits.md`. Ranh giới giữa ảnh và phần vẽ bằng code nằm ở [04-design-system.md](04-design-system.md).
- Không có mục giới thiệu game khác trong app.
- Không dùng chữ “Waterful” (dòng sản phẩm của hãng TOMY) trong tên, mô tả hay từ khóa. Không dùng ảnh đồ chơi thật. Vỏ máy và hình trang trí tự thiết kế.
- Không có máy chủ. Mọi dữ liệu nằm trên máy người chơi.
- Một người làm, bán thời gian, cùng các agent của Claude Code.

## Rủi ro chính

| Rủi ro | Mức | Cách xử lý |
| --- | --- | --- |
| Vòng bay không giống đồ chơi thật | Cao | Làm lõi cảm giác trước; mốc 2 chỉ bắt đầu khi mốc 1 được ký duyệt |
| Thị trường nhỏ, thu thấp, và không có bán chéo để bù | Cao | Giữ phạm vi MVP nhỏ; không kỳ vọng Ring Toy thành nguồn thu chính |
| Không có hạn chót nên mốc 1 có thể kéo dài mãi | Trung bình | Ba điều kiện ký duyệt mốc 1 là định nghĩa của “xong” |
| Vòng kẹt ở vùng chết của đáy bể khi tắt nghiêng máy | Trung bình | Câu hỏi mở của mốc 1; thử đáy bể dốc về phía hai vòi |
| Tên “Ring Toy” chưa được tra nhãn hiệu chính thức | Trung bình | Tra USPTO, WIPO và Cục Sở hữu trí tuệ Việt Nam song song với mốc 1; id không phụ thuộc tên hiển thị |
| Nghiêng máy khó dùng khi nằm hoặc trên tablet | Trung bình | Có cài đặt tắt nghiêng máy, trọng lực cố định hướng xuống |
| Bị xếp vào nhóm app cho trẻ em | Trung bình | Khai đối tượng 13+ trên cả hai store |

Số liệu thị trường và đối thủ nằm trong tài liệu “Phân tích Ring Toy (máy bắn vòng nước)”, hiện chưa nằm trong repo này.
