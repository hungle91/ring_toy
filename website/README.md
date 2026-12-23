# Ring Toy: trang giới thiệu

Web tĩnh cho `https://ringtoy.xocami.com`: trang chủ, chính sách riêng tư (`/privacy/`) và điều khoản sử dụng (`/terms/`). HTML, CSS và JS thuần, không framework, không cài gói nào. Trang không có cookie, thống kê hay tài nguyên từ bên thứ ba; chính sách riêng tư dựa vào điều này.

**Chưa được deploy.** Hai văn bản legal chỉ công khai sau khi đã đối chiếu với code của mốc 3; xem [docs/06-release.md](../docs/06-release.md).

Các lệnh dưới đây chạy ở gốc repo.

## Chạy thử

```powershell
python -m http.server 8765 --directory website
```

Mở `http://localhost:8765/`. Phải qua server: trang dùng đường dẫn tính từ gốc domain, nên mở file trực tiếp sẽ không chạy.

## Build

```powershell
node website/tools/build.mjs
```

Chạy lại sau mỗi lần sửa `src/`, `content/`, `assets/js/config.js` hoặc `docs/legal/`, rồi commit cả file sinh ra. Script sinh `index.html`, `privacy/`, `terms/`, `legal/`, `sitemap.xml` và `robots.txt`; không sửa tay các file này. Nó báo lỗi và dừng khi:

- các file `content/*.json` lệch bộ key, có chuỗi rỗng, hoặc có key không trang nào dùng;
- văn bản legal trên web khác bản trong `docs/legal/`, dù chỉ một chữ, hoặc dùng cú pháp Markdown mà script chưa biết.

## Cấu trúc

| Đường dẫn | Nội dung |
| --- | --- |
| `assets/css/tokens.css` | Token của [docs/04-design-system.md](../docs/04-design-system.md) và một khối token riêng cho web. Nơi duy nhất có giá trị thô |
| `assets/css/styles.css` | Bố cục và component |
| `assets/js/config.js` | Địa chỉ trang, link store, danh sách ngôn ngữ. Chỉ `build.mjs` đọc file này |
| `assets/js/app.js` | Chọn ngôn ngữ và menu mobile |
| `content/<locale>.json` | Toàn bộ chữ của trang |
| `src/` | Template, và nguồn của ảnh chia sẻ |
| `store-screen/<locale>/` | Ảnh chụp màn hình gốc |
| `tools/` | Hai script |

## Ngôn ngữ

Chọn bằng tham số URL: `?language=vi`. Cũng nhận `lang=`, `locale=` và mã có vùng như `vi-VN`. Không có tham số hoặc giá trị lạ thì hiện tiếng Anh. App mở hai trang legal kèm `?language=<locale>`.

Thêm một ngôn ngữ:

1. Thêm một dòng vào `languages` trong `assets/js/config.js`.
2. Thêm `content/<locale>.json`, cùng bộ key với `en.json`.
3. Nếu có bản dịch: thêm `docs/legal/privacy-policy/<locale>.md` và `docs/legal/terms-of-use/<locale>.md`. Không có thì trang legal hiện bản tiếng Anh.
4. Nếu có ảnh: thêm `store-screen/<locale>/01.png` đến `05.png` rồi chạy `screens.mjs`. Không có thì trang dùng ảnh tiếng Anh.
5. Chạy lại build.

Font hiện có chữ Latin, gồm đủ tiếng Việt. Ngôn ngữ dùng chữ khác (Kirin, Nhật, Ả Rập...) cần tạo lại font hoặc chấp nhận font hệ thống; bố cục phải sang trái chưa làm.

## Thay chữ, link và ảnh

- **Chữ:** sửa `content/*.json`, rồi build. Tên chế độ và mục cài đặt phải khớp `lib/l10n/app_*.arb`; câu nói về dữ liệu, quảng cáo và mua hàng phải khớp `docs/legal/`.
- **Link store:** điền `androidUrl`, `iosUrl` trong `config.js`, rồi build. Khi trống, badge ghi “Coming soon” / “Sắp ra mắt” và không bấm được. Badge là nút chữ, chưa dùng logo chính thức. Lúc phát hành cũng sửa các câu nói game chưa ra: `metaDesc`, `a7`, `ctaSub`.
- **Ảnh màn hình:** thay file trong `store-screen/<locale>/`, rồi chạy `node website/tools/screens.mjs` (cần ImageMagick). Ảnh hiện tại chụp từ app thật, 1280 × 2856; ảnh mới giữ cùng tỉ lệ. Thứ tự: Cổ điển đang bơm, vài vòng đã vào cọc, màn hình chính, Thư giãn, Xếp màu.
- **Ảnh chia sẻ** `assets/img/og-image.png`: mở `http://localhost:8765/src/og-image.html` và chụp ở đúng 1200 × 630.
- **Icon:** các cỡ trong `assets/img/` thu nhỏ từ `docs/store/icon_1024.png`; ba hình chế độ chép từ `assets/images/`.
- **Font:** `assets/fonts/nunito.woff2` tạo từ `assets/fonts/Nunito.ttf` của app, độ đậm 600 đến 800:

  ```powershell
  python -m fontTools.subset assets/fonts/Nunito.ttf --unicodes="U+0020-024F,U+0300-036F,U+1E00-1EFF,U+2000-206F,U+20AB,U+20AC,U+2122,U+2190-2193,U+2212,U+2713" --output-file=build/n1.ttf
  python -m fontTools.varLib.instancer build/n1.ttf wght=600:800 -o build/n2.ttf
  python -m fontTools.ttLib.woff2 compress -o website/assets/fonts/nunito.woff2 build/n2.ttf
  ```

## Deploy lên Cloudflare Pages

Chỉ làm khi mốc 3 đã ký duyệt và hai văn bản đã đối chiếu với code.

1. Tạo dự án Pages từ repo này: build command để trống, build output directory là `website`.
2. Gắn domain `ringtoy.xocami.com`.
3. Không bật Web Analytics, Zaraz hay công cụ chèn script nào của Cloudflare: chính sách riêng tư nói trang không có thống kê.
4. Mở `/`, `/privacy/?language=vi` và `/terms/?language=vi` để kiểm tra.
