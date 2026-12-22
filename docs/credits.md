# Ghi nguồn

## Ảnh (`assets/images/`, biểu tượng app)

Mọi ảnh làm bằng Asset House với model Nano Banana 3 (`gemini-nano-banana-3`, Google AI Studio API), do Claude Code điều khiển qua dòng lệnh. Prompt viết riêng cho Ring Toy. Không dùng tác phẩm của bên thứ ba, ảnh hay prompt của Tile Toy làm đầu vào.

Giấy phép: điều khoản của Gemini API (https://aistudio.google.com/docs/terms, bản có hiệu lực 23/03/2026, đọc ngày 22/12/2026) nói Google không nhận quyền sở hữu nội dung được tạo ra, và dịch vụ dành cho người làm phần mềm dùng vào mục đích nghề nghiệp hoặc kinh doanh. Điều khoản cũng cấm dùng dịch vụ như một phần của ứng dụng nhắm tới, hoặc nhiều khả năng được dùng bởi, người dưới 18 tuổi. Ring Toy không gọi API này: app chỉ chứa ảnh tĩnh đã tạo sẵn.

### Vỏ máy (22/12/2026)

Project `ring_toy`, canvas `shell` của Asset House. Tổng cộng 9 ảnh.

**Ảnh concept**, tham chiếu kiểu dáng cho mọi ảnh của Ring Toy, không vào app. Đợt đầu có 4 ảnh, 9:16, 1K, chỉ khác nhau ở câu “Finish”; tác giả chọn ảnh thứ hai (`7045017356695e518da2b2f5421852ec`) nhưng thích cọc của ảnh thứ ba (`ee119fb087215979b9b19b550f8f6b78`). Prompt của ảnh thứ hai:

> Original design of a handheld water ring-toss toy, a single upright device filling the whole tall frame, straight-on front view, no perspective, no hands, no table. The body is one thick piece of glossy see-through teal plastic (#19B5A5), a tall rectangle with large rounded corners and a chunky raised rim. In the middle a large tall window with rounded corners and a dark teal frame (#0A4F4A) opens onto a tank of clear pale blue water, lighter at the top (#BFEFFF) and deeper blue at the bottom (#4FB8E8). Two short cream pegs (#FFF8EC) with round tops stand on the tank floor. Ten small flat rings float and rest in the water, five coral red (#FF5A5F) and five sunny yellow (#FFC83D), with a few round air bubbles. Below the window, two large round orange push buttons (#FF8A3D), one at the left and one at the right. Soft light from the top left: a bright soft highlight along the top left edge of the plastic, a darker teal shade (#0E7F75) along the bottom right edge. Finish: thick bubble-like plastic with a wide rounded bevel, soft light bending inside the rim. Polished 3D toy render for a mobile game, bright and cheerful, plain dark teal background outside the rounded corners. No text, no letters, no numbers, no logo, no brand, no stickers, no characters, not a copy of any existing product.

Ảnh concept cuối cùng (`253f9204d78e594a9a72e9cadc996fd4`) ghép hai ảnh đó, với cả hai làm ảnh đầu vào:

> Edit the first image. Replace only its two cream pegs with the two pegs of the second image: a slim cream stem with a round ball on top and a small round foot. Keep the pegs at the same two places on the tank floor. Keep everything else of the first image exactly the same: the teal plastic body, the rim, the highlights, the window, the water, the rings, the bubbles, the orange buttons, the light and the background. No text, no logo, no brand.

**`shell.webp`**: 4 ảnh, 9:16, 2K (1530 × 2720), với ảnh concept thứ hai làm ảnh tham chiếu. Ảnh đầu tiên (`a37aa8972f1352b1b2543e1b196231c9`) được chọn. Prompt:

> The empty front plate of the toy in the reference image, made of the same glossy see-through teal plastic with the same rim and the same light, but with nothing on it: no window, no tank, no water, no rings, no pegs, no buttons, no holes, no screws, no lines, no patterns. One flat upright rounded rectangle, straight-on front view, no perspective, perfectly symmetrical outline, straight parallel sides, filling almost the whole tall frame with only a thin even margin around it. Plain dark teal background (#0A4F4A) in the margin, no shadow on the background. The corners are round, with a radius of about one tenth of the plate width. Along the outline runs a narrow glossy raised rim, thin, about one thirtieth of the plate width, the same thickness on all four sides, with a crisp bright highlight along the top left and a darker teal (#0E7F75) along the bottom right. Inside the rim the whole plate is one smooth, even, bright teal surface (#19B5A5), slightly lighter (#4CCFC1) toward the top left corner, a very soft gradient with no streaks, no spots, no reflections and no texture. The rim looks like clear candy plastic with light bending softly inside it. Polished clean 3D render for a mobile game. No text, no letters, no logo, no brand.

Các bước xử lý:

1. Cắt sát mép vỏ: 1226 × 2064 điểm ảnh, từ điểm (152, 328).
2. Dựng lại ở cỡ 1152 × 2048 theo chín mảnh: góc 314 × 314 thu về 144 × 144, để bán kính góc bo là 40 điểm logic và viền nhựa dày khoảng 11; các cạnh và mảnh giữa giãn theo.
3. Làm mịn phần thân bên trong viền bằng Gaussian blur, sigma 48, chỉ lấy điểm ảnh của phần thân để màu viền không loang vào.
4. Pha 10% màu `color.shell.highlight` vào phần thân, để đạt mức tương phản của [04-design-system.md](04-design-system.md).
5. Vẽ đè viền rõ hơn, vì trên điện thoại thật viền gốc quá nhạt. Số đo là khoảng cách tới mép ảnh, tính bằng điểm ảnh (3 điểm ảnh là một điểm logic):
   - 0 đến 6: nét ngoài `color.shell.edge`, đậm 55%. Đậm hơn thì nét lẫn vào nền phía sau, trông như vỏ hở mép.
   - 10 đến 21: gờ sáng `#E9FFFB`, mạnh ở phía trên bên trái, yếu ở phía dưới bên phải.
   - 22 đến 32: rãnh `color.shell.edge`, nhạt đi 80% ở hai góc dưới để giữ tương phản quanh nút bơm.
   - 32 đến 36: mép sáng `#E9FFFB`.
   - Từ 36 trở vào: bóng đổ mềm rộng khoảng 10 lên thân vỏ, nhạt dần rồi hết trước vùng nút bơm. Thân vỏ sáng thêm về góc trên bên trái và đậm thêm về góc dưới bên phải.
6. Lưu WebP, chất lượng 95.

### Màn hình chính (22/12/2026)

Project `ring_toy`, canvas `home_background` và `mode_cards` của Asset House. Tổng cộng 11 ảnh; bốn ảnh vào app. Mọi ảnh, trừ bản sửa của Xếp màu, lấy ảnh concept cuối cùng của vỏ máy làm ảnh tham chiếu.

**`home_background.webp`**: 3 ảnh, 9:16, 2K (1530 × 2720), chỉ khác nhau ở câu tả vòng và bọt nước. Ảnh thứ ba (`51a7e2b041ee588ba7e72e196c5e7487`) được chọn. Prompt:

> Calm, very light background picture for the home screen of a mobile game, a tall frame filled to all four edges with the clear water of the toy in the reference image, as if the camera were inside the tank. No device body, no window, no frame, no rim, no pegs, no buttons, no water surface line. The water is a smooth soft gradient, very pale blue at the top (#DDF7FF) and light blue at the bottom (#9FDDF6), with soft light from the top left. One large soft plastic ring in coral floats tilted in the top fifth, left of the center, and one large yellow ring in the bottom fifth, right of the center, both strongly out of focus. Around each a loose group of round air bubbles in different sizes. The whole middle of the picture, from one quarter of the height down to three quarters, is completely empty smooth water, because a title and cards are placed on it. Nothing touches or comes near the left and right edges. Everything is pale, low in contrast and slightly out of focus, like a quiet backdrop, never competing with text. Same glossy plastic, colors and light as the reference image. Polished clean 3D render. No text, no letters, no numbers, no logo, no brand, no characters.

Các bước xử lý:

1. Thu về 1152 × 2048.
2. Làm mịn phần nước trơn bằng Gaussian blur, sigma 24, rồi thêm nhiễu nửa mức màu, để nước không lốm đốm khi nén. Vòng và bọt nước giữ nguyên, qua một mặt nạ lấy những chỗ lệch hơn 7 mức so với bản đã làm mịn.
3. Lưu WebP, chất lượng 95.

**`mode_classic.webp`**: 3 ảnh, 1:1, 1K (1024 × 1024), chỉ khác nhau ở góc nhìn. Ảnh thứ hai (`e93f67d4e64550e481da7e3ce494b08b`) được chọn. Prompt:

> Square picture for a small button of a mobile game: a close view straight into the water tank of the toy in the reference image. Only water and objects fill the whole square to its edges: no device body, no window frame, no rim, no border, no buttons, no rounded corners. One single slim cream peg (#FFF8EC) with a round ball on top stands in the middle, and five flat rings are stacked on it one on top of the other, from the foot up to just under the ball, in strictly alternating colors: coral, yellow, coral, yellow, coral. The peg passes through the hole of every ring. Seen straight from the front, almost level, so that the rings make a neat tidy tower. The rings are chunky glossy plastic with a clear round hole, exactly the coral red (#FF5A5F) and sunny yellow (#FFC83D) of the reference, each with a darker shade on its lower right side so that neighbours stay apart. Behind them plain clear blue water, light at the top (#BFEFFF) and deeper blue at the bottom (#4FB8E8), smooth and uncluttered. Soft light from the top left with one bright soft highlight on each object. The subject is large and centered, fills most of the square, and has a bold simple silhouette that is still clear when the picture is shown at the size of a thumbnail. Polished 3D toy render, same materials and light as the reference image, bright and cheerful. No text, no letters, no numbers, no logo, no brand, no characters, not a copy of any existing product.

**`mode_relax.webp`** và **`mode_color.webp`**: mỗi hình 2 ảnh, 1:1, 1K, với ảnh Cổ điển đã chọn làm ảnh tham chiếu thứ hai. Được chọn: Thư giãn `f4673f783a5d567492777d3632fb0442`, Xếp màu `6133554785125c03b9ab12003845349a`. Prompt chung:

> Square picture for a small button of a mobile game, the next one of a set. The second reference image is the first picture of the set: use exactly the same water background, plastic, ring thickness, peg, colors, light and camera height. The first reference image shows the whole toy. Only water and objects fill the whole square to its edges: no device body, no window frame, no rim, no border, no buttons, no rounded corners. <vật thể> Plain clear blue water behind, light at the top (#BFEFFF) and deeper blue at the bottom (#4FB8E8), smooth and uncluttered. Soft light from the top left with one bright soft highlight on each object. The subject is very large, centered, reaches close to the edges of the square, and has a bold simple silhouette that is still clear when the picture is shown at the size of a thumbnail. Polished 3D toy render, bright and cheerful. No text, no letters, no numbers, no logo, no brand, no characters, not a copy of any existing product.

Vật thể của Thư giãn:

> One single sunny yellow (#FFC83D) plastic ring drifts weightless in the middle of the water, tilted toward the viewer so that its round hole is wide open. It touches nothing and casts no shadow. Five clear round air bubbles of different sizes, large enough to see, rise calmly around it. No peg, no other ring, no floor.

Vật thể của Xếp màu:

> Two identical slim cream pegs with a round ball on top stand side by side, close together. On the left peg four coral red (#FF5A5F) rings are stacked, only coral ones. On the right peg four sunny yellow (#FFC83D) rings are stacked, only yellow ones. The rings of a peg rest directly on each other with no gaps, from the foot of the peg up, and both stacks have the same height. The two stacks do not touch. No bubbles.

Hình Xếp màu đó có cọc màu kem, trong khi ở chế độ này game vẽ mỗi cọc theo màu nhóm của nó. Bản vào app (`f8edcb8d98225a809eee0a28700552a2`) sửa từ chính hình đó, với prompt:

> Edit the image. Change only the color of the two pegs. The left peg, its round ball and its stem, becomes glossy coral red plastic (#FF5A5F), the same material as the rings on it. The right peg, its round ball and its stem, becomes glossy sunny yellow plastic (#FFC83D), the same material as the rings on it. Each peg keeps its shape, its soft highlight at the top left and a darker shade on its right side, and stays clearly apart from the ring around it. Keep everything else of the image exactly the same: the rings, their number and places, the water, the shadow, the light and the framing. No text, no logo, no brand.

Các bước xử lý của ba hình: cắt một ô vuông 860 × 860 quanh vật thể, từ điểm (81, 129) ở Cổ điển và Xếp màu, từ điểm (82, 88) ở Thư giãn; thu về 224 × 224; lưu WebP, chất lượng 95.

### Biểu tượng app (22/12/2026)

Project `ring_toy`, canvas `app_icon` của Asset House. Tổng cộng 4 ảnh, 1:1, 2K (2048 × 2048), nền trong suốt, chỉ khác nhau ở câu tả tư thế của vòng. Ảnh tham chiếu là ảnh concept cuối cùng của vỏ máy. Ảnh đầu tiên (`b3e78b93cfa95ab9a82b5095bbcc96be`) được chọn. Prompt:

> The app icon object of a mobile game, cut out on a fully transparent background. Exactly two objects and nothing else: one short cream plastic peg (#FFF8EC) and one coral red plastic ring (#FF5A5F), made of the same glossy candy plastic as the pegs and rings of the toy in the reference image; use the reference only for the material, the colors and the light. The peg is short and sturdy, thicker than in the reference: a smooth round ball on top, a straight thick stem, and a low round foot. The ring hangs around the upper half of the stem, tilted about 15 degrees so that its right side is higher, caught in the moment it drops onto the peg, seen from slightly above so that its round hole shows as an open ellipse. The peg clearly passes through the hole of the ring: the ball and the upper stem stand out above the ring, the front of the ring covers the stem, and the lower stem and the foot are visible below it. The ring is very chunky, like a fat donut, a little less than three times as wide as the ball of the peg. Together the two objects are compact, about as wide as they are tall, so that they fill a circle. Bold simple silhouette that is still clear at the size of a thumbnail. Soft light from the top left with one bright soft highlight on each object, and a clearly darker coral shade (#B3262D) along the lower right side of the ring. Whole object visible and centered, with an even empty margin around it, nothing cut off. No water, no bubbles, no tank, no device, no floor, no shadow on the ground, no glow, no outline stroke, no background shape. No text, no letters, no numbers, no logo, no brand, no characters, not a copy of any existing product. Polished clean 3D toy render, bright and cheerful.

Các bước xử lý, ở cỡ 1536 × 1536 cho lớp 108 dp:

1. Bỏ các điểm ảnh lẻ ngoài vật thể. Thu vật thể cho vòng tròn nhỏ nhất bao quanh nó có bán kính 31 dp, đặt vào giữa lớp trước.
2. Thêm bóng `teal.900`, đậm 95%, lệch 0,5 dp sang phải và 0,8 dp xuống dưới, Gaussian blur 1,1 dp, tắt hẳn ở bán kính 33 dp.
3. Dựng lớp nền không dùng ảnh: `teal.500`, phủ trắng từ 35% ở góc trên bên trái về 0% ở quá nửa đường chéo, và pha tới 45% `teal.700` về góc dưới bên phải.
4. Thu hai lớp về 108, 162, 216, 324 và 432 điểm ảnh, rồi xóa phần bóng lem ra ngoài bán kính 33 dp do thu nhỏ.
5. `docs/store/icon_1024.png` là hai lớp ghép lại, cắt lấy 72 dp ở giữa. `ic_launcher.png` là ảnh đó trong ô vuông 44 dp bo góc, trên khung 48 dp trong suốt.

Lớp đơn sắc `ic_launcher_monochrome.xml` vẽ tay bằng vector theo hình đó.

## Âm thanh (`assets/audio/`)

Lấy từ Freesound ngày 2026-12-20, riêng âm của `win.wav` và `chime.wav` ngày 2026-12-22. Mọi âm nguồn đều là CC0 1.0 (tuyên bố trao vào phạm vi công cộng, https://creativecommons.org/publicdomain/zero/1.0/): giấy phép ghi trên trang của từng âm đã được kiểm tra vào ngày đó. CC0 không đòi ghi tên tác giả, nhưng nguồn vẫn được ghi ở đây.

Các tệp lấy từ bản nghe thử MP3 128 kbps mà Freesound phát không cần đăng nhập, không phải từ tệp gốc tác giả tải lên. Mỗi tệp được đổi sang WAV mono 44,1 kHz 16-bit, cắt đúng đoạn cần dùng, thêm fade và chuẩn hóa đỉnh về -1 dBFS (riêng `chime.wav` về -6 dBFS cho nhẹ hơn). Không có âm nào lấy từ Tile Toy.

| Tệp | Chất âm | Âm nguồn | Tác giả | Trang | Độ dài |
| --- | --- | --- | --- | --- | --- |
| `bup.wav` | “Bụp” | balloon movement sounds | Yuval | https://freesound.org/people/Yuval/sounds/210892/ | 100 ms |
| `tach.wav` | “Tách” | plastic like button | Potapooo | https://freesound.org/people/Potapooo/sounds/719706/ | 40 ms |
| `cach.wav` | “Cạch” | LEGO Double Click 3 | rioforce | https://freesound.org/people/rioforce/sounds/233656/ | 72 ms |
| `win.wav` | Nhạc thắng | Toy Glockenspiel | mooncubedesign | https://freesound.org/people/mooncubedesign/sounds/420501/ | 1,1 s |
| `chime.wav` | Tiếng chuông của Thư giãn | Small Bell #2 | steffcaffrey | https://freesound.org/people/steffcaffrey/sounds/452379/ | 1,2 s |

Các bước xử lý, theo từng tệp:

- `bup.wav`: cắt 85 ms bắt đầu ở giây 89,755 của bản nghe thử (dài 144,7 s). Hạ tông bằng cách đổi tốc độ mẫu ×0,85, nên đoạn dài ra thành 100 ms. Lọc thông thấp 1,4 kHz, fade in 4 ms, fade out 30 ms.
- `tach.wav`: cắt 40 ms bắt đầu ở giây 6,165 của bản nghe thử (dài 12,2 s), một tiếng gõ đứng riêng. Tiếng gõ gốc chỉ kéo dài khoảng 6 ms và nằm ở 2 đến 8 kHz, quá mỏng nên gần như không nghe thấy trên loa điện thoại. Vì vậy mỗi tiếng gõ được trộn thêm một phần thân tổng hợp cho Ring Toy: hai sóng sin tắt dần (1,1 kHz, tắt trong khoảng 8 ms; 2,3 kHz, tắt trong khoảng 5 ms), rồi qua `tanh` để nén mềm và chuẩn hóa lại. Fade out 12 ms.
- `cach.wav`: bản nghe thử dài 154 ms có hai tiếng click cách nhau khoảng 70 ms. Chỉ giữ tiếng click thứ hai: cắt 80 ms từ giây 0,082, fade in 1 ms, fade out 20 ms. Tệp thật dài 72 ms vì bản nghe thử hết ở đó.
- `win.wav`: bản nghe thử dài 32 s là âm giai đô trưởng, mỗi nốt cách nhau 4 s. Lấy ba nốt đô (giây 0), mi (giây 8) và sol (giây 16), không chỉnh tông, cắt lần lượt 1,1 s, 0,85 s và 0,6 s, cho vào cách nhau 250 ms rồi trộn. Fade out 250 ms từ giây 0,85.
- `chime.wav`: giữ 1,2 s đầu của bản nghe thử (dài 1,9 s), fade out 400 ms từ giây 0,8.

## Font (`assets/fonts/`)

Nunito, giấy phép SIL Open Font License 1.1, lấy từ kho https://github.com/googlefonts/nunito (commit `8c6a9bb`) ngày 2026-12-21. `Nunito.ttf` là tệp `fonts/variable/Nunito[wght].ttf` của kho, chỉ đổi tên, không sửa nội dung. `OFL.txt` là tệp giấy phép của kho, đặt cạnh font và được đóng vào app như một asset. Bản quyền: The Nunito Project Authors.

Giấy phép OFL đòi bản giấy phép đi kèm font trong app; khi có màn hình giới thiệu hoặc giấy phép, hiển thị `OFL.txt` ở đó.
