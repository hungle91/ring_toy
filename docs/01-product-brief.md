# Ring Toy: Tóm tắt sản phẩm

20/12/2026 · Trạng thái: bản nháp, viết trước bản thử cảm giác

Tài liệu này chốt làm gì và không làm gì. Các tài liệu còn lại:

- [02-game-spec.md](02-game-spec.md): luật chơi, điều khiển, mô hình vật lý.
- [03-system-design.md](03-system-design.md): stack và cấu trúc code.
- [04-design-system.md](04-design-system.md): token và component.
- [05-screens.md](05-screens.md): màn hình và luồng.
- [06-release.md](06-release.md): mua trong app, quảng cáo, việc phải xong trước khi nộp store.

Tài liệu 04, 05 và 06 được viết trước bản thử cảm giác. Nếu bản thử làm đổi kích thước bể, số vòng hay cách điều khiển, ba tài liệu này phải sửa theo.

## Đã chốt

| Mục | Giá trị |
| --- | --- |
| Tên hiển thị | Ring Toy: Water Ring Toss |
| Application id / bundle id | `com.xocami.ringtoy` |
| Repo | `hungle91/ring_toy` |
| Tên package Dart | `ring_toy` |
| Nền tảng | Android và iOS; điện thoại trước, tablet chỉ co giãn bố cục |
| Thương hiệu | Phát hành dưới Xocami; không bán chéo với game khác |
| Chế độ miễn phí của MVP | Cổ điển và Thư giãn |
| Bản đầy đủ | Gỡ quảng cáo và kiểu máy Xếp màu |

## Sản phẩm là gì

Ring Toy là bản điện thoại của đồ chơi bắn vòng nước cầm tay: một bể nước, vài chiếc vòng, hai cọc và hai nút bơm. Người chơi bấm nút để luồng nước đẩy vòng lên, nghiêng máy để vòng trôi, và cố đưa vòng vào cọc.

Lý do game tồn tại là cảm giác của đồ chơi thật: vòng rơi lững lờ, nút bấm có tiếng và có rung. Nếu bản thử không đạt cảm giác này thì dự án dừng.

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
| Bản thử cảm giác | Một màn hình: bể, 10 vòng, 2 cọc, 2 nút bơm, nghiêng máy, tiếng và rung, bảng chỉnh thông số vật lý. Không menu, không lưu dữ liệu. |
| MVP | Chế độ Cổ điển và Thư giãn (miễn phí). Bản đầy đủ mua một lần: gỡ quảng cáo và kiểu máy Xếp màu. Màn hình chính, cài đặt, song ngữ Việt và Anh, quảng cáo AdMob. |
| v1.1 | Thử thách mỗi ngày, thêm kiểu máy (rổ, cọc di động), hai người một máy, tối ưu bố cục tablet. |
| Không làm | Hệ hàng trăm màn, đồng xu, vật phẩm hỗ trợ, tài khoản, máy chủ, bảng xếp hạng trực tuyến. |

MVP chỉ bắt đầu sau khi bản thử đạt tiêu chí ở mục dưới.

## Kiếm tiền

- **Mua một lần 2,99 USD:** gỡ toàn bộ quảng cáo và mở kiểu máy Xếp màu.
- **Quảng cáo AdMob cho bản miễn phí:** banner ở màn hình chính và màn hình kết quả; quảng cáo toàn màn hình chỉ giữa hai ván và có giới hạn số lần.

Ring Toy không giới thiệu game Xocami khác, và không được game khác giới thiệu. Thu nhập của game chỉ đến từ hai nguồn trên.

Chi tiết mã sản phẩm, quy tắc quảng cáo và biểu mẫu đồng ý nằm ở [06-release.md](06-release.md).

## Ràng buộc

- Không dùng lại code, asset hay thiết kế của Tile Toy. Ring Toy có nhận diện thị giác riêng.
- Không có mục giới thiệu game khác trong app.
- Không dùng chữ “Waterful” (dòng sản phẩm của hãng TOMY) trong tên, mô tả hay từ khóa. Không dùng ảnh đồ chơi thật. Vỏ máy và hình trang trí tự thiết kế.
- Không có máy chủ. Mọi dữ liệu nằm trên máy người chơi.
- Một người làm, bán thời gian.

## Cổng dừng: tiêu chí của bản thử

Bản thử có ngân sách 24 giờ làm việc. Hết ngân sách, đánh giá theo ba tiêu chí:

1. **Người thử:** cho 5 người chơi mà không hướng dẫn. Ít nhất 3 người tự chơi quá 5 phút hoặc xin chơi lại.
2. **Kỹ thuật:** giữ 60 khung hình mỗi giây với 10 vòng và bọt nước trên một máy Android giá rẻ.
3. **Tự đánh giá:** tác giả muốn mở bản thử ra chơi lại vào ngày hôm sau.

Đạt cả ba thì làm MVP. Không đạt tiêu chí 1 hoặc 3 thì dừng dự án. Chỉ không đạt tiêu chí 2 thì thêm tối đa 8 giờ để tối ưu, rồi đánh giá lại.

## Giả định chưa được xác nhận

Các điểm dưới đây do tài liệu tự chọn, chưa có xác nhận rõ.

| Giả định | Ảnh hưởng nếu đổi |
| --- | --- |
| Engine là Flutter + Flame + Forge2D | Viết lại toàn bộ `03-system-design.md` |
| Không dùng Firebase trong MVP | Thêm phần phân tích và báo lỗi vào thiết kế hệ thống |

## Rủi ro chính

| Rủi ro | Mức | Cách xử lý |
| --- | --- | --- |
| Vòng bay không giống đồ chơi thật | Cao | Làm bản thử trước, có cổng dừng |
| Thị trường nhỏ, thu thấp, và không có bán chéo để bù | Cao | Giữ phạm vi MVP nhỏ; không kỳ vọng Ring Toy thành nguồn thu chính |
| Tên “Ring Toy” chưa được tra nhãn hiệu chính thức | Trung bình | Tra USPTO và WIPO trước khi đăng store; id không phụ thuộc tên hiển thị |
| Nghiêng máy khó dùng khi nằm hoặc trên tablet | Trung bình | Có cài đặt tắt nghiêng máy, trọng lực cố định hướng xuống |
| Bị xếp vào nhóm app cho trẻ em | Trung bình | Khai đối tượng 13+ trên cả hai store |

Số liệu thị trường và đối thủ nằm trong tài liệu “Phân tích Ring Toy (máy bắn vòng nước)”, hiện chưa nằm trong repo này.
