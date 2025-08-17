#!/bin/bash
set -e

KEY_PATH="$HOME/.ssh/id_ed25519"
PUB_KEY="$KEY_PATH.pub"

function generate_key() {
    echo "🔑 Tạo SSH key mới..."
    if [ -f "$KEY_PATH" ]; then
        echo "⚠️ SSH key đã tồn tại ở $KEY_PATH"
        read -p "Bạn có muốn ghi đè không? (y/n): " confirm
        if [ "$confirm" != "y" ]; then
            echo "❌ Hủy tạo key."
            return
        fi
    fi

    read -p "Nhập email của bạn (dùng cho GitHub/GitLab): " email
    ssh-keygen -t ed25519 -C "$email" -f "$KEY_PATH" -N ""
    chmod 700 ~/.ssh
    chmod 600 "$KEY_PATH"
    chmod 644 "$PUB_KEY"

    echo "✅ SSH key đã tạo:"
    echo "   - Private key: $KEY_PATH"
    echo "   - Public key : $PUB_KEY"
}

function show_key() {
    if [ -f "$PUB_KEY" ]; then
        echo "📋 Public Key của bạn:"
        cat "$PUB_KEY"
    else
        echo "⚠️ Chưa có SSH key. Hãy chọn [1] để tạo mới."
    fi
}

function copy_to_clipboard() {
    if [ ! -f "$PUB_KEY" ]; then
        echo "⚠️ Chưa có SSH key. Hãy chọn [1] để tạo mới."
        return
    fi

    if command -v pbcopy &> /dev/null; then
        cat "$PUB_KEY" | pbcopy
        echo "✅ Đã copy key vào clipboard (macOS)."
    elif command -v xclip &> /dev/null; then
        cat "$PUB_KEY" | xclip -selection clipboard
        echo "✅ Đã copy key vào clipboard (Linux với xclip)."
    else
        echo "⚠️ Máy chưa có pbcopy/xclip. Hãy copy thủ công:"
        cat "$PUB_KEY"
    fi
}

function upload_to_vps() {
    if [ ! -f "$PUB_KEY" ]; then
        echo "⚠️ Chưa có SSH key. Hãy chọn [1] để tạo mới."
        return
    fi

    read -p "Nhập user VPS: " vps_user
    read -p "Nhập host VPS (IP/domain): " vps_host

    echo "📤 Upload key lên VPS..."
    ssh-copy-id -i "$PUB_KEY" "$vps_user@$vps_host"
    echo "✅ Đã upload SSH key lên VPS $vps_host"
}

while true; do
    clear
    echo "====== SSH Key Manager ======"
    echo "1) Tạo SSH Key mới"
    echo "2) Hiển thị Public Key"
    echo "3) Copy Public Key vào Clipboard"
    echo "4) Upload Public Key lên VPS"
    echo "5) Thoát"
    echo "============================="
    read -p "Chọn chức năng [1-5]: " choice

    case $choice in
        1) generate_key ;;
        2) show_key ;;
        3) copy_to_clipboard ;;
        4) upload_to_vps ;;
        5) echo "👋 Thoát."; exit 0 ;;
        *) echo "⚠️ Lựa chọn không hợp lệ." ;;
    esac

    echo ""
    read -p "Nhấn Enter để quay lại menu..."
done
