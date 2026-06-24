# 🏠 Home Assistant Stack - Hướng dẫn cài đặt

## Cấu trúc thư mục sau khi setup

```
your-folder/
├── docker-compose.yml
├── setup.sh
├── config/
│   ├── homeassistant/      ← HA tự tạo configuration.yaml ở đây
│   └── mosquitto/
│       └── mosquitto.conf
├── data/
│   ├── mosquitto/
│   ├── nodered/
│   └── zwavejs/
└── logs/
    └── mosquitto/
```

---

## Bước 1 — Tìm port USB Z-Wave

```bash
ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
```

Kết quả thường là `/dev/ttyUSB0` hoặc `/dev/ttyACM0`.

Nếu không thấy, thử:
```bash
dmesg | grep -i tty | tail -20
```

Sửa trong `docker-compose.yml` tại phần `devices` của service `zwavejs`:
```yaml
devices:
  - "/dev/ttyACM0:/dev/ttyACM0"   # ← đổi cho đúng
```

---

## Bước 2 — Chạy setup và khởi động

```bash
chmod +x setup.sh
./setup.sh

docker compose up -d
```

Xem log:
```bash
docker compose logs -f
```

---

## Bước 3 — Truy cập các service

| Service       | URL                    | Ghi chú                  |
|---------------|------------------------|--------------------------|
| Home Assistant| http://localhost:8123  | Tạo tài khoản lần đầu   |
| Z-Wave JS UI  | http://localhost:8091  | Cấu hình Z-Wave USB      |
| Node-RED      | http://localhost:1880  | Flow automation          |
| MQTT          | localhost:1883         | Dùng MQTT Explorer test  |

---

## Bước 4 — Kết nối Z-Wave JS vào Home Assistant

1. Vào **Z-Wave JS UI** (`:8091`) → Settings → Z-Wave
2. Chọn đúng Serial Port (ví dụ `/dev/ttyUSB0`)
3. Bật **"WS Server"** (WebSocket server trên port 3000)
4. Save & Start

Trong **Home Assistant**:
- Settings → Integrations → Add → **Z-Wave JS**
- URL: `ws://zwavejs:3000`

---

## Bước 5 — Kết nối MQTT vào Home Assistant

Settings → Integrations → Add → **MQTT**

| Trường      | Giá trị       |
|-------------|---------------|
| Broker      | `localhost`   |
| Port        | `1883`        |
| Username    | (để trống)    |
| Password    | (để trống)    |

---

## Bước 6 — Test REST API của Home Assistant

### Lấy Long-Lived Access Token

Profile → Security → **Long-Lived Access Tokens** → Create Token

### Các lệnh test cơ bản

```bash
export HA_URL="http://localhost:8123"
export TOKEN="your_long_lived_token_here"

# Kiểm tra API hoạt động
curl -s -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json" \
     $HA_URL/api/ | python3 -m json.tool

# Lấy danh sách tất cả entities
curl -s -H "Authorization: Bearer $TOKEN" \
     $HA_URL/api/states | python3 -m json.tool

# Lấy trạng thái 1 entity cụ thể
curl -s -H "Authorization: Bearer $TOKEN" \
     $HA_URL/api/states/sensor.your_sensor_name

# Bật/tắt switch (ví dụ)
curl -s -X POST \
     -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json" \
     -d '{"entity_id": "switch.your_switch"}' \
     $HA_URL/api/services/switch/turn_on

# Lấy danh sách services
curl -s -H "Authorization: Bearer $TOKEN" \
     $HA_URL/api/services | python3 -m json.tool
```

---

## Quản lý Docker

```bash
# Dừng tất cả
docker compose down

# Khởi động lại 1 service
docker compose restart homeassistant

# Xem log 1 service
docker compose logs -f zwavejs

# Update images mới nhất
docker compose pull
docker compose up -d
```

---

## Troubleshooting

**Z-Wave USB không nhận:**
```bash
# Kiểm tra user có trong group dialout chưa
groups $USER
sudo usermod -aG dialout $USER
# Đăng xuất rồi đăng nhập lại
```

**Home Assistant không kết nối được Z-Wave JS:**
- Đảm bảo Z-Wave JS UI đã bật WS Server
- Dùng `ws://zwavejs:3000` (tên container), không phải `localhost`

**Node-RED lỗi permission:**
```bash
sudo chown -R 1000:1000 data/nodered
docker compose restart nodered
```