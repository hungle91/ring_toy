---
status: accepted
---

# Dùng Flutter + Flame + Forge2D thay vì Unity

Ring Toy được viết bằng Flutter, với Flame làm game engine và Forge2D làm vật lý 2D. Cảm giác chơi phụ thuộc vào nghiêng máy và rung, hai thứ chỉ thử được trên điện thoại thật, nên công cụ chỉnh trực quan trong Editor của Unity mất phần lớn giá trị; một bảng chỉnh thông số chạy ngay trong app thì dùng được ở mọi nơi. Forge2D đủ cho khoảng 12 đến 30 vật thể, toàn bộ dự án là code nên agent làm việc được trọn vẹn, và Xocami đã có sẵn quy trình build và phát hành Flutter.

## Considered Options

- **Unity**: vật lý mạnh hơn mức cần, app nặng hơn, nhiều thao tác phải làm trong Editor, và phải dựng lại quy trình build và phát hành.

## Consequences

- Không có Editor để xem cảnh; mọi thông số vật lý phải chỉnh được qua bảng chỉnh thông số trong app.
- Đổi engine sau này nghĩa là viết lại toàn bộ phần game và `docs/03-system-design.md`.
