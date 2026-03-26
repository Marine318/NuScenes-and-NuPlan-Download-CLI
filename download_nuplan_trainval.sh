#!/bin/bash

# ./data/sets/nuplan
DATA_DIR="$(pwd)/data/sets/nuplan"
PARALLEL=3

BASE_URL="https://motional-nuplan.s3.amazonaws.com/public/nuplan-v1.1"
CF_URL="https://d1qinkmu0ju04f.cloudfront.net/public/nuplan-v1.1"


mkdir -p "$DATA_DIR/splits"
mkdir -p "$DATA_DIR/sensor_blobs/train_set"
mkdir -p "$DATA_DIR/sensor_blobs/val_set"
mkdir -p "$DATA_DIR/maps"


URLS_FILE=$(mktemp)

echo "============================================"
echo " nuPlan v1.1 Train + Val 下载器"
echo " 目标目录: $DATA_DIR"
echo "============================================"

# --- 1. Maps ---
echo "${CF_URL}/nuplan-maps-v1.0.zip" >> "$URLS_FILE"

# --- 2. Train DB splits ---
echo "${BASE_URL}/nuplan-v1.1_train_boston.zip" >> "$URLS_FILE"
echo "${BASE_URL}/nuplan-v1.1_train_pittsburgh.zip" >> "$URLS_FILE"
echo "${BASE_URL}/nuplan-v1.1_train_singapore.zip" >> "$URLS_FILE"
for i in $(seq 1 6); do
    echo "${BASE_URL}/nuplan-v1.1_train_vegas_${i}.zip" >> "$URLS_FILE"
done

# --- 3. Val DB split ---
echo "${BASE_URL}/nuplan-v1.1_val.zip" >> "$URLS_FILE"

# --- 4. Train sensor blobs (lidar 0-42, camera 0-42) ---
for i in $(seq 0 42); do
    echo "${BASE_URL}/sensor_blobs/train_set/nuplan-v1.1_train_lidar_${i}.zip" >> "$URLS_FILE"
done
for i in $(seq 0 42); do
    echo "${BASE_URL}/sensor_blobs/train_set/nuplan-v1.1_train_camera_${i}.zip" >> "$URLS_FILE"
done

# --- 5. Val sensor blobs (lidar 0-11, camera 0-11) ---
for i in $(seq 0 11); do
    echo "${BASE_URL}/sensor_blobs/val_set/nuplan-v1.1_val_lidar_${i}.zip" >> "$URLS_FILE"
done
for i in $(seq 0 11); do
    echo "${BASE_URL}/sensor_blobs/val_set/nuplan-v1.1_val_camera_${i}.zip" >> "$URLS_FILE"
done

TOTAL=$(wc -l < "$URLS_FILE")
echo " 总文件数: $TOTAL"
echo "============================================"
echo ""

# ========== 开始下载 ==========
echo "开始下载（并行数: $PARALLEL）..."
echo ""

COUNT=0
FAILED=0
RUNNING=0

while IFS= read -r url; do
    filename=$(basename "$url")

    if [[ "$url" == *"sensor_blobs/train_set"* ]]; then
        target_dir="$DATA_DIR/sensor_blobs/train_set"
    elif [[ "$url" == *"sensor_blobs/val_set"* ]]; then
        target_dir="$DATA_DIR/sensor_blobs/val_set"
    elif [[ "$url" == *"maps"* ]]; then
        target_dir="$DATA_DIR/maps"
    else
        target_dir="$DATA_DIR/splits"
    fi

    mkdir -p "$target_dir"

    filepath="$target_dir/$filename"
    COUNT=$((COUNT + 1))

    filesize=$(stat -c%s "$filepath" 2>/dev/null || stat -f%z "$filepath" 2>/dev/null || echo 0)
    if [ -f "$filepath" ] && [ "$filesize" -gt 1048576 ]; then
        echo "[跳过] ($COUNT/$TOTAL) $filename 已存在 ($(numfmt --to=iec $filesize 2>/dev/null || echo ${filesize}B))"
        continue
    fi


    while [ "$RUNNING" -ge "$PARALLEL" ]; do
        wait -n 2>/dev/null || sleep 1
        RUNNING=$((RUNNING - 1))
    done

    (
        echo "[下载] ($COUNT/$TOTAL) $filename"
        wget -c -q --show-progress -O "$filepath" "$url"
        if [ $? -eq 0 ]; then
            echo "[完成] $filename"
        else
            echo "[错误] $filename 下载失败"
            rm -f "$filepath"
        fi
    ) &
    RUNNING=$((RUNNING + 1))

done < "$URLS_FILE"

wait

rm -f "$URLS_FILE"

# ========== 统计 ==========
echo ""
echo "============================================"
echo " 下载完成！"
echo "============================================"
echo ""
echo "文件统计:"
echo "  splits:     $(ls -1 "$DATA_DIR/splits/"*.zip 2>/dev/null | wc -l) 个文件"
echo "  train blobs: $(ls -1 "$DATA_DIR/sensor_blobs/train_set/"*.zip 2>/dev/null | wc -l) 个文件"
echo "  val blobs:   $(ls -1 "$DATA_DIR/sensor_blobs/val_set/"*.zip 2>/dev/null | wc -l) 个文件"
echo "  maps:        $(ls -1 "$DATA_DIR/maps/"*.zip 2>/dev/null | wc -l) 个文件"
echo ""
echo "总大小:"
du -sh "$DATA_DIR"
echo ""
echo "============================================"
echo " 如需解压，运行："
echo "   cd $DATA_DIR"
echo "   for f in splits/*.zip sensor_blobs/*/*.zip maps/*.zip; do"
echo "     echo \"解压 \$f ...\""
echo "     unzip -o -q \"\$f\" -d $DATA_DIR"
echo "   done"
echo "============================================"
