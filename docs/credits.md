# Ghi nguồn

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
