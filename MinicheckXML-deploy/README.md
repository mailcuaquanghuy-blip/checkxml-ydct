# MinicheckXML — Repo Phát Hành & Máy Chủ Cập Nhật (v1.9.0)

Kho lưu trữ này chứa gói phát hành chuẩn cho ứng dụng **MinicheckXML v1.9.0** (.NET Framework 4.8, Windows), bộ quy tắc **rulepack v48**, các tệp manifest JSON cho cơ chế kiểm tra cập nhật tự động (`latest-app.json`, `latest-rulepack.json`) và trang cổng tải về (`index.html`) sẵn sàng triển khai lên **GitHub Pages**.

## 1. Cấu trúc thư mục

```text
MinicheckXML-deploy/
├── .github/workflows/deploy-pages.yml  # Tự động kiểm tra SHA-256, điền URL thật và deploy GitHub Pages
├── .nojekyll                           # Giữ nguyên file tĩnh trên GitHub Pages
├── index.html                          # Trang cổng tải xuống & sao chép endpoint auto-update
├── latest-app.json                     # Manifest kiểm tra cập nhật ứng dụng (version, url, sha256, ...)
├── latest-rulepack.json                # Manifest kiểm tra cập nhật quy tắc (version, url, sha256, ...)
├── releases/
│   ├── MinicheckXML-v1.9.0.zip         # Gói ứng dụng hoàn chỉnh (14.90 MB — giải nén và chạy ngay)
│   └── SHA256SUMS.txt                  # Mã băm SHA-256 xác thực toàn vẹn tệp
├── rules/
│   ├── dev-public.key                  # Khóa công khai xác thực chữ ký rulepack
│   ├── rulepack-active.txt             # Phiên bản quy tắc đang hoạt động (v48)
│   └── history/
│       └── rulepack-v48.bin            # Tệp quy tắc v48 đã ký số (136 KB)
└── scripts/
    ├── package-release.ps1             # Script đóng gói tự động khi có phiên bản mới
    └── set-base-url.ps1                # Script thay đổi Base URL thủ công (nếu không dùng GitHub Actions)
```

---

## 2. Cách đưa lên GitHub và Deploy lên GitHub Pages

### Bước 1: Tạo Repository mới trên GitHub
1. Truy cập [github.com/new](https://github.com/new).
2. Đặt tên repo (ví dụ: `minicheckxml-updates` hoặc `MinicheckXML`), chọn **Public** (để GitHub Pages miễn phí và app truy cập được không cần token), không tick tạo sẵn README.

### Bước 2: Đẩy toàn bộ thư mục `MinicheckXML-deploy` lên GitHub

**Cách A — Dùng Git CLI (khuyến nghị):**
*(Nếu máy chưa cài Git, tải tại https://git-scm.com/downloads)*

```powershell
cd "D:\Deploy app\MinicheckXML-deploy"
git init -b main
git add .
git commit -m "Release MinicheckXML v1.9.0 and rulepack v48"
git remote add origin https://github.com/<GITHUB_USERNAME>/<REPO_NAME>.git
git push -u origin main
```

**Cách B — Dùng GitHub Desktop hoặc tải lên trực tiếp:**
- Dùng **GitHub Desktop**: chọn **File → Add Local Repository** trỏ tới `D:\Deploy app\MinicheckXML-deploy` → **Publish repository**.
- Lưu ý: Tệp `releases/MinicheckXML-v1.9.0.zip` chỉ nặng **14.90 MB** (dưới ngưỡng 25 MB của web upload và xa giới hạn 100 MB của GitHub), nên có thể push trực tiếp bình thường không cần Git LFS.

### Bước 3: Bật GitHub Pages (Deploy tự động)
1. Vào repo trên GitHub → chọn **Settings → Pages**.
2. Ở mục **Build and deployment → Source**, chọn **GitHub Actions**.
3. Vào tab **Actions** → chọn workflow **Deploy MinicheckXML Update Portal & Releases to GitHub Pages** → nhấn **Run workflow** (hoặc nó sẽ tự chạy ở lần push tiếp theo lên nhánh `main`).
4. Sau ~30 giây, trang web của bạn sẽ hoạt động tại:
   ```text
   https://<GITHUB_USERNAME>.github.io/<REPO_NAME>/
   ```

> **Điểm tiện lợi của GitHub Actions trong repo này:**
> Khi deploy, workflow tự động lấy đúng URL thật của GitHub Pages (`https://<GITHUB_USERNAME>.github.io/<REPO_NAME>`) để điền vào `latest-app.json` và `latest-rulepack.json`, đồng thời tự kiểm tra lại SHA-256 của cả file `.zip` và `.bin` trước khi xuất bản.

*(Nếu bạn chọn deploy trực tiếp từ nhánh `main / (root)` mà không dùng GitHub Actions, hãy chạy trước lệnh sau trên máy rồi commit & push:)*
```powershell
.\scripts\set-base-url.ps1 -BaseUrl "https://<GITHUB_USERNAME>.github.io/<REPO_NAME>"
```

---

## 3. Cấu hình Auto-Update cho ứng dụng MinicheckXML

Sau khi deploy thành công, hai endpoint JSON phục vụ nút **Kiểm tra cập nhật** trong ứng dụng sẽ có địa chỉ:

- **Ứng dụng (`UrlLatestAppJson`):**
  `https://<GITHUB_USERNAME>.github.io/<REPO_NAME>/latest-app.json`
- **Bộ quy tắc (`UrlLatestRulePackJson`):**
  `https://<GITHUB_USERNAME>.github.io/<REPO_NAME>/latest-rulepack.json`

### Lưu ý kỹ thuật quan trọng về bản biên dịch v1.9.0
Trong tệp `MinicheckXML.exe` (v1.9.0) hiện tại, hai hằng số biên dịch `UrlLatestAppJson` và `UrlLatestRulePackJson` trong `XmlCheck.App.MainForm` đang mang giá trị rỗng (`""`). Do đó:
1. Ở bản **v1.9.0 hiện tại**, khi bấm nút kiểm tra trực tuyến trong app, app sẽ báo *"Chưa cấu hình nơi kiểm tra..."*. Tuy nhiên, người dùng vẫn tải trực tiếp bản mới hoặc `rulepack-v48.bin` từ trang web GitHub Pages, sau đó nạp quy tắc tại mục **Cài đặt → Chọn file từ máy...**.
2. Khi bạn biên dịch lại mã nguồn cho phiên bản tiếp theo (ví dụ **v1.9.1**), hãy gán 2 URL GitHub Pages ở trên vào `UrlLatestAppJson` và `UrlLatestRulePackJson` trong `MainForm` — từ bản đó trở đi, nút kiểm tra cập nhật ứng dụng và bộ quy tắc trực tuyến trong app sẽ hoạt động hoàn toàn tự động.

---

## 4. Quy trình phát hành phiên bản mới (v1.9.1, rulepack v49, ...)

Mỗi khi có thư mục build mới (ví dụ `D:\Deploy app\MinicheckXML-v1.9.1`), chỉ cần chạy 1 lệnh PowerShell trong thư mục `MinicheckXML-deploy`:

```powershell
.\scripts\package-release.ps1 `
  -SourceDir "D:\Deploy app\MinicheckXML-v1.9.1" `
  -BaseUrl "https://<GITHUB_USERNAME>.github.io/<REPO_NAME>" `
  -AppNotes "Cập nhật URL tự động kiểm tra phiên bản và tối ưu hiệu năng."
```

Script sẽ tự động:
1. Nén gói `releases/MinicheckXML-vX.Y.Z.zip`.
2. Cập nhật `rules/history/rulepack-vXX.bin`, `rules/rulepack-active.txt`, `rules/dev-public.key`.
3. Tính lại SHA-256 và cập nhật `releases/SHA256SUMS.txt`, `latest-app.json`, `latest-rulepack.json`.

Sau đó bạn chỉ cần `git add . && git commit -m "Release v1.9.1" && git push` là GitHub Pages sẽ tự động cập nhật trong ~30 giây.
