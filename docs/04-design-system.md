# Ring Toy: Design system và token

20/12/2026 · Trạng thái: bản nháp, đã sửa theo kế hoạch build năm mốc

Tài liệu này định nghĩa nhận diện thị giác của Ring Toy: token màu, chữ, khoảng cách, chuyển động, và đặc tả từng component. Bố cục từng màn hình nằm ở [05-screens.md](05-screens.md).

Kích thước bể và vòng chỉ được khóa khi mốc 1 được ký duyệt. Các giá trị liên quan tới bể trong tài liệu này có thể phải sửa.

## Hướng thị giác: nhựa trong

Ring Toy trông như một món đồ chơi cầm tay bằng nhựa trong: vỏ máy màu xanh ngọc nhìn xuyên được, bể nước xanh nhạt, vòng màu kẹo, nút bơm cam lồi lên.

Bốn quy tắc:

1. **Vật thể chuyển động vẽ bằng code, phần tĩnh dùng ảnh.** Nước, vòng, cọc, bọt và nút bơm vẽ bằng code, với gradient, nét viền và vệt sáng: vòng phải xoay tự do, tách thành hai lớp để cọc xuyên qua, và nét ở mọi cỡ bể. Vỏ máy, hình minh họa của thẻ chế độ, nền màn hình chính, biểu tượng app và ảnh cho trang store là ảnh làm bằng Asset House. Không dùng ảnh chụp.
2. **Bóng và trong.** Mỗi bề mặt nhựa có một vệt sáng ở phía trên bên trái và một cạnh tối ở phía dưới bên phải.
3. **Vật thể trong bể luôn có viền đậm.** Màu vòng và màu nước có độ tương phản thấp (1,3 đến 2,5 lần), nên viền là thứ giúp nhìn rõ vòng.
4. **Chỉ có một giao diện sáng.** Không có chế độ tối.

Ring Toy không dùng màu, hình dạng hay chi tiết nào của Tile Toy, và không sao chép kiểu dáng của một món đồ chơi có thương hiệu.

## Token được tổ chức thế nào

Có hai lớp:

- **Token gốc:** giá trị thô, ví dụ `teal.500`. Component không bao giờ dùng trực tiếp.
- **Token ngữ nghĩa:** tên theo mục đích, ví dụ `color.shell.base`, trỏ tới một token gốc. Component chỉ dùng lớp này.

Không có lớp token riêng cho từng component; với một game nhỏ, phần đặc tả component bên dưới là đủ.

Toàn bộ token nằm trong một file `lib/ui/tokens.dart`. Không giá trị màu, cỡ chữ hay khoảng cách nào được viết trực tiếp ở nơi khác. Ngoại lệ duy nhất là công cụ chỉnh thông số (bảng chỉnh và viền vùng lực), vì chúng chỉ hiện trong bản build có cờ `TUNING`.

Trong code, token gốc là hằng private của file token. Token ngữ nghĩa là hằng tĩnh của các lớp `AppColors`, `AppSpace`, `AppRadius`, `AppStroke`, `AppShadow`, `AppDepth`, `AppTouch`, `AppMotion` và `AppLayout`; ví dụ `color.ring.a.shade` là `AppColors.ringAShade`. Ngoài ra có `AppText` (kiểu chữ), `AppBubble` (đường kính bọt), `AppOpacity` và `AppSize` (độ đục và kích thước của component).

## Màu

### Token gốc

| Token | Giá trị | | Token | Giá trị |
| --- | --- | --- | --- | --- |
| `teal.200` | `#9FE3DA` | | `coral.500` | `#FF5A5F` |
| `teal.500` | `#19B5A5` | | `coral.700` | `#D93A40` |
| `teal.700` | `#0E7F75` | | `coral.800` | `#B3262D` |
| `teal.900` | `#0A4F4A` | | `sun.400` | `#FFC83D` |
| `water.200` | `#BFEFFF` | | `sun.600` | `#B77A00` |
| `water.500` | `#4FB8E8` | | `orange.500` | `#FF8A3D` |
| `ink.900` | `#10253A` | | `orange.700` | `#D9621A` |
| `ink.700` | `#24405A` | | `cream` | `#FFF8EC` |
| `ink.600` | `#4A6076` | | `white` | `#FFFFFF` |
| `water.700` | `#2E8FC2` | | | |

### Token ngữ nghĩa

| Token | Trỏ tới | Dùng cho |
| --- | --- | --- |
| `color.shell.base` | `teal.500` | Thân vỏ máy |
| `color.shell.highlight` | `teal.200` | Vệt sáng trên vỏ máy |
| `color.shell.shade` | `teal.700` | Cạnh tối của vỏ máy |
| `color.shell.edge` | `teal.900` | Viền ngoài vỏ máy, khung cửa sổ bể |
| `color.water.top` | `water.200` | Đầu trên của gradient nước; màu nằm dưới ảnh nền và ba hình minh họa của màn hình chính trong lúc ảnh chưa giải mã xong; nền màn hình khởi động, giống nhau ở chế độ sáng và chế độ tối của máy |
| `color.water.bottom` | `water.500` | Đầu dưới của gradient nước |
| `color.water.band` | `white`, độ đục 10% | Dải sáng trôi trong nước |
| `color.tank.floor` | `water.700` | Đáy bể dốc |
| `color.bubble` | `white`, độ đục 60% | Bọt nước |
| `color.outline` | `ink.700` | Viền của vòng, cọc và nút bơm |
| `color.plastic.sheen` | `white`, độ đục 35% | Đầu đậm của gradient trắng trên nhựa trong |
| `color.plastic.highlight` | `white`, độ đục 50% | Vệt sáng trên nhựa trong |
| `color.ring.a` | `coral.500` | Vòng nhóm A |
| `color.ring.a.shade` | `coral.700` | Nửa sau của vòng nhóm A |
| `color.ring.b` | `sun.400` | Vòng nhóm B |
| `color.ring.b.shade` | `sun.600` | Nửa sau của vòng nhóm B |
| `color.peg.neutral` | `cream` | Cọc ở Cổ điển và Thư giãn |
| `color.pump.base` | `orange.500` | Mặt nút bơm |
| `color.pump.shade` | `orange.700` | Thành nút bơm, và mặt nút khi đang bấm |
| `color.surface` | `cream` | Nền hộp thoại, thẻ, nút phụ và các trang không có ảnh nền |
| `color.text.primary` | `ink.900` | Chữ chính |
| `color.text.secondary` | `ink.600` | Chữ phụ |
| `color.text.onAction` | `white` | Chữ trên nút chính |
| `color.action` | `teal.700` | Nền nút chính, công tắc đang bật |
| `color.action.pressed` | `teal.900` | Nền nút chính khi đang bấm |
| `color.action.tint` | `color.action`, độ đục 10% | Nền nút phụ, nút biểu tượng và thẻ chế độ khi đang bấm, vòng sáng quanh núm công tắc khi đang bấm |
| `color.danger` | `coral.800` | Chữ báo lỗi |
| `color.scrim` | `ink.900`, độ đục 50% | Lớp phủ sau hộp thoại |
| `color.switch.off` | `ink.600`, độ đục 30% | Nền công tắc đang tắt |
| `color.switch.thumb` | `white` | Núm công tắc |

Ở Cổ điển và Thư giãn, 10 vòng vẫn chia thành 5 vòng nhóm A và 5 vòng nhóm B, nhưng màu không mang luật. Ở Xếp màu, cọc trái lấy màu nhóm A và cọc phải lấy màu nhóm B.

### Độ tương phản đã kiểm tra

Tính theo công thức WCAG. Chữ thường cần ít nhất 4,5 lần; chữ lớn và chi tiết đồ họa cần ít nhất 3 lần.

| Cặp màu | Tỉ lệ | Đạt |
| --- | --- | --- |
| `color.text.primary` trên `color.surface` | 14,8 | Có |
| `color.text.secondary` trên `color.surface` | 6,2 | Có |
| `color.text.onAction` trên `color.action` | 4,9 | Có |
| `color.danger` trên `color.surface` | 6,2 | Có |
| `color.action` trên `color.surface` | 4,6 | Có |
| `color.text.primary` trên `color.water.top` | 12,6 | Có |
| `color.text.primary` trên `color.shell.base` | 6,1 | Có |
| `color.text.primary` trên `color.pump.base` | 6,6 | Có |
| `color.outline` trên `color.water.top` | 8,7 | Có |
| `color.outline` trên `color.water.bottom` | 4,8 | Có |
| `color.outline` trên `color.ring.a` | 3,5 | Có, mức đồ họa |
| `color.outline` trên `color.ring.b` | 6,9 | Có |
| `white` trên `color.shell.base` | 2,6 | **Không** |
| `color.action` trên `color.water.top` | 3,9 | **Không** |
| `color.ring.a` trên `color.water.bottom` | 1,4 | **Không** |
| `color.ring.b` trên `color.water.top` | 1,3 | **Không** |

Ba hệ quả:

- Chữ trên vỏ máy dùng `color.text.primary`, không dùng màu trắng.
- Vòng và cọc bắt buộc có viền `color.outline`. Bỏ viền thì vòng chìm vào nước.
- Nút phụ có nền `color.surface`, vì chữ `color.action` không đủ tương phản khi nằm thẳng trên ảnh nền xanh của màn hình chính.

### Không dựa vào màu

Ở Xếp màu, nhóm A và nhóm B còn khác nhau về hoa văn: vòng nhóm B có ba khía ngang trên thân, và cọc nhóm B có ba vạch ngang cùng kiểu. Người không phân biệt được màu vẫn chơi được. Các chế độ khác không vẽ hoa văn, vì ở đó màu không mang luật.

Ba khía cắt ngang nửa trước của vòng, từ lỗ ra mép ngoài: một khía ở giữa, hai khía cách nó 0,25 đơn vị bể. Ba vạch nằm gần đỉnh cọc, cách đỉnh 0,25, 0,5 và 0,75 đơn vị bể, để vẫn thấy được khi cọc đã có đủ 5 vòng. Cả hai dùng màu `color.outline` và dày `stroke.outline`: tương phản với `color.ring.b` là 6,9 lần, còn `color.ring.b.shade` chỉ đạt 2,3 lần. Hoa văn chỉ là hình vẽ; hình dạng va chạm của vòng và cọc hai nhóm giống hệt nhau, đầu cọc nào cũng bo tròn như spec yêu cầu.

## Chữ

Font: **Nunito**, giấy phép SIL Open Font License, nhúng vào app dưới dạng asset. App không tải font qua mạng. Font là một tệp biến thiên `assets/fonts/Nunito.ttf` có trục độ đậm 200 đến 1000, độ đậm mặc định là mỏng nhất; mỗi kiểu chữ đặt cả `fontWeight` lẫn trục `wght`, để không phụ thuộc vào cách engine ghép độ đậm với tệp biến thiên. Tệp có đủ chữ cái và dấu tiếng Việt (đã đối chiếu từng ký tự trong bảng mã của tệp); hiển thị thật trên máy vẫn phải kiểm ở mọi cỡ trong bảng.

| Token | Cỡ / chiều cao dòng | Độ đậm | Dùng cho |
| --- | --- | --- | --- |
| `text.display` | 40 / 44 | 800 | Thời gian ở màn hình kết quả |
| `text.title` | 28 / 34 | 800 | Tên game, tiêu đề hộp thoại |
| `text.heading` | 20 / 26 | 700 | Tên chế độ, tiêu đề mục |
| `text.hud` | 20 / 24 | 800 | Đồng hồ và bộ đếm trong ván |
| `text.body` | 16 / 22 | 600 | Nội dung, nhãn cài đặt |
| `text.label` | 14 / 18 | 700 | Chữ trên nút |
| `text.caption` | 12 / 16 | 600 | Ghi chú, số phiên bản |

- Cỡ chữ nhỏ nhất là 12.
- Đồng hồ dùng chữ số có bề rộng bằng nhau, để con số không nhảy ngang khi đang chạy. Nunito không có tính năng chữ số cùng bề rộng (`tnum`), nhưng mười chữ số mặc định của tệp đã rộng bằng nhau: 600 đơn vị ở độ đậm 800, đo bằng fontTools. Vì vậy không cần ô có bề rộng cố định; một test nạp tệp font thật và kiểm điều này, để bắt lỗi nếu font bị thay.
- Mọi màn hình dùng cỡ chữ cố định, không theo cỡ chữ của hệ thống.

## Khoảng cách, bo góc, đổ bóng

| Nhóm | Token và giá trị |
| --- | --- |
| Khoảng cách | `space.1` = 4, `space.2` = 8, `space.3` = 12, `space.4` = 16, `space.6` = 24, `space.8` = 32, `space.12` = 48 |
| Bo góc | `radius.sm` = 8, `radius.md` = 16, `radius.lg` = 24, `radius.shell` = 40, `radius.pill` = 999 |
| Bề dày viền | `stroke.outline` = 2, `stroke.edge` = 3, `stroke.bubble` = 1 |
| Đổ bóng | `shadow.sm`: lệch xuống 2, nhòe 4, `ink.900` 20% · `shadow.md`: lệch xuống 4, nhòe 12, `ink.900` 25% |
| Độ dày nút | `depth.pump` = 6, `depth.pumpPressed` = 1, `depth.button` = 4 |
| Kích thước component | `size.button` = 52, `size.icon` = 24, `size.switchWidth` = 56, `size.switchHeight` = 32, `size.dialogMaxWidth` = 360, `size.modePicture` = 56, `size.bannerWidth` = 320, `size.bannerHeight` = 50 |
| Độ đục | `opacity.disabled` = 0,4, `opacity.pumpPaused` = 0,5, `opacity.lockedPicture` = 0,7 |
| Vùng chạm | `touch.min` = 48, `touch.pump` = 88 |
| Bố cục màn hình | `layout.hudHeight` = 56, `layout.pumpZoneHeight` = 136, `layout.tankMaxWidth` = 480, `layout.contentMaxWidth` = 480, theo [05-screens.md](05-screens.md) |

Đơn vị là điểm logic của Flutter. Vật thể trong bể dùng đơn vị của bể theo [02-game-spec.md](02-game-spec.md), trừ bề dày viền và đường kính bọt nước: viền luôn dày `stroke.outline` điểm logic (viền bọt nước dày `stroke.bubble`), và bọt nước luôn có đường kính từ 4 đến 12 điểm logic, dù bể to hay nhỏ.

## Chuyển động

| Token | Giá trị | Dùng cho |
| --- | --- | --- |
| `motion.press` | 80 ms, giảm tốc | Nút lún xuống và bật lên |
| `motion.fast` | 150 ms, giảm tốc | Công tắc, đổi trạng thái nhỏ |
| `motion.base` | 250 ms, giảm tốc | Hộp thoại hiện ra, chuyển màn hình, dòng gợi ý mờ đi |
| `motion.pop` | 400 ms, giảm tốc có nảy | Huy hiệu kỷ lục mới, bộ đếm khi có vòng mới được tính |
| `motion.fade` | 600 ms, tuyến tính | Vòng mờ đi ở Thư giãn; hiện lại cũng mất chừng đó |

Game không đọc cài đặt giảm chuyển động của hệ thống: mọi hiệu ứng luôn chạy.

## Cách vẽ từng chất liệu

**Nhựa trong** (nút bơm, vòng):

1. Tô màu nền của bề mặt.
2. Phủ một gradient trắng từ góc trên bên trái, độ đục từ 35% về 0%.
3. Vẽ một vệt sáng hẹp màu trắng, độ đục 50%, dọc theo cạnh trên bên trái.
4. Vẽ cạnh tối bằng màu `shade` ở phía dưới bên phải.
5. Vẽ viền ngoài.

**Nước:** gradient dọc từ `color.water.top` xuống `color.water.bottom`. Thêm ba dải sáng mờ màu trắng, độ đục 10%, trôi chậm theo chiều ngang; chúng chỉ để trang trí.

**Bọt nước:** hình tròn màu `color.bubble`, viền trắng dày `stroke.bubble`, đường kính từ 4 đến 12, nhỏ dần và mờ dần khi bay lên.

## Component

### Vỏ máy

Chiếm toàn màn hình chơi. Vỏ máy là ảnh làm bằng Asset House: nhựa trong màu `color.shell.base`, vệt sáng ở phía trên bên trái và cạnh tối ở phía dưới bên phải, cùng hướng sáng với các vật thể vẽ bằng code. Ảnh chỉ có thân vỏ và viền nhựa; khung cửa sổ bể và nút bơm vẽ bằng code đè lên. Nền phía sau góc bo là `color.shell.edge`, và màu `color.shell.base` nằm dưới ảnh trong lúc ảnh chưa giải mã xong. Vỏ máy nằm cả dưới thanh trạng thái và thanh điều hướng của hệ thống, và biểu tượng trên hai thanh này màu tối. Vỏ máy chứa ba vùng từ trên xuống: thanh HUD, cửa sổ bể, vùng nút bơm.

Cách cắt và kéo giãn ảnh, để phủ mọi tỉ lệ màn hình mà không méo:

- Một tệp `assets/images/shell.webp` cỡ 1152 × 2048 dùng cho mọi máy, vẽ ở tỉ lệ 3 điểm ảnh cho một điểm logic.
- Ảnh được cắt thành chín mảnh. Bốn góc 48 × 48 điểm logic giữ nguyên cỡ và chứa trọn đường cong cùng các vệt sáng. Bốn cạnh chỉ giãn theo chiều dọc của cạnh đó. Mảnh giữa giãn theo cả hai chiều.
- Vì vậy phần nằm ngoài bốn góc phải trơn: cạnh thẳng và đều, mảnh giữa chỉ có một gradient mềm, không có chi tiết hay hoa văn.
- Mép vỏ trong ảnh trùng với mép ảnh. Góc bo trong ảnh có bán kính `radius.shell`, và code cắt ảnh theo cùng bán kính đó.
- Viền nhựa dày tối đa 12 điểm logic, để không chạm khung bể vốn cách mép màn hình `space.4`.

`test/shell_test.dart` vẽ ảnh thật ở năm cỡ màn hình, từ 360 × 640 đến 1024 × 1366. Test kiểm góc giống nhau ở mọi cỡ, ảnh phủ tới mép, `color.text.primary` đạt 4,5 lần dưới nút tạm dừng và `color.outline` đạt 3 lần quanh nút bơm. Ảnh mới không đạt thì sửa ảnh, không hạ ngưỡng.

### Cửa sổ bể

Hình chữ nhật tỉ lệ 10:16, bo góc `radius.lg`, khung `color.shell.edge` dày `stroke.edge`. Khung nằm phía ngoài hình chữ nhật của bể, để không che vòng nằm sát thành bể. Mép trong có bóng đổ vào trong, dùng giá trị của `shadow.sm`, để bể trông như lõm xuống so với vỏ máy.

Đáy bể dốc là một mảng phẳng màu `color.tank.floor`, không viền, vẽ đè lên vòng và cọc: nó che chân cọc chìm trong đáy và cắt mép dưới của vòng, giống cách cửa sổ bể cắt vòng nằm trên đáy phẳng. Đáy phẳng không được vẽ.

### Vòng và cọc

- **Vòng:** vẽ thành hình elip dẹt có lỗ ở giữa, như nhìn từ hơi cao, nên elip cao hơn thân va chạm: nửa trục đứng của elip là 0,3 đơn vị bể, của lỗ là 0,1, chốt sau khi thử trên điện thoại thật. Vòng được cắt theo trục dài thành hai nửa; đường cắt không có viền. Nửa sau chỉ tô màu `shade` của nhóm và có viền `color.outline`. Nửa trước vẽ đủ cách vẽ nhựa trong, với màu chính của nhóm và cạnh tối màu `shade`. Khi vòng xoay quá một phần tư vòng, hình được vẽ xoay ngược lại nửa vòng: đường viền không đổi, và nửa sau luôn là nửa ở trên.
- **Cọc:** màu `color.peg.neutral`, hoặc màu của nhóm ở Xếp màu; vẽ theo cách vẽ nhựa trong nhưng không có cạnh tối, vì cọc không có màu `shade`, kể cả khi mang màu của nhóm; viền `color.outline`; đầu bo tròn.
- Thứ tự vẽ: nửa sau của vòng, cọc, nửa trước của vòng.

### Nút bơm

Hình tròn, đường kính `touch.pump`. Mặt nút màu `color.pump.base` theo cách vẽ nhựa trong, nằm trên một thành nút màu `color.pump.shade` cao `depth.pump`. Thành nút chạy từ mặt nút xuống chân nút, nên khi mặt nút lún thì thành nút thấp lại. Cả hộp chứa mặt nút và thành nút là vùng chạm. Nút lún ngay khi ngón tay chạm, và chỉ bật lên khi ngón cuối cùng trên nút nhấc ra.

| Trạng thái | Hình thức |
| --- | --- |
| Bình thường | Mặt nút nổi cao `depth.pump` |
| Đang bấm | Mặt nút lún xuống còn `depth.pumpPressed`, màu chuyển sang `color.pump.shade`, trong `motion.press` |
| Tạm dừng | Độ đục `opacity.pumpPaused`, không nhận chạm |

Nút bơm không có chữ.

### Nút chính và nút phụ

| Thuộc tính | Nút chính | Nút phụ |
| --- | --- | --- |
| Nền | `color.action` | `color.surface` |
| Chữ | `color.text.onAction`, `text.label` | `color.action`, `text.label` |
| Viền | Không | `color.action`, dày `stroke.outline` |
| Chiều cao | 52 | 52 |
| Bo góc | `radius.pill` | `radius.pill` |
| Khi bấm | Nền `color.action.pressed`, lún `depth.button` | Nền phủ thêm `color.action.tint` |
| Khi vô hiệu | Độ đục 40% | Độ đục 40% |

Chiều cao 52 là chiều cao mặt nút. Nút chính có thêm thành màu `color.action.pressed` cao `depth.button` ở dưới mặt nút, và mặt nút lún xuống che hết thành; nút phụ chừa sẵn chỗ ấy, để hai nút đặt cạnh nhau thẳng hàng. Hai nút có tổng chiều cao 56.

Mỗi màn hình có nhiều nhất một nút chính.

Khi việc mà nút bắt đầu còn đang chạy, như tải giá hay xử lý giao dịch, nút hiện một vòng xoay cỡ `size.icon`, nét `stroke.outline`, cùng màu với nhãn và thay cho nhãn.

### Nút biểu tượng

Vùng chạm `touch.min`, biểu tượng 24, màu `color.text.primary`. Dùng bộ biểu tượng Material kiểu bo tròn có sẵn trong Flutter. Khi bấm, nền là hình tròn `color.action.tint`; khi vô hiệu, độ đục 40%.

### Bộ đếm và đồng hồ

Mỗi cái là một viên thuốc nền `color.surface`, bo góc `radius.pill`, cao 36, đệm ngang `space.3`, chữ `text.hud` màu `color.text.primary`. Khi có vòng mới được tính, bộ đếm phóng to theo `motion.pop`.

Ở Thư giãn, nút “Xáo lại” thay cho đồng hồ và dùng cùng kiểu viên thuốc, với vùng chạm cao `touch.min`. Khi bấm, nền phủ thêm `color.action.tint`.

### Dòng gợi ý

Một viên thuốc nền `color.surface`, bo góc `radius.pill`, đệm ngang `space.4` và đệm dọc `space.2`, chữ `text.body` màu `color.text.primary`, canh giữa. Viên thuốc nằm giữa bể và cách mép bể ít nhất `space.4`; chữ dài hơn bề rộng đó thì xuống dòng. Chữ nằm trên nền viên thuốc chứ không nằm thẳng trên nước, nên luôn đạt độ tương phản 4,5 lần. Dòng gợi ý không nhận chạm. Nó mờ đi trong `motion.base` ở lần bấm nút bơm đầu tiên, và hiện lại ngay khi ván về Sẵn sàng. Chữ của nó nằm ở mục “Màn hình chơi” của [05-screens.md](05-screens.md).

### Nền màn hình chính

Một ảnh làm bằng Asset House, như nhìn vào trong bể: nước xanh nhạt, một vòng coral ở phía trên, một vòng vàng ở phía dưới và vài bọt nước. Ảnh nằm cả dưới thanh trạng thái và thanh điều hướng của hệ thống. Chỉ màn hình chính có ảnh này; cài đặt giữ nền `color.surface`.

- Một tệp `assets/images/home_background.webp` cỡ 1152 × 2048 dùng cho mọi máy, phóng cho phủ kín màn hình và canh giữa. Điện thoại dài mất tới 12% bề ngang ở mỗi bên; tablet mất tới 12,5% chiều cao ở trên và ở dưới.
- Vì vậy vòng và bọt nước lớn nằm cách hai mép bên ít nhất 13% bề ngang, và phần giữa ảnh, từ 28% đến 70% chiều cao, chỉ có nước trơn.
- Chỉ tên game và nút bánh răng nằm thẳng trên ảnh. `test/home_pictures_test.dart` vẽ ảnh thật ở năm cỡ màn hình và kiểm `color.text.primary` đạt 4,5 lần dưới hai phần này. Ảnh mới không đạt thì sửa ảnh, không hạ ngưỡng và không phủ lớp mờ bằng code.

### Thẻ chế độ

Nền `color.surface`, bo góc `radius.lg`, bóng `shadow.sm`, đệm `space.4`. Bên trái là hình minh họa của chế độ (ảnh làm bằng Asset House) trong ô vuông `size.modePicture`, bo góc `radius.md`, cách phần chữ `space.4`. Bên phải là tên (`text.heading`) và một dòng phụ (`text.caption` màu `color.text.secondary`, ví dụ kỷ lục). Khi bấm, nền phủ thêm `color.action.tint`. Thẻ bị khóa có biểu tượng ổ khóa bo tròn cỡ `size.icon` màu `color.text.secondary` ở góc trên bên phải, và hình minh họa có độ đục `opacity.lockedPicture`; bấm vào sẽ mở hộp thoại bản đầy đủ. Nền thẻ và chữ không mờ đi: ở độ đục 70%, dòng phụ chỉ còn đạt 3,2 lần.

Mỗi hình là một ảnh vuông kín, như một cửa sổ nhỏ nhìn vào bể, và chỉ có một ý để vẫn rõ ở cỡ 56:

| Chế độ | Tệp | Hình |
| --- | --- | --- |
| Cổ điển | `mode_classic.webp` | Một cọc có năm vòng coral và vàng xen kẽ |
| Thư giãn | `mode_relax.webp` | Một vòng vàng trôi giữa bọt nước. Không dùng vòng coral, để không lẫn với biểu tượng app |
| Xếp màu | `mode_color.webp` | Hai cọc cùng màu với vòng của nó, như trong game: cọc trái và bốn vòng màu coral, cọc phải và bốn vòng màu vàng |

Mỗi tệp cỡ 224 × 224, đủ cho màn hình bốn điểm ảnh một điểm logic. Vòng vàng trong hình Xếp màu không có ba khía như trong game: ở cỡ này khía chỉ là nhiễu, và tên chế độ nằm ngay bên cạnh.

### Công tắc

Cao 32, rộng 56. Bật: nền `color.action`. Tắt: nền `ink.600` độ đục 30%. Núm trắng có bóng `shadow.sm`, chuyển trong `motion.fast`. Công tắc nằm ở cuối một dòng cài đặt, cách nhãn ít nhất `space.4`. Nhãn dùng `text.body`; ghi chú, nếu có, nằm dưới nhãn và dùng `text.caption` màu `color.text.secondary`. Cả dòng là vùng chạm, cao ít nhất `touch.min`, đệm dọc `space.2`. Khi bấm bất kỳ đâu trên dòng, một vòng tròn `color.action.tint` đường kính 40 hiện quanh núm; khi vô hiệu, cả dòng có độ đục 40%.

### Dòng chọn

Dòng để mở hoặc chọn một thứ, như “Ngôn ngữ” ở cài đặt và từng lựa chọn trong hộp thoại của nó. Nhãn `text.body` bên trái, phần cuối dòng bên phải, cách nhau ít nhất `space.4`; cao ít nhất `touch.min`, đệm dọc `space.2`. Ở cài đặt, phần cuối là giá trị đang dùng, chữ `text.body` màu `color.text.secondary`; dòng không có giá trị, như “Khôi phục giao dịch”, có biểu tượng mũi tên phải bo tròn cỡ `size.icon` màu `color.text.secondary`. Trong danh sách chọn, dòng đang chọn có biểu tượng dấu ✓ bo tròn cỡ `size.icon` màu `color.action`. Khi bấm, nền phủ `color.action.tint`, bo góc `radius.md`.

### Hộp thoại

Nền `color.surface`, bo góc `radius.lg`, bóng `shadow.md`, đệm `space.6`, rộng tối đa 360, cách mép màn hình ít nhất `space.6`. Hộp thoại có ô quảng cáo chỉ cách mép `space.4`, và ô đó tràn qua đệm ngang. Phía sau là `color.scrim`. Hiện ra trong `motion.base`: mờ dần và trồi lên 5% chiều cao của hộp thoại. Mỗi nút trong hộp thoại rộng bằng hộp thoại, cách nhau `space.3`.

### Huy hiệu kỷ lục mới

Dòng “Kỷ lục mới!” kiểu `text.heading`, giữa hai biểu tượng ngôi sao bo tròn cỡ `size.icon` màu `color.action`, cách chữ `space.2`. Nunito không có ký tự ★ nên ngôi sao là biểu tượng. Huy hiệu nằm trên thời gian vừa đạt ở Kết quả, cách `space.3`, và phóng to từ 0 theo `motion.pop`.

### Ô quảng cáo

Một vùng cố định 320 × 50, bằng cỡ banner, nền `color.surface`. Vùng này được giữ chỗ ngay từ đầu, để bố cục không nhảy khi quảng cáo tải xong. Khi quảng cáo không tải được, vùng này thành trong suốt nhưng vẫn giữ chỗ, để không nút nào dịch chỗ dưới ngón tay. Khi người chơi đã mua bản đầy đủ, cả vùng và khoảng cách của nó biến mất. Ô quảng cáo cách mọi phần tử bấm được ít nhất `space.6`.

## Ảnh làm bằng Asset House

Claude Code điều khiển ứng dụng Asset House qua dòng lệnh để tạo ảnh, theo quy trình đã dùng ở Tile Toy. Ring Toy chỉ dùng lại quy trình; không dùng lại ảnh, prompt hay kiểu dáng của Tile Toy.

| Ảnh | Dùng ở | Mốc |
| --- | --- | --- |
| Vỏ máy | Màn hình chơi | 2 |
| Hình minh họa của ba thẻ chế độ | Màn hình chính | 2 |
| Nền màn hình chính | Màn hình chính | 2 |
| Biểu tượng app | Màn hình điện thoại và trang store | 2 |
| Ảnh nổi bật và hình trang trí cho ảnh chụp màn hình | Trang store | 4 |

Quy tắc:

- Prompt viết riêng cho Ring Toy. Không dùng tác phẩm của bên thứ ba làm ảnh đầu vào, và không mô tả một món đồ chơi có thương hiệu.
- Ảnh theo hướng nhựa trong và bảng màu ở mục “Màu”. Ảnh tham chiếu kiểu dáng cho mọi ảnh là ảnh concept cả món đồ chơi, ghi ở `docs/credits.md`; ảnh này nằm trong Asset House và không vào app.
- Chữ đặt trên ảnh vẫn phải đạt mức tương phản nêu ở mục “Độ tương phản đã kiểm tra”.
- Mỗi đợt tạo ảnh được ghi vào `docs/credits.md`: ngày, model, prompt và giấy phép.

## Âm thanh

Âm thanh là một phần của cảm giác nhựa. Danh sách sự kiện nằm ở spec; ở đây chỉ mô tả chất âm.

| Âm | Chất âm | Độ dài |
| --- | --- | --- |
| “Bụp” | Trầm, mềm, như bóp một quả bóp cao su dưới nước | Khoảng 100 ms |
| “Tách” | Nhựa gõ nhựa, nhỏ và khô | Khoảng 40 ms |
| “Cạch” | Nhựa rơi vào khớp, rõ hơn “tách” | Khoảng 80 ms |
| Nhạc thắng | Ba nốt đi lên, tiếng chuông đồ chơi | Khoảng 1 giây |
| Tiếng chuông của Thư giãn | Một tiếng chuông nhỏ, nhẹ hơn nhạc thắng | Khoảng 1 giây |

Không có nhạc nền.

Năm tệp âm thanh lấy từ nguồn miễn phí, do tác giả chọn. Nguồn và giấy phép của từng tệp được ghi ở `docs/credits.md`.

## Biểu tượng app

Một chiếc vòng màu `coral.500` đang lồng vào cọc màu `cream`, trên nền `teal.500` có vệt sáng theo cách vẽ nhựa trong. Không có chữ. Không vẽ lại hình dáng của món đồ chơi thật nào. Vòng và cọc làm bằng Asset House; nền dựng từ token.

- **Bố cục:** một cọc thấp có đầu tròn và chân, một vòng nghiêng khoảng 18 độ, bên phải cao hơn, lồng quanh thân cọc.
- **Biểu tượng thích ứng của Android:** mỗi lớp 108 dp. Lớp trước có vòng và cọc, nằm trọn trong vòng tròn đường kính 66 dp mà không mặt nạ nào cắt tới; lớp nền phủ kín. `test/app_icon_test.dart` kiểm hai điều này ở mọi cỡ.
- **Không có viền đậm**, khác với vòng trong bể. Coral và `teal.500` gần cùng độ sáng (1,2 lần), nên quanh vòng và cọc có một bóng `teal.900` để hình không chìm khi mất màu.
- **Lớp đơn sắc:** một hình vector vẽ lại vòng và cọc, cho biểu tượng theo chủ đề của Android 13 trở lên. Vòng hở ở chỗ đi sau cọc và cọc hở ở chỗ đi sau vòng, vì hình chỉ có một màu.
- **Android 7:** tệp `ic_launcher.png` là chính hình đó trong ô vuông bo góc.
- **Ảnh cho trang store:** `docs/store/icon_1024.png`, ô vuông kín, không trong suốt, không bo góc, vì store tự bo góc.

## Những gì chưa có

- Màu chưa được nhìn thử trên màn hình điện thoại ngoài trời.
- Ảnh nổi bật và ảnh chụp màn hình cho trang store chưa được tạo.
