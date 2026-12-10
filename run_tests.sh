#!/bin/bash

LOG_FILE="test_sonuclari.log"
echo "=== DOSYA SİSTEMLERİ TEST RAPORU ($(date)) ===" > $LOG_FILE

mkdir -p mnt_fat32 mnt_ntfs mnt_ext4 test_data

echo "[1/4] Test dosyaları hazırlanıyor..."
mkdir -p test_data/kucuk_dosyalar
for i in {1..1000}; do
    dd if=/dev/zero of=test_data/kucuk_dosyalar/dosya_$i.txt bs=1K count=1 status=none
done

echo "Büyük dosya (4.2 GB) oluşturuluyor..."
dd if=/dev/zero of=test_data/buyuk_dosya.bin bs=1M count=4200 status=progress

echo "[2/4] Sanal disk imajları (5 GB) oluşturuluyor ve biçimlendiriliyor..."
dd if=/dev/zero of=disk_fat32.img bs=1M count=5000 status=none
dd if=/dev/zero of=disk_ntfs.img bs=1M count=5000 status=none
dd if=/dev/zero of=disk_ext4.img bs=1M count=5000 status=none

mkfs.vfat -F 32 disk_fat32.img >> $LOG_FILE 2>&1
mkfs.ntfs -F disk_ntfs.img >> $LOG_FILE 2>&1
mkfs.ext4 -F disk_ext4.img >> $LOG_FILE 2>&1

echo "[3/4] Diskler bağlanıyor (Mount)..."
sudo mount -o loop disk_fat32.img mnt_fat32
sudo mount -o loop disk_ntfs.img mnt_ntfs
sudo mount -o loop disk_ext4.img mnt_ext4

run_benchmark() {
    FS_NAME=$1
    MOUNT_DIR=$2
    echo -e "\n--- $FS_NAME TESTLERİ ---" | tee -a $LOG_FILE

    echo "1000 küçük dosya kopyalanıyor ($FS_NAME)..."
    START=$(date +%s.%N)
    sudo cp -r test_data/kucuk_dosyalar $MOUNT_DIR/
    sync
    END=$(date +%s.%N)
    DIFF=$(echo "$END - $START" | bc)
    echo "Küçük dosya yazma süresi: $DIFF saniye" | tee -a $LOG_FILE

    echo "4.2 GB büyük dosya kopyalanıyor ($FS_NAME)..."
    START=$(date +%s.%N)
    sudo cp test_data/buyuk_dosya.bin $MOUNT_DIR/ 2>> $LOG_FILE
    if [ $? -eq 0 ]; then
        sync
        END=$(date +%s.%N)
        DIFF=$(echo "$END - $START" | bc)
        echo "Büyük dosya (4.2 GB) sonucu: BAŞARILI ($DIFF saniye)" | tee -a $LOG_FILE
    else
        echo "Büyük dosya (4.2 GB) sonucu: BAŞARISIZ (Dosya boyutu sınırı hatası!)" | tee -a $LOG_FILE
    fi
}

echo "[4/4] Performans ve sınır testleri çalıştırılıyor..."
run_benchmark "FAT32" "mnt_fat32"
run_benchmark "NTFS" "mnt_ntfs"
run_benchmark "ext4" "mnt_ext4"

echo -e "\nTestler tamamlandı, diskler ayrılıyor..."
sudo umount mnt_fat32 mnt_ntfs mnt_ext4
echo "Tüm sonuçlar '$LOG_FILE' dosyasına kaydedildi."
