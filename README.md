# BÁO CÁO & HƯỚNG DẪN BÀI TẬP LỚN: PHÁT TRIỂN ỨNG DỤNG NỀN WEB (WINDOWS + DOCKER + MULTI-DOMAIN + NODE-RED API)

> **Trang 1 — Thông tin cá nhân (Dùng cho cả bản GitHub README.md & bản in PDF bìa xanh)**
> - **Họ và tên sinh viên:** Chu Trọng Tấn
> - **Mã sinh viên:** `K235480106063`
> - **Lớp:** `K59KMT.K01`
> - **Khoa:** Điện tử, Trường Đại học Kỹ thuật Công nghiệp (TNUT)
> - **Tên học phần:** Phát triển ứng dụng nền Web
> - **Thư mục dự án:** `BTL_Web_ChuTrongTan_K235480106063`
> - **Website 1 (Chính - API & Bảo mật):** [https://remuk235480106063.id.vn](https://remuk235480106063.id.vn)
> - **Website 2 (Subdomain độc lập):** [https://site2.remuk235480106063.id.vn](https://site2.remuk235480106063.id.vn)

---
## MỤC LỤC
1. [BÀI TẬP 1: Xây dựng hạ tầng máy chủ & Đa tên miền trên Windows](#phan-1-bai-tap-1)
   - 1.1. Thiết lập môi trường ảo hóa Linux trên Windows (WSL 2 Ubuntu / Hyper-V / VirtualBox / VMware)
   - 1.2. Cài đặt Docker Desktop & Docker Compose trên Windows
   - 1.3. Triển khai 5 Microservices với `docker-compose.yml`
   - 1.4. Cấu hình Nginx Virtual Hosts cho 02 website (hiển thị định danh sinh viên trên cả 2 site)
   - 1.5. Kết nối tên miền thực tế qua Cloudflare Tunnel
   - 1.6. Tổng kết và bài học kinh nghiệm (Bài tập 1)
2. [BÀI TẬP 2: Xây dựng & Tích hợp Backend API Node-RED + MariaDB + Frontend](#phan-2-bai-tap-2)
   - 2.1. Khởi tạo cơ sở dữ liệu MariaDB & quản trị phpMyAdmin
   - 2.2. Bảo mật Node-RED Editor (`adminAuth` bcrypt) & cài đặt `node-red-node-mysql`
   - 2.3. Thiết kế RESTful API (`POST /api/login`, `GET /api/remu`) chuẩn JSON `{"ok":1,"msg":"thành công","dssv":[...]}`
   - 2.4. Định tuyến API qua Nginx Reverse Proxy (chống CORS & Mixed Content)
   - 2.5. Tích hợp Frontend HTML/JS (`fetch`, `localStorage`, kiểm thử F5 & Tab Ẩn danh)
   - 2.6. Tổng kết và bài học kinh nghiệm (Bài tập 2)
3. [QUY CHUẨN CHỤP ẢNH, ĐÓNG GÓI GITHUB & IN BẢN CỨNG BÌA XANH](#phan-3-dong-goi)

---
<a name="phan-1-bai-tap-1"></a>
## I. BÀI TẬP 1: XÂY DỰNG HẠ TẦNG MÁY CHỦ VÀ TRIỂN KHAI ĐA TÊN MIỀN (MULTI-DOMAIN HOSTING)

### 1.1. Thiết lập môi trường ảo hóa Linux OS trên Windows
Trên hệ điều hành **Windows 10/11**, ta có thể lựa chọn một trong 4 nền tảng ảo hóa Linux: **WSL 2, Hyper-V, VirtualBox hoặc VMware Workstation**. Báo cáo này sẽ sử dụng WSL 2.

#### Cách cài đặt nhanh WSL 2 (Ubuntu) trên Windows:
Mở **Windows PowerShell** hoặc **Terminal (Run as Administrator)** và chạy:
```powershell
# Kiểm tra và cài đặt WSL 2 kèm Ubuntu mặc định
wsl --install -d Ubuntu

# Kiểm tra phiên bản WSL
wsl -l -v
```
![01](images/01_wsl_docker.png)
*(Sau khi cài xong, khởi động lại máy nếu được yêu cầu, mở ứng dụng **Ubuntu** trong Start Menu và tạo username/password Linux).*

---
### 1.2. Cài đặt Docker & Docker Compose trên Windows
1. Tải và cài đặt **Docker Desktop for Windows** từ trang chủ Docker.
2. Mở **Docker Desktop -> Settings -> General**, tích chọn **Use the WSL 2 based engine**.
3. Vào **Settings -> Resources -> WSL Integration**, bật công tắc cho bản phân phối **Ubuntu**.
4. Mở terminal **Ubuntu (WSL 2)** để kiểm tra Docker & Docker Compose hoạt động:
```bash
docker --version
docker compose version
```
![02](images/02_docker_version.png)
---
### 1.3. Tạo cấu trúc thư mục dự án mang tên & MSV sinh viên
Theo quy chuẩn định danh, thư mục gốc phải chứa **Họ và tên / Mã sinh viên**:
```bash
mkdir -p ~/BTL_Web_ChuTrongTan_K235480106063/{nginx,nodered/data,mariadb,html/site1,html/site2,cloudflared,images}
cd ~/BTL_Web_ChuTrongTan_K235480106063
```

Cây thư mục chuẩn:
```text
BTL_Web_ChuTrongTan_K235480106063/
├── docker-compose.yml
├── .env                         # Lưu CLOUDFLARE_TUNNEL_TOKEN (gitignore khi push GitHub)
├── README.md                    # Báo cáo đầy đủ kèm ảnh minh chứng trong images/
├── images/                      # Chứa ảnh chụp toàn màn hình (không cắt ghép)
├── nginx/
│   └── nginx.conf               # 2 Virtual Hosts + Reverse Proxy /api/
├── nodered/
│   └── data/
│       ├── settings.js          # Bảo mật adminAuth bcrypt
│       └── flows.json           # Flow API /api/login & /api/remu
├── mariadb/
│   └── init.sql                 # Khởi tạo DB Remu2005, bảng users & dssv
├── html/
│   ├── site1/index.html         # Web 1 (có thông tin SV + Đăng nhập + API)
│   └── site2/index.html         # Web 2 (có thông tin SV + Subdomain TNUT)
└── cloudflared/
    └── config.yml
```

---
### 1.4. Triển khai 5 dịch vụ với `docker-compose.yml`
```dockerfile
services:
  nginx:
    image: nginx:alpine
    container_name: remu_nginx
    restart: always
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./html:/usr/share/nginx/html:ro
    depends_on:
      - nodered
    networks:
      - remu_net
        
  nodered:
    image: nodered/node-red:latest
    container_name: remu_nodered
    restart: always
    ports:
      - "1880:1880"
    environment:
      - TZ=Asia/Ho_Chi_Minh
    volumes:
      - ./nodered/data:/data
    depends_on:
      - mariadb
    networks:
      - remu_net
        
  mariadb:
    image: mariadb:10.11
    container_name: remu_mariadb
    restart: always
    environment:
      MYSQL_ROOT_PASSWORD: "05012005"
      MYSQL_DATABASE: "Remu2005"
      MYSQL_USER: "remuchan25"
      MYSQL_PASSWORD: "05012005"
    ports:
      - "3306:3306"
    volumes:
      - mariadb_data:/var/lib/mysql
      - ./mariadb/init.sql:/docker-entrypoint-initdb.d/init.sql:ro
    networks:
      - remu_net

  phpmyadmin:
    image: phpmyadmin/phpmyadmin:latest
    container_name: remu_phpmyadmin
    restart: always
    ports:
      - "8080:80"
    environment:
      PMA_HOST: mariadb
      PMA_PORT: 3306
    depends_on:
      - mariadb
    networks:
      - remu_net

  cloudflared:
    image: cloudflare/cloudflared:latest
    container_name: remu_cloudflared
    restart: always
    command: tunnel run
    environment:
      - TUNNEL_TOKEN=${CLOUDFLARE_TUNNEL_TOKEN}
    networks:
      - remu_net

networks:
  remu_net:
    driver: bridge

volumes:
  mariadb_data:
```

Khởi chạy đồng thời 5 container: `remu_nginx`, `remu_nodered`, `remu_mariadb`, `remu_phpmyadmin`, `remu_cloudflared` trên mạng `remu_net`.
![03](images/03_docker_container.png)
---
### 1.5. Cấu hình Nginx Virtual Hosts (02 Website - 02 Tên miền) & Cloudflare Tunnel
1. Trong `nginx/nginx.conf`:
   - `server_name remuk235480106063.id.vn localhost;` -> `./html/site1`
   - `server_name site2.remuk235480106063.id.vn;` -> `./html/site2`
```nginx
events {
    worker_connections 1024;
}

http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;
    sendfile        on;
    keepalive_timeout 65;
    server {
        listen 80;
        server_name remuk235480106063.id.vn localhost;
        location / {
            root /usr/share/nginx/html/site1;
            index index.html;
            try_files $uri $uri/ /index.html;
        }
        location /api/ {
            proxy_pass http://nodered:1880;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection 'upgrade';
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            add_header 'Access-Control-Allow-Origin' '*' always;
            add_header 'Access-Control-Allow-Methods' 'GET, POST, OPTIONS' always;
            add_header 'Access-Control-Allow-Headers' 'Content-Type, Authorization' always;
            if ($request_method = 'OPTIONS') { return 204; }
        }
    }
    server {
        listen 80;
        server_name site2.remuk235480106063.id.vn;
        location / {
            root /usr/share/nginx/html/site2;
            index index.html;
            try_files $uri $uri/ /index.html;
        }
        location /api/ {
            proxy_pass http://nodered:1880;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection 'upgrade';
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            add_header 'Access-Control-Allow-Origin' '*' always;
            add_header 'Access-Control-Allow-Methods' 'GET, POST, OPTIONS' always;
            add_header 'Access-Control-Allow-Headers' 'Content-Type, Authorization' always;
            if ($request_method = 'OPTIONS') { return 204; }
        }
    }
}
```
*Code nginx*
- **Cả 2 website** đều hiển thị đầy đủ: **Họ và tên (Chu Trọng Tấn / Remu), MSV (K235480106063), Lớp (59KMT), Tên học phần (Phát triển ứng dụng nền Web)**.
![04](images/04_site1.png)
![05](images/05_site2.png)
2. Trên **Cloudflare Zero Trust -> Networks -> Tunnels**:
   - Tạo 2 **Public Hostname** trỏ tới `http://nginx:80` (dùng tên service Docker `nginx`, không dùng `localhost`).
![06](images/06_create_public_hostname.png)
   - Tại DNS Cloudflare, trỏ 2 bản ghi `CNAME` (`@` và `site2`) với trạng thái **Proxied** về `<tunnel-uuid>.cfargotunnel.com`.
![07](images/07_dns_records.png)
---
### 1.6. Tổng kết và bài học kinh nghiệm (Bài tập 1)
- **Lỗi Docker mount nhầm file thành thư mục:** Khi mount `./nodered/settings.js:/data/settings.js` lúc file chưa tồn tại trên Windows/WSL2, Docker tự tạo thư mục rỗng gây crash Node-RED (`Cannot find module '/data/settings.js'`). *Bài học:* Tạo sẵn file trước khi `up` hoặc mount cả thư mục `./nodered/data:/data`.
- **Lỗi Nginx `host not found in upstream "nodered"`:** Do container `remu_nodered` đang lỗi restart loop nên Docker DNS chưa phân giải được tên `nodered`. *Bài học:* Kiểm tra trạng thái toàn bộ container bằng `docker ps` và `docker logs` trước khi reload Nginx.
- **Lỗi Cloudflare Tunnel `ERR_TIMED_OUT` / sai đích:** Trong Docker bridge network, `cloudflared` phải trỏ về `http://nginx:80` thay vì `http://localhost:80`, đồng thời đảm bảo Nameserver tại nhà đăng ký tên miền (Mắt Bão) đã trỏ về Cloudflare.

---
<a name="phan-2-bai-tap-2"></a>
## II. BÀI TẬP 2: XÂY DỰNG VÀ TÍCH HỢP DỊCH VỤ API (KẾ THỪA HẠ TẦNG BÀI TẬP 1)

### 2.1. Khởi tạo Cơ sở dữ liệu MariaDB & phpMyAdmin
- Truy cập `http://localhost:8080` để kiểm tra database `Remu2005` gồm bảng `users` (`remu25/05012005`, `admin/123456`, `tan25/23112013`) và bảng `dssv` (`Remu: 123`, `TrongTan: 456`, `Ram: 789`).
![08](images/08_mariadb_phpmyadmin.png)
- **Lưu ý YAML:** Giá trị `"05012005"` phải đặt trong dấu ngoặc kép, nếu không MariaDB sẽ nhận sai mật khẩu dẫn đến lỗi `Access denied (1045)`.

---
### 2.2. Bảo mật Node-RED & Cài đặt `node-red-node-mysql`
1. Cài đặt node MySQL vào thư mục `/data` của Node-RED:
```bash
docker exec -u 0 remu_nodered npm install --prefix /data node-red-node-mysql
docker restart remu_nodered
```
2. Tạo chuỗi hash bcrypt cho `adminAuth` trong `nodered/data/settings.js`:
```bash
docker exec remu_nodered node -e "console.log(require('bcryptjs').hashSync('05012005', 8))"
```

---
### 2.3. Xây dựng RESTful API trên Node-RED
- `POST /api/login`: Nhận JSON `{uid, pwd}`, chuyển chuỗi thành object (nếu cần), **xóa `msg.payload` trước khi đưa vào node `mysql`** để tránh treo request, kiểm tra bảng `users` và cấp session token `remu25_...`.
- `GET /api/remu` *(xây dựng theo mẫu `/api/rem25` của đề bài)*: Kiểm tra header `Authorization: Bearer <token>`. Nếu hợp lệ, truy vấn bảng `dssv` và trả về đúng cấu trúc JSON:
```json
{
  "ok": 1,
  "msg": "thành công",
  "dssv": [
    { "name": "Remu", "money": 123 },
    { "name": "TrongTan", "money": 456 },
    { "name": "Ram", "money": 789 }
  ]
}
```
Nếu chưa đăng nhập (thiếu token), trả về HTTP `401` với `{"ok":0,"msg":"Chưa đăng nhập! Không thể xem thông tin mật."}`.

---
### 2.4. Định tuyến API qua Nginx Reverse Proxy
Trong `nginx/nginx.conf`:
```nginx
location /api/ {
    proxy_pass http://nodered:1880;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```
- **Lưu ý quan trọng:** Không đặt dấu `/` ở cuối `proxy_pass http://nodered:1880;` nếu route trên Node-RED là `/api/login` và `/api/remu`. Frontend dùng đường dẫn tương đối `/api/login` và `/api/remu` cùng giao thức HTTPS qua Cloudflare nên không gặp lỗi **CORS** hay **Mixed Content**.
---
### 2.5. Tích hợp Frontend HTML + JS & Kiểm thử
- Sử dụng `fetch('/api/login')` và lưu `remu_auth_token` vào `localStorage`.
- Nhấn **F5 (Reload)**: Trang tự động đọc `localStorage` và gọi `/api/rem25 để duy trì đăng nhập.
- Mở **Cửa sổ Ẩn danh (Ctrl + Shift + N)**: `localStorage` trống -> bị chặn dữ liệu mật, buộc quay về màn hình đăng nhập.
![09](images/09_site2_incognito.png)
---

### 2.6. Tổng kết và bài học kinh nghiệm (Bài tập 2)
- **Lỗi 404 `Cannot POST /api/login` do dấu `/` trong `proxy_pass`:** Khi viết `proxy_pass http://nodered:1880/;`, Nginx tự cắt bỏ tiền tố `/api/` khiến Node-RED nhận `/login` thay vì `/api/login`. *Bài học:* Bỏ dấu `/` cuối (`proxy_pass http://nodered:1880;`) và kiểm tra khớp URL bằng `curl -i`.
- **Lỗi `Waiting for missing types: MySQLdatabase, mysql`:** Do thư viện `node-red-node-mysql` chưa được cài đúng vào `/data`. *Bài học:* Cài bằng `npm install --prefix /data node-red-node-mysql` và nhập lại thông tin user/password trong node cấu hình `MySQLdatabase` sau khi import `flows.json`.
- **Lỗi `node-red-node-mysql` bị treo (timeout) khi nhận `msg.payload` dạng mảng/chuỗi:** *Bài học:* Parse JSON an toàn, escape ký tự nháy đơn, gán `msg.topic` và bắt buộc gọi `delete msg.payload;` trước node `mysql`.

---

<a name="phan-3-dong-goi"></a>
## III. TEXT FILE CỦA HAI WEB

1. **Site 1**
```html
<!DOCTYPE html>

<html lang="vi">

<head>

  <meta charset="UTF-8" />

  <meta name="viewport" content="width=device-width, initial-scale=1.0" />

  <title>Website 1 — Hồ sơ sinh viên & Hạ tầng Multi-Domain</title>

  <style>

    :root {

      --bg: #f8fafc;

      --surface: #ffffff;

      --ink: #0f172a;

      --muted: #475569;

      --border: #e2e8f0;

      --accent: #1d4ed8;

    }

    * { box-sizing: border-box; margin: 0; padding: 0; }

    body {

      font-family: "Segoe UI", system-ui, -apple-system, sans-serif;

      background: var(--bg);

      color: var(--ink);

      line-height: 1.6;

      padding: 32px 16px;

    }

    .container { max-width: 960px; margin: 0 auto; }

    header {

      display: flex;

      justify-content: space-between;

      align-items: center;

      padding-bottom: 20px;

      border-bottom: 1px solid var(--border);

      margin-bottom: 32px;

      flex-wrap: wrap;

      gap: 12px;

    }

    .brand { font-size: 18px; font-weight: 700; letter-spacing: -0.02em; }

    .domain-note { font-size: 13px; color: var(--muted); font-family: monospace; }

    .hero {

      background: var(--surface);

      border: 1px solid var(--border);

      border-radius: 10px;

      padding: 32px;

      margin-bottom: 24px;

    }

    .hero h1 { font-size: 28px; line-height: 1.25; margin-bottom: 10px; }

    .hero p { color: var(--muted); max-width: 68ch; }

    .grid {

      display: grid;

      grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));

      gap: 20px;

      margin-bottom: 24px;

    }

    .card {

      background: var(--surface);

      border: 1px solid var(--border);

      border-radius: 10px;

      padding: 24px;

    }

    .card h2 { font-size: 17px; margin-bottom: 16px; color: var(--ink); }

    .info-table { width: 100%; border-collapse: collapse; }

    .info-table tr { border-bottom: 1px solid var(--border); }

    .info-table tr:last-child { border-bottom: none; }

    .info-table th {

      text-align: left;

      padding: 10px 8px 10px 0;

      font-size: 13px;

      font-weight: 600;

      color: var(--muted);

      width: 140px;

    }

    .info-table td { padding: 10px 0; font-size: 14px; font-weight: 600; }

    .service-list { list-style: none; }

    .service-list li {

      padding: 9px 0;

      border-bottom: 1px solid var(--border);

      display: flex;

      justify-content: space-between;

      font-size: 14px;

    }

    .service-list li:last-child { border-bottom: none; }

    .mono { font-family: ui-monospace, SFMono-Regular, monospace; font-size: 13px; color: var(--accent); }

    .cta-link {

      display: inline-block;

      margin-top: 16px;

      padding: 10px 18px;

      background: var(--accent);

      color: #ffffff;

      text-decoration: none;

      border-radius: 6px;

      font-size: 14px;

      font-weight: 600;

    }

    footer {

      text-align: center;

      font-size: 13px;

      color: var(--muted);

      padding-top: 20px;

      border-top: 1px solid var(--border);

    }

  </style>

</head>

<body>

  <div class="container">

    <header>

      <div class="brand">Bài tập lớn Lập trình Web — Website 1</div>

      <div class="domain-note">site1.remuk235480106063.id.vn</div>

    </header>

  

    <section class="hero">

      <h1>Triển khai hạ tầng máy chủ Docker &amp; Multi-Domain Hosting</h1>

      <p>

        Website số 01 được vận hành độc lập trên Nginx Virtual Host trong hệ thống container Docker Compose,

        định tuyến công khai qua Cloudflare Tunnel sử dụng giao thức HTTPS.

      </p>

      <a class="cta-link" href="https://site2.remuk235480106063.id.vn" target="_blank" rel="noopener noreferrer">

        Chuyển sang Website 2 (API Demo)

      </a>

    </section>

  

    <div class="grid">

      <section class="card">

        <h2>Thông tin sinh viên thực hiện</h2>

        <table class="info-table">

          <tr>

            <th>Họ và tên</th>

            <td>Chu Trọng Tấn</td>

          </tr>

          <tr>

            <th>Mã sinh viên</th>

            <td>K235480106063</td>

          </tr>

          <tr>

            <th>Lớp</th>

            <td>K59KMT.K01</td>

          </tr>

          <tr>

            <th>Tên học phần</th>

            <td>Phát triển ứng dụng trên nền web</td>

          </tr>

        </table>

      </section>

  

      <section class="card">

        <h2>Kiến trúc Microservices (Bài tập 1)</h2>

        <ul class="service-list">

          <li><span>Web Server &amp; Reverse Proxy</span><span class="mono">nginx:1.27</span></li>

          <li><span>Backend Flow API</span><span class="mono">nodered:latest</span></li>

          <li><span>Cơ sở dữ liệu</span><span class="mono">mariadb:11.4</span></li>

          <li><span>Quản trị CSDL Web</span><span class="mono">phpmyadmin:5.2</span></li>

          <li><span>Công khai tên miền HTTPS</span><span class="mono">cloudflared</span></li>

        </ul>

      </section>

    </div>

  

    <footer>

      Dự án BTL_ChuTrongTan_K235480106063 · Học kỳ 2026 - 2027 · Vận hành qua Nginx Virtual Host

    </footer>

  </div>

</body>

</html>
```
2. **Site 2**
```html
<!DOCTYPE html>

<html lang="vi">

<head>

  <meta charset="UTF-8" />

  <meta name="viewport" content="width=device-width, initial-scale=1.0" />

  <title>Bài tập lớn Lập trình Web — Website 2 (API Integration)</title>

  <style>

    * { box-sizing: border-box; font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif; }

    body { margin: 0; background: #f8fafc; color: #0f172a; }

    .container { max-width: 1050px; margin: 0 auto; padding: 28px 20px 60px; }

    .topbar { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #e2e8f0; padding-bottom: 14px; margin-bottom: 20px; gap: 12px; flex-wrap: wrap; }

    .title { font-size: 16px; font-weight: 700; }

    .meta { font-family: ui-monospace, monospace; font-size: 12px; color: #64748b; }

    .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 20px 24px; margin-bottom: 18px; }

    .info-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 16px; }

    .label { font-size: 12px; color: #64748b; margin-bottom: 4px; }

    .val { font-size: 14px; font-weight: 700; color: #0f172a; }

    .btn { background: #1d4ed8; color: #fff; border: none; border-radius: 8px; padding: 9px 16px; font-size: 13px; font-weight: 600; cursor: pointer; }

    .btn:hover { background: #1e40af; }

    .btn-outline { background: #fff; color: #0f172a; border: 1px solid #cbd5e1; border-radius: 8px; padding: 8px 14px; font-size: 13px; font-weight: 600; cursor: pointer; }

    .btn-danger { background: #dc2626; color: #fff; border: none; border-radius: 8px; padding: 7px 12px; font-size: 12px; font-weight: 600; cursor: pointer; }

    .input { border: 1px solid #cbd5e1; border-radius: 8px; padding: 9px 12px; font-size: 13px; outline: none; }

    .input:focus { border-color: #1d4ed8; }

    .kpi-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 12px; margin: 16px 0; }

    .kpi { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; padding: 12px 14px; }

    table { width: 100%; border-collapse: collapse; font-size: 13px; margin-top: 8px; }

    th, td { padding: 10px 8px; border-bottom: 1px solid #e2e8f0; text-align: left; }

    th { font-size: 12px; color: #475569; font-weight: 600; }

    .hidden { display: none; }

    .err { color: #b91c1c; background: #fef2f2; border: 1px solid #fecaca; padding: 10px 12px; border-radius: 8px; font-size: 13px; margin-top: 10px; }

    .badge { display: inline-block; padding: 2px 8px; border-radius: 999px; font-size: 11px; font-weight: 600; }

    .b-xs { background: #dcfce7; color: #166534; }

    .b-kha { background: #dbeafe; color: #1e40af; }

    .b-dat { background: #f1f5f9; color: #334155; }

    pre { background: #0f172a; color: #34d399; padding: 14px; border-radius: 8px; font-size: 12px; overflow-x: auto; margin-top: 12px; }

  </style>

</head>

<body>

  <div class="container">

    <div class="topbar">

      <div class="title">Bài tập lớn Lập trình Web — Website 2 (API Integration)</div>

      <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">

        <span class="meta">site2.remuk235480106063.id.vn · Reverse Proxy → /api/rem25</span>

        <span id="userBox" class="hidden" style="font-size:12px;">

          Xin chào, <strong id="userName"></strong>

          <button onclick="logout()" class="btn-danger" style="margin-left:8px;">Đăng xuất</button>

        </span>

      </div>

    </div>

  

    <!-- Thông tin định danh sinh viên (luôn hiển thị) -->

    <div class="card">

      <div class="info-grid">

        <div><div class="label">Họ và tên</div><div class="val">Chu Trọng Tấn</div></div>

        <div><div class="label">Mã sinh viên</div><div class="val">K235480106063</div></div>

        <div><div class="label">Lớp</div><div class="val">K59KMT.K01</div></div>

        <div><div class="label">Tên học phần</div><div class="val">Phát triển ứng dụng trên nền web</div></div>

      </div>

    </div>

  

    <!-- 1. MÀN HÌNH ĐĂNG NHẬP (Hiển thị khi chưa đăng nhập hoặc mở Ẩn danh) -->

    <div id="loginCard" class="card" style="max-width:440px; margin:24px auto;">

      <h2 style="margin:0 0 6px; font-size:18px;">Đăng nhập để xem dữ liệu bảo mật</h2>

      <p style="margin:0 0 16px; font-size:13px; color:#64748b;">

        Chưa đăng nhập hoặc mở bằng trình duyệt ẩn danh sẽ không xem được dữ liệu từ API <code>/api/rem25</code>.

      </p>

      <form onsubmit="handleLogin(event)" style="display:flex; flex-direction:column; gap:12px;">

        <div>

          <div class="label">Tài khoản (UID)</div>

          <input id="uid" class="input" style="width:100%;" placeholder="remu25 hoặc admin" required />

        </div>

        <div>

          <div class="label">Mật khẩu</div>

          <input id="pwd" type="password" class="input" style="width:100%;" placeholder="••••••••" required />

        </div>

        <button type="submit" id="loginBtn" class="btn">Đăng nhập</button>

        <div id="loginErr" class="err hidden"></div>

      </form>

      <div style="margin-top:14px; padding-top:12px; border-top:1px solid #e2e8f0; font-size:12px; color:#64748b;">

        Tài khoản mẫu MariaDB: <code>remu25 / 05012005</code> hoặc <code>admin / 123456</code>

      </div>

    </div>

  

    <!-- 2. NỘI DUNG BẢO MẬT (Chỉ hiện sau khi đăng nhập thành công) -->

    <div id="protectedContent" class="hidden">

      <div class="card">

        <div style="display:flex; justify-content:space-between; align-items:center; gap:10px; flex-wrap:wrap;">

          <div>

            <h2 style="margin:0; font-size:20px;">Thống kê &amp; Xếp loại Đóng góp Sinh viên</h2>

            <div id="statusMsg" style="font-size:12px; color:#64748b; margin-top:4px;"></div>

          </div>

          <button onclick="loadData()" class="btn">Tải lại dữ liệu API</button>

        </div>

  

        <div style="display:flex; gap:10px; margin-top:14px; flex-wrap:wrap;">

          <input id="searchInput" class="input" placeholder="Tìm theo tên sinh viên..." oninput="renderTable()" />

          <select id="sortSelect" class="input" onchange="renderTable()">

            <option value="default">Thứ tự mặc định</option>

            <option value="desc">Tiền giảm dần</option>

            <option value="asc">Tiền tăng dần</option>

          </select>

        </div>

  

        <div class="kpi-grid">

          <div class="kpi"><div class="label">Số bản ghi</div><div id="kpiCount" class="val">—</div></div>

          <div class="kpi"><div class="label">Tổng giá trị</div><div id="kpiSum" class="val">—</div></div>

          <div class="kpi"><div class="label">Trung bình</div><div id="kpiAvg" class="val">—</div></div>

          <div class="kpi"><div class="label">Cao nhất</div><div id="kpiMax" class="val">—</div></div>

        </div>

  

        <table>

          <thead>

            <tr>

              <th>STT</th><th>Họ tên</th><th>Xếp loại</th><th>Số tiền</th><th>Thưởng</th><th>Tổng nhận</th><th>Tỷ trọng</th>

            </tr>

          </thead>

          <tbody id="tableBody"></tbody>

        </table>

      </div>

  

      <div class="card">

        <h2 style="margin:0 0 12px; font-size:16px;">Thêm sinh viên mới qua POST /api/rem25</h2>

        <div style="display:flex; gap:10px; flex-wrap:wrap;">

          <input id="newName" class="input" placeholder="Tên sinh viên (VD: Minh Tú)" />

          <input id="newMoney" type="number" class="input" placeholder="Số tiền (VD: 400)" />

          <button onclick="addStudent()" class="btn">Gửi POST lên API</button>

          <button onclick="toggleJson()" class="btn-outline">Xem JSON gốc</button>

        </div>

        <div id="postMsg" style="font-size:12px; margin-top:8px;"></div>

        <pre id="rawJsonBox" class="hidden"></pre>

      </div>

    </div>

  </div>

  

  <script>

    const TOKEN_KEY = "remu_auth_token";

    const USER_KEY = "remu_user_info";

    const API_URL = "/api/rem25";

    let rawList = [];

    let lastJson = null;

  

    window.addEventListener("DOMContentLoaded", checkAuth);

  

    function checkAuth() {

      const token = localStorage.getItem(TOKEN_KEY);

      const user = JSON.parse(localStorage.getItem(USER_KEY) || "{}");

      if (token && user && user.uid) {

        document.getElementById("loginCard").classList.add("hidden");

        document.getElementById("protectedContent").classList.remove("hidden");

        document.getElementById("userBox").classList.remove("hidden");

        document.getElementById("userName").textContent = user.fullname || user.uid;

        loadData();

      } else {

        document.getElementById("loginCard").classList.remove("hidden");

        document.getElementById("protectedContent").classList.add("hidden");

        document.getElementById("userBox").classList.add("hidden");

      }

    }

  

    async function handleLogin(e) {

      e.preventDefault();

      const uid = document.getElementById("uid").value.trim();

      const pwd = document.getElementById("pwd").value;

      const errEl = document.getElementById("loginErr");

      const btn = document.getElementById("loginBtn");

      errEl.classList.add("hidden");

      btn.disabled = true;

      btn.textContent = "Đang xác thực...";

      try {

        const res = await fetch("/api/login", {

          method: "POST",

          headers: { "Content-Type": "application/json" },

          body: JSON.stringify({ uid, pwd })

        });

        const data = await res.json();

        if (res.ok && data.ok === 1 && data.token) {

          localStorage.setItem(TOKEN_KEY, data.token);

          localStorage.setItem(USER_KEY, JSON.stringify(data.user || { uid }));

          checkAuth();

        } else {

          errEl.textContent = data.msg || "Sai tài khoản hoặc mật khẩu!";

          errEl.classList.remove("hidden");

        }

      } catch (err) {

        errEl.textContent = "Lỗi kết nối API đăng nhập: " + err.message;

        errEl.classList.remove("hidden");

      } finally {

        btn.disabled = false;

        btn.textContent = "Đăng nhập";

      }

    }

  

    function logout() {

      localStorage.removeItem(TOKEN_KEY);

      localStorage.removeItem(USER_KEY);

      rawList = [];

      checkAuth();

    }

  

    async function loadData() {

      const token = localStorage.getItem(TOKEN_KEY);

      const statusEl = document.getElementById("statusMsg");

      if (!token) return logout();

      statusEl.textContent = "Đang gọi GET " + API_URL + "...";

      try {

        const res = await fetch(API_URL, {

          headers: { "Accept": "application/json", "Authorization": "Bearer " + token }

        });

        if (res.status === 401) {

          logout();

          return;

        }

        const data = await res.json();

        lastJson = data;

        document.getElementById("rawJsonBox").textContent = JSON.stringify(data, null, 2);

        if (data.ok === 1 && Array.isArray(data.dssv)) {

          rawList = data.dssv;

          statusEl.textContent = "Đã tải dữ liệu từ MariaDB qua Node-RED (" + rawList.length + " bản ghi).";

          renderTable();

        } else {

          statusEl.textContent = data.msg || "Không có dữ liệu.";

        }

      } catch (err) {

        statusEl.textContent = "Lỗi kết nối API: " + err.message;

      }

    }

  

    function renderTable() {

      const q = document.getElementById("searchInput").value.trim().toLowerCase();

      const sort = document.getElementById("sortSelect").value;

      let list = rawList.filter(x => String(x.name || "").toLowerCase().includes(q));

      if (sort === "desc") list.sort((a, b) => Number(b.money) - Number(a.money));

      if (sort === "asc") list.sort((a, b) => Number(a.money) - Number(b.money));

  

      const total = list.reduce((s, x) => s + Number(x.money || 0), 0);

      const avg = list.length ? Math.round(total / list.length) : 0;

      const max = list.length ? Math.max(...list.map(x => Number(x.money || 0))) : 0;

  

      document.getElementById("kpiCount").textContent = list.length;

      document.getElementById("kpiSum").textContent = total.toLocaleString();

      document.getElementById("kpiAvg").textContent = avg.toLocaleString();

      document.getElementById("kpiMax").textContent = max.toLocaleString();

  

      const tbody = document.getElementById("tableBody");

      if (!list.length) {

        tbody.innerHTML = '<tr><td colspan="7" style="color:#64748b;">Không có dữ liệu phù hợp.</td></tr>';

        return;

      }

      tbody.innerHTML = list.map((item, i) => {

        const m = Number(item.money || 0);

        const rank = m >= 500 ? ["Xuất sắc", "b-xs", 0.15] : m >= 200 ? ["Khá", "b-kha", 0.10] : ["Đạt", "b-dat", 0.05];

        const bonus = Math.round(m * rank[2]);

        const sumItem = m + bonus;

        const ratio = total > 0 ? ((m / total) * 100).toFixed(1) + "%" : "0%";

        return `<tr>

          <td>${i + 1}</td>

          <td><strong>${item.name}</strong></td>

          <td><span class="badge ${rank[1]}">${rank[0]}</span></td>

          <td>${m.toLocaleString()}</td>

          <td>+${bonus.toLocaleString()}</td>

          <td><strong>${sumItem.toLocaleString()}</strong></td>

          <td>${ratio}</td>

        </tr>`;

      }).join("");

    }

  

    async function addStudent() {

      const token = localStorage.getItem(TOKEN_KEY);

      const name = document.getElementById("newName").value.trim();

      const money = Number(document.getElementById("newMoney").value || 0);

      const msgEl = document.getElementById("postMsg");

      if (!name) { msgEl.textContent = "Vui lòng nhập tên sinh viên."; return; }

      try {

        const res = await fetch(API_URL, {

          method: "POST",

          headers: { "Content-Type": "application/json", "Authorization": "Bearer " + token },

          body: JSON.stringify({ name, money })

        });

        if (res.status === 401) return logout();

        const data = await res.json();

        msgEl.textContent = data.ok === 1 ? "Đã thêm thành công!" : (data.msg || "Lỗi thêm dữ liệu.");

        document.getElementById("newName").value = "";

        document.getElementById("newMoney").value = "";

        loadData();

      } catch (err) {

        msgEl.textContent = "Lỗi POST: " + err.message;

      }

    }

  

    function toggleJson() {

      document.getElementById("rawJsonBox").classList.toggle("hidden");

    }

  </script>

</body>

</html>
```