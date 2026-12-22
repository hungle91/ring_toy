# Ring Toy: Đặc tả gameplay

20/12/2026 · Trạng thái: bản nháp, thông số đã khóa sau buổi chỉnh trên máy thật

Tài liệu này mô tả luật chơi, điều khiển và mô hình vật lý. Các con số trong mục “Thông số khởi điểm” đã được thử trên máy thật và khóa làm giá trị mặc định trong `lib/game/physics_params.dart`; năm mốc của MVP nằm ở [01-product-brief.md](01-product-brief.md).

## Thuật ngữ

Thuật ngữ của Ring Toy nằm ở [GLOSSARY.md](../GLOSSARY.md): bể, vòng, mép vòng, cọc, vòi, vùng lực, vùng chết, nút bơm, nhịp bơm, trên cọc, được tính, ván, chế độ, kiểu máy. Tài liệu này dùng đúng các từ đó.

## Bể và hệ tọa độ

- Bể rộng 10 đơn vị, cao 16 đơn vị. Gốc tọa độ ở góc trên bên trái, trục y hướng xuống. Đáy bể ở y = 16.
- Tỉ lệ 10:16 cố định trên mọi màn hình. Bể co giãn cho vừa vùng trống bên trong vỏ máy; phần dư thuộc về vỏ máy.
- Màn hình khóa ở chiều dọc.
- Bốn thành bể là vật cản tĩnh. Vòng không bao giờ ra khỏi bể.

## Vật thể

**Vòng.** Mỗi ván có 10 vòng. Vòng được mô phỏng như đang nhìn nghiêng: một thân cứng gồm hai mép hình tròn, không có gì ở giữa.

- Khoảng cách giữa tâm hai mép: 1,0 đơn vị. Bán kính mỗi mép: 0,2 đơn vị.
- Chỉ hai mép va chạm với thành bể, cọc và mép của vòng khác. Phần giữa vòng không va chạm.
- Vì phần giữa rỗng, cọc có thể luồn qua giữa hai mép, và vòng tự trượt xuống dọc cọc.
- 10 vòng chia thành hai nhóm màu, mỗi nhóm 5 vòng. Màu chỉ mang luật ở chế độ Xếp màu; ở các chế độ khác màu chỉ để trang trí.

**Cọc.** Có 2 cọc, dựng từ đáy bể.

- Vị trí: x = 4 và x = 6. Cao 3 đơn vị (đỉnh ở y = 13), dày 0,3 đơn vị.
- Đỉnh cọc bo tròn và cọc không có ma sát, để mép vòng trượt sang một bên thay vì đứng yên trên đỉnh. Khi cọc có ma sát 0,3 như các vật khác, vòng rơi ngang lệch tâm cọc khoảng 0,32 đến 0,33 đơn vị bị ma sát giữ lại trên đỉnh cọc (đo trong mô phỏng).
- Vòng đã vào cọc nằm chồng lên nhau, vòng dưới cùng tựa lên đáy bể. Bán kính mép và độ dày cọc được chọn để điều này xảy ra: một vòng trên cọc chỉ xê dịch ngang được 0,3 đơn vị, ít hơn bề rộng một mép (0,4 đơn vị), nên hai vòng không nằm cạnh nhau ở cùng độ cao được. Trong mô phỏng, một cọc chứa được 9 đến 10 vòng.

**Vòi.** Có 2 vòi ở đáy bể, tại x = 2 và x = 8, phun thẳng lên. Nút bơm trái điều khiển vòi trái, nút bơm phải điều khiển vòi phải.

**Thứ tự vẽ.** Để cọc trông như xuyên qua vòng, mỗi vòng được vẽ thành hai lớp: nửa sau của vòng, rồi cọc, rồi nửa trước của vòng.

## Điều khiển

**Nút bơm.** Mỗi lần bấm sinh ra một nhịp bơm ở vòi tương ứng. Giữ nút không phun thêm nước, giống đồ chơi thật: muốn phun tiếp phải nhả ra rồi bấm lại. Bấm lại khi nhịp trước chưa tắt sẽ bắt đầu nhịp mới từ đầu, lực không cộng dồn. Hai nút bấm cùng lúc được.

**Nghiêng máy.** Hướng trọng lực trong bể đi theo độ nghiêng của máy: vòng luôn trôi về phía cạnh thấp hơn của máy. Máy dựng đứng thì vòng rơi thẳng xuống đáy. Máy nằm ngang thì vòng gần như lơ lửng. Máy lộn ngược thì vòng rơi về phía đỉnh bể. Ở trạng thái Sẵn sàng và Hoàn thành, nghiêng máy không có tác dụng; xem mục “Trạng thái ván”.

**Tắt nghiêng máy.** Cài đặt cho phép tắt. Khi tắt, trọng lực luôn hướng thẳng xuống đáy bể. Đây là cách chơi cho người nằm hoặc dùng tablet.

## Mô hình vật lý

Không mô phỏng chất lỏng. Cảm giác “trong nước” đến từ ba thành phần.

**1. Nước.** Trọng lực trong bể yếu hơn ngoài đời, và mọi vòng chịu lực cản tỉ lệ với vận tốc, cả khi tịnh tiến lẫn khi xoay. Kết quả là vòng rơi chậm, đạt tốc độ tối đa rồi giữ nguyên, và ngừng xoay dần.

**2. Nhịp bơm.** Mỗi nhịp bơm tạo một vùng lực hình nón cụt phía trên vòi: hẹp ở miệng vòi, mở rộng dần lên trên. Miệng vòi phải đủ rộng để vòng đang nằm ở đáy bể ngay trên vòi có cả hai mép trong vùng lực.

- Lực hướng thẳng lên theo trục vòi.
- Lực mạnh nhất ngay tại vòi, giảm đều về 0 ở cuối tầm.
- Lực mạnh nhất ở thời điểm bấm, giảm đều về 0 khi hết thời lượng nhịp.
- Lực được tính riêng cho từng mép vòng, theo vị trí của mép đó. Vòng chỉ có một mép nằm trong vùng lực sẽ bị xoay lộn; vòng nằm trọn trong vùng lực sẽ bị đẩy thẳng lên.
- Mỗi nhịp có độ mạnh lệch ngẫu nhiên trong khoảng ±10%, để hai lần bấm không cho kết quả giống hệt nhau.

**3. Nghiêng máy.** Vectơ trọng lực trong bể bằng thành phần gia tốc trọng trường nằm trong mặt phẳng màn hình, nhân với hệ số trọng lực trong nước. Tín hiệu gia tốc kế đi qua bộ lọc thông thấp trước khi dùng, để vòng không giật.

### Thông số khởi điểm

| Thông số | Giá trị | Ghi chú |
| --- | --- | --- |
| Trọng lực trong nước | 8 đơn vị/s² | Khi máy dựng đứng |
| Lực cản tịnh tiến | 1,5 | Tốc độ rơi tối đa khoảng 5,3 đơn vị/s |
| Lực cản xoay | 2,0 | |
| Độ nảy | 0,2 | |
| Ma sát | 0,3 | Của vòng, hai thành bên và đỉnh bể. Cọc không có ma sát; xem mục “Vật thể” |
| Độ dốc đáy bể | 10° | 0 là đáy phẳng; xem mục “Vùng chết” |
| Ma sát đáy bể | 0 | |
| Độ mạnh vòi giữa | 1 | So với hai vòi bên; chỉ có tác dụng khi bật vòi giữa. Xem mục “Vùng chết” |
| Gia tốc đỉnh của nhịp bơm | 100 đơn vị/s² | Ngay tại vòi, lúc vừa bấm |
| Thời lượng nhịp bơm | 0,35 s | |
| Bề rộng vùng lực tại miệng vòi | 1,6 đơn vị | Rộng hơn một vòng (1,4 đơn vị) |
| Nửa góc mở của vùng lực | 20° | |
| Tầm của vùng lực | 12 đơn vị | Tính từ đáy bể |
| Độ lệch ngẫu nhiên của nhịp | ±10% | |
| Hằng số thời gian bộ lọc nghiêng | 0,1 s | |
| Thời gian xác nhận vòng vào cọc | 0,3 s | |

Với các giá trị này, tính trên giấy thì một vòng nằm ngay trên vòi được đẩy lên khoảng 6 đến 7 đơn vị, tức là cao hơn đỉnh cọc (3 đơn vị) một khoảng rộng. Đây là phép tính gần đúng, chưa chạy thử.

Toàn bộ thông số trên, cùng vị trí cọc và vòi, phải chỉnh được ngay trong lúc chơi qua bảng chỉnh thông số.

### Vùng chết

Với các thông số khởi điểm, hai vùng lực chỉ phủ đáy bể ở khoảng x từ 1,2 đến 2,8 và từ 7,2 đến 8,8. Khi nghiêng máy đang bật, người chơi nghiêng để vòng trôi về phía vòi. Khi nghiêng máy tắt, vòng nằm ngoài mọi vùng lực không nhận lực nào.

Mô phỏng không màn hình, với nghiêng máy tắt, cho thấy vòng nằm ngang ở đáy và ngoài hai cọc không kẹt: ở mọi vị trí từ thành bể đến cọc, ít nhất một mép nằm trong vùng lực, và một nhịp bơm nâng vòng ít nhất 1,9 đơn vị. Vòng chỉ kẹt ở ba thế:

1. Trong khe giữa hai cọc: nằm ngang với tâm ở x từ 4,85 đến 5,15, hoặc dựng nghiêng tựa vào một cọc.
2. Dựng đứng sát một thành bể.
3. Dựng đứng tựa vào mặt ngoài của một cọc.

**Đáy bể dốc.** Đáy bể có thể dốc về phía các vòi, giống đồ chơi thật: đáy thấp nhất tại mỗi vòi và cao dần theo khoảng cách tới vòi gần nhất. Đáy vì vậy có dạng chữ V tại mỗi vòi, và đỉnh dốc nằm giữa hai vòi. Độ dốc và ma sát của đáy là hai thông số chỉnh được; độ dốc 0 là đáy phẳng. Chân cọc chìm vào phần đáy nâng lên và đỉnh cọc giữ nguyên độ cao, nên cọc ngắn đi bằng độ cao của đáy tại chân cọc: 0,35 đơn vị ở 10°. Thả lần lượt 10 vòng vào một cọc trong mô phỏng, với ma sát đáy 0, thì số vòng được tính là 8 trên đáy phẳng, 10 ở 10°, 8 ở 20° và 6 ở 30°.

Kết quả đo trong mô phỏng:

- Ma sát giữa vòng và đáy là trung bình nhân của ma sát vòng và ma sát đáy. Với ma sát đáy 0,3, vòng đang nằm yên chỉ tự trượt khi dốc từ khoảng 17°. Với ma sát đáy 0, vòng trượt từ thành bể tới vòi trong 3,4 giây ở 5° và 2,1 giây ở 10°.
- Đáy dốc 10° với ma sát đáy 0 gỡ được thế 2 và thế 3: vòng trượt vào vùng lực.
- Đáy dốc không gỡ được thế 1, vì hai cọc chắn hai bên khe. Cho một bot bấm ngẫu nhiên 8 ván, mỗi ván 5 phút: trên đáy phẳng, trung bình 4,3 vòng kết thúc ở thế kẹt, trong đó 1,9 vòng ở trong khe; trên đáy dốc 10° với ma sát đáy 0, còn 2,5 vòng, tất cả ở trong khe.

**Vòi giữa và lực xòe.** Đây là phương án đang thử cho khe giữa hai cọc, nằm sau hai công tắc của bảng chỉnh thông số, mặc định tắt:

- Lực xòe: lực của mỗi vòi đi dọc tia của hình nón cụt thay vì thẳng lên, nên có thành phần ngang đẩy vòng ra xa trục vòi. Trên trục vòi lực vẫn thẳng lên; ở rìa vùng lực, lực nghiêng đúng bằng nửa góc mở.
- Vòi giữa: một vòi thứ ba nằm giữa hai cọc. Nó chỉ phun khi hai nút bơm được bấm cùng lúc, tức cách nhau không quá 0,15 giây. Bấm một nút thì không phun, kể cả khi ngón tay kia còn đè trên nút còn lại. Độ mạnh của nó so với hai vòi bên là một thông số. Trình đọc màn hình bấm từng nút một nên chưa phun được vòi giữa; việc này phải xử lý nếu vòi giữa được giữ lại.

Kết quả đo trong mô phỏng, trên đáy dốc 10° với ma sát đáy 0 và nghiêng máy tắt:

- Vòi giữa phun thẳng không đưa được vòng ra khỏi khe: vòng lên thẳng rồi rơi lại chỗ cũ. Kèm lực xòe, vòng ra khỏi khe sau 16 đến 23 lần bấm cả hai nút.
- Nếu nút nào cũng làm vòi giữa phun thì bơm thường thổi vòng khỏi cọc: sau 20 nhịp, 5 vòng trên một cọc còn 0 vòng ở độ mạnh 1 và còn 2 vòng ở độ mạnh 0,6. Vì vậy vòi giữa chỉ phun khi bấm cả hai nút. Mỗi lần bấm cả hai nút vẫn thổi vòng trên cọc: 5 vòng còn 1 vòng sau 5 lần.
- Lực xòe mà không có vòi giữa thì dồn vòng vào khe: bot bấm ngẫu nhiên kết thúc với trung bình 8,6 vòng ở trong khe.
- Cho bot bấm ngẫu nhiên, và bấm cả hai nút khi có vòng nằm trong khe quá 2 giây: số vòng được tính nhiều nhất trong 5 phút là 5,0 trên 10, tính trung bình 8 ván, và không vòng nào còn ở trong khe. Chỉ với đáy dốc, con số đó là 0,9. Bot chưa thắng ván nào.

Vòi giữa và lực xòe chưa được thử trên máy thật. Câu “Lực hướng thẳng lên theo trục vòi” ở mục “Mô hình vật lý” chỉ đổi nếu lực xòe được giữ lại sau buổi thử đó. Kết quả thử đáy dốc trên máy thật là câu trả lời cho câu hỏi 7 trong mục “Câu hỏi mốc 1 phải trả lời”.

## Vòng vào cọc

Một vòng được coi là **đang ở trên cọc** khi đoạn thẳng nối tâm hai mép vòng cắt đoạn thẳng trục cọc (từ chân cọc đến đỉnh cọc).

Một vòng được **tính** khi nó ở trên cọc liên tục 0,3 giây. Vòng rời cọc thì bị trừ ngay lập tức. Vòng có thể rời cọc khi máy bị nghiêng mạnh, bị lộn ngược hoặc bị nhịp bơm thổi lên; đây là hành vi mong muốn, giống đồ chơi thật.

## Chế độ chơi

### Cổ điển (miễn phí)

- Bắt đầu: 10 vòng nằm rải ngẫu nhiên ở đáy bể. Đồng hồ hiện 0.
- Đồng hồ bắt đầu chạy ở lần bấm nút bơm đầu tiên và đếm lên.
- Màn hình hiện số vòng đang được tính, dạng “7/10”.
- Thắng khi cả 10 vòng được tính cùng lúc. Đồng hồ dừng ở thời điểm đó.
- Màn hình kết quả hiện thời gian vừa đạt, kỷ lục, và nút chơi lại. Kỷ lục là thời gian ngắn nhất, lưu trên máy.
- Không có thua, không có giới hạn thời gian.

### Thư giãn (miễn phí)

- Không đồng hồ, không kết quả, không kỷ lục.
- Màn hình hiện số vòng đang được tính.
- Khi cả 10 vòng được tính: phát hiệu ứng mừng nhẹ, sau 2 giây các vòng mờ đi rồi xuất hiện lại ở đáy bể. Hiệu ứng là một đợt bọt nước từ mỗi vòi và mỗi cọc.
- Trong lúc chờ và lúc mờ, nút bơm và nghiêng máy vẫn có tác dụng. Vòng rời cọc trong lúc đó không hủy việc xáo lại, và không gây ra lần mừng thứ hai.
- Có nút “Xáo lại” để đưa các vòng về đáy bể bất cứ lúc nào. Nút này xáo ngay, không mờ, và bỏ lần mừng đang dở.
- Mỗi lần xáo, nhịp bơm đang đẩy dở tắt và bọt nước biến mất, như khi chơi lại.
- Cả hai cách xáo đều giữ nguyên trạng thái ván: đang chơi thì chơi tiếp, không quay về Sẵn sàng.

### Xếp màu (bản đầy đủ)

- 5 vòng nhóm A và 5 vòng nhóm B. Cọc trái (x = 4) mang màu nhóm A, cọc phải (x = 6) mang màu nhóm B. Màu của cọc cố định ở mọi ván, để kỷ lục giữa các ván so sánh được.
- Vòng chỉ được tính khi ở trên cọc cùng màu. Vòng ở trên cọc khác màu không được tính và vẫn nằm chồng trên cọc đó.
- Thắng khi 5 vòng nhóm A được tính trên cọc trái và 5 vòng nhóm B được tính trên cọc phải, cùng lúc.
- Màn hình hiện tổng số vòng đang được tính, dạng “7/10”.
- Các luật còn lại giống Cổ điển. Xếp màu có kỷ lục riêng.

## Trạng thái ván

| Trạng thái | Vào khi | Ra khi |
| --- | --- | --- |
| Sẵn sàng | Mở chế độ, hoặc bấm chơi lại | Lần bấm nút bơm đầu tiên → Đang chơi; bấm tạm dừng → Tạm dừng |
| Đang chơi | Rời Sẵn sàng, hoặc tiếp tục sau khi tạm dừng | Bấm tạm dừng, hoặc app mất focus (vào nền, kéo thanh thông báo xuống) → Tạm dừng; đủ 10 vòng ở Cổ điển → Hoàn thành |
| Tạm dừng | Bấm tạm dừng ở bất kỳ trạng thái nào, hoặc app mất focus khi đang chơi | Bấm tiếp tục → trạng thái trước khi tạm dừng; bấm chơi lại → Sẵn sàng; bấm thoát → màn hình chính |
| Hoàn thành | Thắng ở Cổ điển hoặc Xếp màu | Bấm chơi lại → Sẵn sàng; bấm thoát → màn hình chính |

“Bấm tạm dừng” gồm cả nút tạm dừng ở thanh HUD và nút quay lại của Android. Ở trạng thái Tạm dừng, mô phỏng vật lý, nhịp bơm, bọt nước, đồng hồ và cảm biến nghiêng đều dừng, và nút bơm không nhận chạm. Ở trạng thái Sẵn sàng, vật lý vẫn chạy nhưng trọng lực luôn hướng thẳng xuống đáy bể, dù máy nghiêng thế nào; đồng hồ chưa chạy. Nghiêng máy có tác dụng từ lần bấm nút bơm đầu tiên. Lần bấm đó vừa mở ván vừa là một nhịp bơm bình thường. Nhờ vậy mọi ván bắt đầu từ cùng một thế, và không ai đưa được vòng vào cọc trước khi đồng hồ chạy. Ở trạng thái Hoàn thành, vật lý vẫn chạy, nhưng nút bơm không sinh ra nhịp bơm, nhịp đang đẩy dở cũng tắt, và trọng lực lại hướng thẳng xuống đáy bể, để các vòng đã được tính nằm yên trên cọc. Luật này áp dụng cho cả ba chế độ. Chế độ Thư giãn không có trạng thái Hoàn thành.

## Âm thanh và rung

| Sự kiện | Âm thanh | Rung |
| --- | --- | --- |
| Bấm nút bơm | Tiếng “bụp” | Nhẹ |
| Mép vòng chạm cọc hoặc thành bể | Tiếng “tách” nhỏ, to nhỏ theo tốc độ va chạm | Không |
| Vòng được tính | Tiếng “cạch” | Vừa |
| Thắng ván | Đoạn nhạc ngắn | Mạnh |
| Đủ 10 vòng ở Thư giãn | Tiếng chuông nhẹ | Nhẹ |

- Tiếng “tách” có giới hạn tần suất, để nhiều va chạm cùng lúc không thành tiếng ồn.
- Cài đặt có công tắc riêng cho âm thanh và cho rung. Tắt âm thanh thì tắt hết mọi tiếng.
- Mốc 1 làm tiếng “bụp”, “tách”, “cạch” và các mức rung đi kèm. Nhạc thắng và tiếng chuông của Thư giãn thuộc mốc 2, cùng với các chế độ.

## Bọt nước

Mỗi nhịp bơm sinh ra một chùm bọt bay lên từ vòi. Bọt chỉ là hình vẽ, không tham gia va chạm và không tác động lên vòng.

## Tiêu chí nghiệm thu

Các tiêu chí đánh dấu **(tự động)** kiểm được bằng test; còn lại kiểm bằng tay trên máy thật.

| # | Tiêu chí |
| --- | --- |
| 1 | Bấm nút bơm trái chỉ tác động lên các mép vòng nằm trong vùng lực của vòi trái; mép ngoài vùng lực không nhận lực. **(tự động)** |
| 2 | Lực của nhịp bơm bằng 0 ở cuối tầm và ở cuối thời lượng. **(tự động)** |
| 3 | Bấm lại khi nhịp trước chưa tắt không làm lực vượt quá lực đỉnh của một nhịp. **(tự động)** |
| 4 | Vòng có đoạn nối hai mép cắt trục cọc được tính sau 0,3 giây liên tục; rời cọc thì bị trừ ngay. **(tự động)** |
| 5 | Ở Cổ điển, ván chuyển sang Hoàn thành đúng lúc vòng thứ 10 được tính, và đồng hồ dừng. **(tự động)** |
| 6 | Kỷ lục chỉ được ghi đè bởi thời gian ngắn hơn, và còn nguyên sau khi tắt mở lại app. **(tự động)** |
| 7 | Máy dựng đứng: một vòng thả từ đỉnh bể chạm đáy sau 2 đến 4 giây. |
| 8 | Nghiêng máy sang trái khoảng 30°: mọi vòng trôi sang trái. Máy nằm ngang: vòng gần như đứng yên. |
| 9 | Tắt nghiêng máy trong cài đặt: xoay máy theo hướng nào vòng cũng rơi về đáy bể. |
| 10 | App vào nền rồi quay lại: ván ở trạng thái Tạm dừng, đồng hồ không nhảy. |
| 11 | Chơi liên tục 10 phút: không vòng nào lọt ra ngoài bể hoặc xuyên qua cọc. |
| 12 | Tiếng “bụp” và rung đến ngay khi chạm nút, không cảm thấy trễ. |
| 13 | Giữ 60 khung hình mỗi giây với 10 vòng và bọt nước, ở bản profile, trên máy Android yếu nhất mượn được. Ghi model của máy vào issue lúc kiểm. |
| 14 | Ở trạng thái Sẵn sàng, trọng lực hướng thẳng xuống đáy bể với mọi số đọc của gia tốc kế. **(tự động)** |
| 15 | Ở Xếp màu, vòng ở trên cọc khác màu không được tính, và ván chỉ Hoàn thành khi mỗi cọc có đủ 5 vòng cùng màu được tính. **(tự động)** |

## Câu hỏi mốc 1 phải trả lời

Mốc 1 chỉ được ký duyệt khi cả bảy câu có câu trả lời, ghi vào ngay mục này.

1. Mô hình vòng hai mép có cho cảm giác vòng thật không, khi các vòng chồng lên nhau ở phần giữa?

   **Trả lời:** Có. Vòng chồng lên nhau ở phần giữa cho cảm giác như vòng thật. Không đổi thông số vật lý nào.
2. Nhịp bơm theo từng lần bấm có “đã” hơn kiểu giữ nút để phun liên tục không? Bảng chỉnh thông số cần có công tắc để so hai kiểu.

   **Trả lời:** Giữ nhịp bơm theo từng lần bấm; công tắc `holdToSpray` tắt.
3. Đưa cả 10 vòng vào cọc cùng lúc có quá khó không? Nếu có, giảm số vòng hoặc thêm cọc.

   **Trả lời:** Không quá khó. Giữ 10 vòng và 2 cọc.
4. Hai vòi đặt gần hai cọc có thổi bay vòng đã vào cọc quá thường xuyên không?

   **Trả lời:** Không. Giữ vị trí vòi (x = 2 và x = 8) và vùng lực.
5. Máy nằm ngang làm vòng lơ lửng có gây khó hiểu cho người chơi không?

   **Trả lời:** Không gây khó hiểu.
6. Màn hình có tự tắt khi người chơi chỉ nghiêng máy mà không chạm không?

   **Trả lời:** Android không coi số đọc gia tốc kế là thao tác của người dùng, nên app giữ màn hình sáng suốt lúc màn hình chơi mở (`wakelock_plus`, xem [03-system-design.md](03-system-design.md)). Thử trên máy thật với giữ sáng bật: chỉ nghiêng máy 2 phút, không chạm, màn hình không tắt; khi app ở nền không có tiếng nào phát ra. Chưa thử bản không giữ sáng để đo thời gian màn hình tự tắt.
7. Khi tắt nghiêng máy, vòng rơi vào vùng chết có làm ván không thắng được không? Đáy bể dốc về phía hai vòi có giải quyết được không? Bảng chỉnh thông số cần có công tắc tắt nghiêng máy để thử.

   **Trả lời:** Trên đáy phẳng thì có: vòng kẹt ở ba thế ghi trong mục “Vùng chết”. Đáy bể dốc giải quyết được. Thử trên máy thật với đáy dốc 10°, ma sát đáy 0 và nghiêng máy tắt, chơi 5 phút: không vòng nào nằm yên ở chỗ không vòi nào đẩy tới. Mô phỏng vẫn cho thấy vòng có thể kẹt trong khe giữa hai cọc, nhưng buổi thử này không gặp. Nếu gặp lại thì thử vòi giữa và lực xòe, hai công tắc đã có sẵn trong bảng chỉnh thông số. Hai giá trị 10° và 0 được khóa làm mặc định sau buổi chỉnh trên máy thật.
