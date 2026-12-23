# Ring Toy: Màn hình và luồng

20/12/2026 · Trạng thái: bản nháp, đã sửa theo kế hoạch build năm mốc

Tài liệu này liệt kê các màn hình của MVP, bố cục của từng màn hình và cách đi từ màn hình này sang màn hình khác. Token và component nằm ở [04-design-system.md](04-design-system.md); luật chơi nằm ở [02-game-spec.md](02-game-spec.md).

Mốc 1 chỉ có màn hình chơi. Các màn hình còn lại thuộc mốc 2; hộp thoại bản đầy đủ và các ô quảng cáo thuộc mốc 3.

## Danh sách màn hình

| # | Màn hình | Loại | Mở từ |
| --- | --- | --- | --- |
| 1 | Màn hình chính | Trang | Mở app |
| 2 | Màn hình chơi | Trang | Thẻ chế độ ở màn hình chính |
| 3 | Tạm dừng | Hộp thoại trên màn hình chơi | Nút tạm dừng, nút quay lại của Android, hoặc app mất focus giữa ván |
| 4 | Kết quả | Hộp thoại trên màn hình chơi | Thắng ván ở Cổ điển hoặc Xếp màu |
| 5 | Cài đặt | Trang | Nút bánh răng ở màn hình chính |
| 6 | Bản đầy đủ | Hộp thoại | Thẻ Xếp màu bị khóa, hoặc nút “Mở bản đầy đủ” |

## Sơ đồ điều hướng

```
Mở app ─► [xin đồng ý quảng cáo, nếu cần] ─► Màn hình chính
                                                │
              ┌─────────────────┬───────────────┼──────────────────┐
              ▼                 ▼               ▼                  ▼
          Cài đặt          Bản đầy đủ     Màn hình chơi      Màn hình chơi
                                          (Thư giãn)         (Cổ điển, Xếp màu)
                                                │                  │
                                                ▼                  ▼
                                            Tạm dừng      Tạm dừng, Kết quả
                                                │                  │
                                                └──► Màn hình chính ◄┘
```

Tạm dừng và Kết quả là hai hộp thoại riêng, không mở lẫn nhau. Từ cả hai đều chơi lại hoặc về màn hình chính được.

Nút quay lại của Android: ở màn hình chơi thì mở Tạm dừng; ở Tạm dừng thì tiếp tục ván; ở Kết quả và ở Cài đặt thì về màn hình chính; ở hộp thoại bản đầy đủ thì đóng hộp thoại, kể cả khi đang xử lý giao dịch; ở màn hình chính thì thoát app.

## 1. Màn hình chính

```
┌──────────────────────────────┐
│                          [⚙] │
│                              │
│          RING TOY            │
│                              │
│ ┌──────────────────────────┐ │
│ │ (hình)  Cổ điển          │ │
│ │         Kỷ lục 1:23,4    │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ (hình)  Thư giãn         │ │
│ │         Chơi không giờ   │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ (hình)  Xếp màu      [🔒] │ │
│ │         Bản đầy đủ       │ │
│ └──────────────────────────┘ │
│                              │
│     [ Mở bản đầy đủ ]        │
│                              │
│ ┌──────────────────────────┐ │
│ │       ô quảng cáo        │ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

- Nền là ảnh làm bằng Asset House, đặt trên màu `color.water.top`; xem mục “Nền màn hình chính” của [04-design-system.md](04-design-system.md). Ảnh phải đủ nhạt để tên game và nút bánh răng đạt độ tương phản 4,5 lần; chữ trên thẻ nằm trên nền thẻ. Tên game dùng `text.title`.
- Nút bánh răng ở góc trên bên phải của phần nội dung. Tên game và ba thẻ là một nhóm nằm giữa phần còn lại, cách nhau `space.6`; màn hình quá thấp thì nhóm này cuộn được.
- Ba thẻ chế độ xếp dọc, cách nhau `space.3`.
- Dòng phụ của Cổ điển và Xếp màu hiện kỷ lục. Chưa có kỷ lục thì hiện “Chưa có kỷ lục”.
- Trước khi mua bản đầy đủ: thẻ Xếp màu có ổ khóa và dòng phụ là “Bản đầy đủ” thay cho kỷ lục; kỷ lục vẫn được giữ trong máy. Nút “Mở bản đầy đủ” là nút phụ, nằm trong nhóm cuộn, dưới ba thẻ và cách `space.6`. Có ô quảng cáo ở đáy.
- Sau khi mua: ổ khóa, nút “Mở bản đầy đủ” và ô quảng cáo đều biến mất.

## 2. Màn hình chơi

```
┌──────────────────────────────┐
│ [⏸]      ( 7/10 )   ( 0:42,3 )│  thanh HUD
│ ┌──────────────────────────┐ │
│ │                          │ │
│ │                          │ │
│ │          bể 10:16        │ │
│ │                          │ │
│ │         ╷      ╷         │ │
│ │         │      │         │ │
│ └──────────────────────────┘ │
│                              │
│   (●)                  (●)   │  vùng nút bơm
│                              │
└──────────────────────────────┘
```

- Toàn màn hình là vỏ máy. Không có ô quảng cáo.
- **Thanh HUD**, cao 56, đệm ngang `space.4` bằng đệm của bể: nút tạm dừng bên trái, bộ đếm ở giữa, đồng hồ bên phải. Đồng hồ có dạng `m:ss,d` (tiếng Anh: `m:ss.d`): số phút không giới hạn, phần mười giây được cắt xuống chứ không làm tròn.
- **Bể**: hình chữ nhật 10:16 lớn nhất nằm vừa giữa thanh HUD và vùng nút bơm, rộng tối đa 480, canh giữa theo chiều ngang.
- **Vùng nút bơm**, cao 136: hai nút bơm, mỗi nút cách mép màn hình `space.6`. Hai nút nằm ở vị trí ngón cái khi cầm máy hai tay.
- Ở Thư giãn, chỗ của đồng hồ là nút “Xáo lại”.
- Ở trạng thái Sẵn sàng, giữa bể có dòng gợi ý “Bấm để bơm · Nghiêng để vòng trôi”. Dòng này mờ đi ở lần bấm nút bơm đầu tiên, cũng là lúc nghiêng máy bắt đầu có tác dụng. Khi nghiêng máy đang tắt trong cài đặt, dòng gợi ý chỉ còn “Bấm để bơm”. Ở Xếp màu, dưới dòng đó có thêm dòng “Vòng vào cọc cùng màu”.
- Màn hình khóa ở chiều dọc. Bố cục tránh vùng tai thỏ và thanh điều hướng của hệ thống.

Trên màn hình thấp, bể thu nhỏ lại; thanh HUD và vùng nút bơm giữ nguyên kích thước. Ví dụ với màn hình 360 × 640: sau khi trừ thanh trạng thái, thanh HUD, vùng nút bơm và khoảng đệm, bể cao khoảng 420 và rộng khoảng 262. Cần kiểm tra trên máy thật xem bể cỡ này có còn chơi được không.

## 3. Tạm dừng

```
        ┌────────────────────┐
        │     Tạm dừng       │
        │                    │
        │  [   Tiếp tục   ]  │
        │  [   Chơi lại   ]  │
        │  [    Thoát     ]  │
        └────────────────────┘
```

- “Tiếp tục” là nút chính; hai nút còn lại là nút phụ. “Tiếp tục” trả ván về đúng trạng thái trước khi tạm dừng.
- “Chơi lại” đưa ván về trạng thái Sẵn sàng. “Thoát” về màn hình chính. Cả hai đều bỏ ván hiện tại mà không hỏi lại, vì một ván ngắn.
- Bấm ra ngoài hộp thoại không đóng hộp thoại.

## 4. Kết quả

```
        ┌────────────────────┐
        │   ★ Kỷ lục mới! ★  │   chỉ hiện khi phá kỷ lục
        │                    │
        │       0:58,7       │
        │   Kỷ lục 0:58,7    │
        │                    │
        │  [   Chơi lại   ]  │
        │  [ Màn hình chính ] │
        │ ┌────────────────┐ │
        │ │  ô quảng cáo   │ │
        │ └────────────────┘ │
        └────────────────────┘
```

- Thời gian vừa đạt dùng `text.display`. Dòng kỷ lục dùng `text.body`.
- “Chơi lại” là nút chính.
- Ô quảng cáo nằm dưới cùng, cách nút gần nhất `space.6`. Banner rộng hơn các nút, nên khi có ô này thẻ chỉ cách mép màn hình `space.4` và ô tràn qua đệm ngang của thẻ.
- Không có ô quảng cáo ở Xếp màu, khi đã mua bản đầy đủ, khi đã biết là quảng cáo không tải được trước lúc hộp thoại mở, hoặc trên màn hình hẹp hơn 352.
- Quảng cáo toàn màn hình, nếu đến lượt, hiện sau khi người chơi bấm “Chơi lại” hoặc “Màn hình chính”, trước khi màn hình tiếp theo xuất hiện. Quy tắc tần suất nằm ở [06-release.md](06-release.md).

## 5. Cài đặt

```
┌──────────────────────────────┐
│ [←]  Cài đặt                 │
│                              │
│  Âm thanh              (●━)  │
│  Rung                  (●━)  │
│  Nghiêng máy           (●━)  │
│  Ngôn ngữ         Tiếng Việt │
│  ──────────────────────────  │
│  Mở bản đầy đủ             › │
│  Khôi phục giao dịch       › │
│  ──────────────────────────  │
│  Tùy chọn quyền riêng tư   › │
│  Chính sách riêng tư       › │
│  Điều khoản sử dụng        › │
│                              │
│  Phiên bản 1.0.0             │
└──────────────────────────────┘
```

- Nút quay lại và tiêu đề (`text.title`) cố định ở trên; phần bên dưới cuộn được.
- Ba công tắc có hiệu lực ngay, không cần nút lưu.
- Dưới dòng “Nghiêng máy” có một dòng ghi chú: “Tắt nếu bạn chơi khi nằm hoặc dùng tablet.”
- “Ngôn ngữ” mở hộp thoại có danh sách chọn: Theo máy, Tiếng Việt, English. Dòng đang chọn có dấu ✓; chạm một dòng là đổi ngay và đóng hộp thoại.
- “Mở bản đầy đủ” mở hộp thoại bản đầy đủ và biến mất sau khi mua. “Khôi phục giao dịch” luôn hiện; nó mở hộp thoại bản đầy đủ và chạy khôi phục ngay, kể cả khi người chơi đã có bản đầy đủ.
- “Tùy chọn quyền riêng tư” chỉ hiện khi dịch vụ quảng cáo báo là người chơi ở vùng cần có lối vào này. Nó mở lại biểu mẫu đồng ý. Người đã có bản đầy đủ không thấy dòng này, vì dịch vụ quảng cáo không được gọi.
- “Chính sách riêng tư” và “Điều khoản sử dụng” mở trang tương ứng trên `ringtoy.xocami.com` trong trình duyệt, theo ngôn ngữ của app. Trang không mở được, hoặc biểu mẫu không tải được, thì không có gì xảy ra.

## 6. Bản đầy đủ

```
        ┌────────────────────┐
        │    Bản đầy đủ      │
        │                    │
        │  ✓ Gỡ toàn bộ      │
        │    quảng cáo       │
        │  ✓ Mở chế độ       │
        │    Xếp màu         │
        │                    │
        │  [ Mua · 2,99 US$ ] │
        │  [ Khôi phục ]     │
        │  [ Để sau ]        │
        └────────────────────┘
```

- Giá lấy từ store theo tiền tệ của người chơi; con số trong hình chỉ là ví dụ.
- Mua một lần, không phải gói thuê bao. Hộp thoại ghi rõ điều này bằng một dòng `text.caption`: “Mua một lần, dùng mãi.”
- Giá được tải lại mỗi lần hộp thoại mở, để store không dùng được thì báo ngay. Dòng thông báo của lần mở trước không còn.
- Nút quay lại của Android và bấm ra ngoài luôn đóng hộp thoại, kể cả khi đang xử lý giao dịch. Giao dịch vẫn chạy tiếp, và màn hình chính cập nhật khi nó xong.

| Trạng thái | Hiển thị |
| --- | --- |
| Đang tải giá | Nút mua bị vô hiệu, hiện vòng xoay thay cho nhãn |
| Store không dùng được, hoặc store không có sản phẩm | Dòng báo lỗi màu `color.danger`: “Không kết nối được cửa hàng. Thử lại sau.” Nút mua bị vô hiệu và ghi “Mua · —” (`noPrice` ở chỗ của giá) |
| Đang xử lý giao dịch | Cả ba nút bị vô hiệu, nút mua hiện vòng xoay |
| Mua thành công | Hộp thoại đóng, màn hình chính cập nhật ngay |
| Mua thất bại hoặc bị hủy | Hộp thoại giữ nguyên. Thất bại thì hiện dòng báo lỗi “Giao dịch chưa thành công. Thử lại sau.”; hủy thì không báo gì |
| Giao dịch đang chờ thanh toán | Như khi hủy: hộp thoại giữ nguyên, không báo gì. Bản đầy đủ mở khi store báo đã thanh toán |
| Khôi phục tìm thấy giao dịch | Hộp thoại đóng, không có dòng xác nhận |
| Khôi phục không tìm thấy giao dịch | Dòng thông báo: “Không tìm thấy giao dịch nào.” |
| Khôi phục khi store không dùng được | Dòng báo lỗi: “Không kết nối được cửa hàng. Thử lại sau.” |

## Trạng thái đặc biệt

| Tình huống | Hành vi |
| --- | --- |
| Không có mạng | Cả ba chế độ chơi bình thường. Quảng cáo không tải được, như dòng dưới. Hộp thoại bản đầy đủ báo không kết nối được cửa hàng. |
| Quảng cáo không tải được | Ô quảng cáo đang hiện thành trong suốt và giữ chỗ, bố cục không nhảy. Hộp thoại kết quả mở sau đó thì không có ô. Quảng cáo toàn màn hình bị bỏ qua, người chơi đi tiếp ngay. |
| Máy không có gia tốc kế | Dòng “Nghiêng máy” hiện tắt và bị vô hiệu; giá trị đã lưu giữ nguyên. |
| Lần mở đầu tiên | Biểu mẫu đồng ý quảng cáo hiện trước màn hình chính, nếu vùng của người chơi yêu cầu. |
| App mất focus giữa ván (vào nền, kéo thanh thông báo xuống) | Ván chuyển sang Tạm dừng. Khi quay lại, hộp thoại Tạm dừng đang mở. |

## Tablet và màn hình rộng

MVP không có bố cục riêng cho tablet. Bể giữ bề rộng tối đa 480 và nằm giữa; vỏ máy lấp phần còn lại. Màn hình chính, cài đặt và hộp thoại có bề rộng nội dung tối đa 480, canh giữa. Cài đặt nghiêng máy mặc định vẫn bật trên tablet.

## Trợ năng

Đây là game nên không hỗ trợ trợ năng: không có nhãn cho trình đọc màn hình, không theo cỡ chữ của hệ thống, không đọc cài đặt giảm chuyển động.

## Chuỗi văn bản

| Khóa | Tiếng Việt | English |
| --- | --- | --- |
| `appTitle` | Ring Toy | Ring Toy |
| `modeClassic` | Cổ điển | Classic |
| `modeRelax` | Thư giãn | Relax |
| `modeColor` | Xếp màu | Color Match |
| `modeRelaxHint` | Chơi không giờ | No timer, just play |
| `bestTime` | Kỷ lục {time} | Best {time} |
| `noBestTime` | Chưa có kỷ lục | No best time yet |
| `fullVersion` | Bản đầy đủ | Full version |
| `unlockFull` | Mở bản đầy đủ | Unlock full version |
| `hintPumpTilt` | Bấm để bơm · Nghiêng để vòng trôi | Tap to pump · Tilt to drift |
| `hintPump` | Bấm để bơm | Tap to pump |
| `hintColor` | Vòng vào cọc cùng màu | Match each ring to its peg color |
| `shuffle` | Xáo lại | Shuffle |
| `paused` | Tạm dừng | Paused |
| `resume` | Tiếp tục | Resume |
| `restart` | Chơi lại | Play again |
| `quit` | Thoát | Quit |
| `home` | Màn hình chính | Home |
| `newBest` | Kỷ lục mới! | New best! |
| `settings` | Cài đặt | Settings |
| `sound` | Âm thanh | Sound |
| `haptics` | Rung | Vibration |
| `tilt` | Nghiêng máy | Tilt control |
| `tiltNote` | Tắt nếu bạn chơi khi nằm hoặc dùng tablet. | Turn off if you play lying down or on a tablet. |
| `language` | Ngôn ngữ | Language |
| `languageSystem` | Theo máy | System default |
| `restorePurchase` | Khôi phục giao dịch | Restore purchase |
| `privacyOptions` | Tùy chọn quyền riêng tư | Privacy options |
| `privacyPolicy` | Chính sách riêng tư | Privacy policy |
| `termsOfUse` | Điều khoản sử dụng | Terms of use |
| `version` | Phiên bản {version} | Version {version} |
| `benefitNoAds` | Gỡ toàn bộ quảng cáo | Remove all ads |
| `benefitColorMode` | Mở chế độ Xếp màu | Unlock Color Match |
| `buy` | Mua · {price} | Buy · {price} |
| `oneTime` | Mua một lần, dùng mãi. | One-time purchase. Yours forever. |
| `noPrice` | — | — |
| `later` | Để sau | Not now |
| `storeUnavailable` | Không kết nối được cửa hàng. Thử lại sau. | Can't reach the store. Try again later. |
| `purchaseFailed` | Giao dịch chưa thành công. Thử lại sau. | The purchase didn't go through. Try again later. |
| `restoreNone` | Không tìm thấy giao dịch nào. | No purchase found. |
| `languageVi` | Tiếng Việt | Tiếng Việt |
| `languageEn` | English | English |
| `decimalSeparator` | , | . |
