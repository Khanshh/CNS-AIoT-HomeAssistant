#!/bin/bash
# Setup script - chạy 1 lần trước khi docker compose up

echo "📁 Tạo cấu trúc thư mục..."

mkdir -p config/homeassistant
mkdir -p config/mosquitto
mkdir -p data/mosquitto
mkdir -p data/nodered
mkdir -p data/zwavejs
mkdir -p logs/mosquitto

echo "📄 Copy mosquitto.conf..."
cp config/mosquitto/mosquitto.conf config/mosquitto/mosquitto.conf 2>/dev/null || true

# Fix quyền cho Node-RED (chạy với user 1000)
echo "🔐 Cấp quyền cho Node-RED..."
sudo chown -R 1000:1000 data/nodered

echo ""
echo "✅ Xong! Bây giờ tìm USB Z-Wave của bạn:"
echo ""
echo "   ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null"
echo ""
echo "Sau đó sửa dòng 'devices' trong docker-compose.yml nếu cần,"
echo "rồi chạy:"
echo ""
echo "   docker compose up -d"
echo ""
echo "Truy cập các service:"
echo "  Home Assistant : http://localhost:8123"
echo "  Z-Wave JS UI   : http://localhost:8091"
echo "  Node-RED       : http://localhost:1880"
echo "  MQTT Broker    : localhost:1883"