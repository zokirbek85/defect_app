# Deployment Guide - erp.maxdoors.uz

Bu qo'llanma Flutter ilovasini **erp.maxdoors.uz** domeniga joylashtirish bo'yicha to'liq ko'rsatma.

**Server ma'lumotlari:**
- Domen: erp.maxdoors.uz
- IP: 45.138.159.195
- Platform: Linux (Ubuntu/Debian)

---

## 📋 Bo'limlar

1. [DNS Sozlash](#1-dns-sozlash)
2. [Serverni Tayyorlash](#2-serverni-tayyorlash)
3. [Ilovani Build Qilish](#3-ilovani-build-qilish)
4. [Serverga Deploy Qilish](#4-serverga-deploy-qilish)
5. [SSL Sertifikat O'rnatish](#5-ssl-sertifikat-ornatish)
6. [Muammolarni Hal Qilish](#6-muammolarni-hal-qilish)

---

## 1. DNS Sozlash

### 1.1. Domen provayderingizga kiring
Maxdoors.uz domenini boshqarish paneliga kiring.

### 1.2. DNS qo'shish
Quyidagi DNS yozuvlarini qo'shing:

```
Type: A
Name: erp
Value: 45.138.159.195
TTL: 3600
```

Ixtiyoriy (www subdomen uchun):
```
Type: A
Name: www.erp
Value: 45.138.159.195
TTL: 3600
```

### 1.3. DNS tekshirish
DNS yozuvlari tarqalishini tekshirish (10-15 daqiqa kutish kerak bo'lishi mumkin):

**Windows:**
```cmd
nslookup erp.maxdoors.uz
```

**Linux/Mac:**
```bash
dig erp.maxdoors.uz
```

Natija 45.138.159.195 ni ko'rsatishi kerak.

---

## 2. Serverni Tayyorlash

### 2.1. Serverga ulanish
SSH orqali serverga ulaning:

**Windows (PowerShell/CMD):**
```cmd
ssh root@45.138.159.195
```

**Yoki PuTTY ishlatish mumkin:**
- Host: 45.138.159.195
- Port: 22
- Username: root

### 2.2. Server setup skriptini yuklash
Kompyuteringizdan serverga skript yuklang:

```bash
scp server-setup.sh root@45.138.159.195:/root/
```

### 2.3. Skriptni ishga tushirish
Serverda:

```bash
cd /root
chmod +x server-setup.sh
sudo ./server-setup.sh
```

Bu skript quyidagilarni o'rnatadi:
- ✅ Nginx web server
- ✅ Certbot (SSL uchun)
- ✅ Firewall sozlamalari
- ✅ Kerakli papkalar
- ✅ Nginx konfiguratsiyasi

**Muhim:** Skript SSL sertifikat olishni so'raydi. Agar DNS hali tarqalmagan bo'lsa, keyinroq o'rnatishingiz mumkin.

---

## 3. Ilovani Build Qilish

### 3.1. Flutter muhitini tekshirish
Kompyuteringizda Flutter o'rnatilganligini tekshiring:

```bash
flutter --version
```

### 3.2. Loyihani tayyorlash
Loyiha papkasida:

```bash
cd d:\Project\new\defect_app
flutter clean
flutter pub get
```

### 3.3. Web build yaratish

**Avtomatik (tavsiya etiladi):**

Windows:
```cmd
deploy.bat
```

Linux/Mac:
```bash
chmod +x deploy.sh
./deploy.sh
```

**Qo'lda build:**
```bash
flutter build web --release
```

Build muvaffaqiyatli bo'lsa, `build/web` papkasida tayyor fayllar paydo bo'ladi.

---

## 4. Serverga Deploy Qilish

### Usul 1: Avtomatik Deploy (Linux/Mac)

Deploy skripti barcha jarayonlarni avtomatik bajaradi:

```bash
chmod +x deploy.sh
./deploy.sh
```

Skript quyidagilarni amalga oshiradi:
1. Flutter ilovasini build qiladi
2. Fayllarni arxivlaydi
3. Serverga yuklaydi
4. Serverda deploy qiladi
5. Nginx ni qayta yuklaydi

### Usul 2: Qo'lda Deploy (Windows)

#### 4.1. Build yaratish
```cmd
flutter build web --release --web-renderer canvaskit
```

#### 4.2. ZIP arxiv yaratish
`build/web` papkasidagi barcha fayllarni `defect_app_web.zip` ga arxivlang.

#### 4.3. WinSCP bilan yuklash
WinSCP dasturini oching:
- Host: 45.138.159.195
- Username: root
- Port: 22

`defect_app_web.zip` ni `/tmp/` papkasiga yuklang.

#### 4.4. Serverda deploy qilish
SSH orqali serverga ulanib, quyidagi komandalarni bajaring:

```bash
# Backup yaratish (agar mavjud bo'lsa)
cd /var/www/erp.maxdoors.uz
if [ "$(ls -A)" ]; then
    sudo tar -czf /var/www/backup_$(date +%Y%m%d_%H%M%S).tar.gz .
fi

# Eski fayllarni o'chirish
sudo rm -rf /var/www/erp.maxdoors.uz/*

# Yangi fayllarni chiqarish
sudo unzip /tmp/defect_app_web.zip -d /var/www/erp.maxdoors.uz/

# Ruxsatlarni sozlash
sudo chown -R www-data:www-data /var/www/erp.maxdoors.uz
sudo chmod -R 755 /var/www/erp.maxdoors.uz

# Tozalash
rm /tmp/defect_app_web.zip

# Nginx ni qayta yuklash
sudo systemctl reload nginx
```

### 4.5. Natijani tekshirish
Brauzerda oching: http://erp.maxdoors.uz

Ilova ishlab turishi kerak! 🎉

---

## 5. SSL Sertifikat O'rnatish

### 5.1. Certbot ishlatish
Serverda:

```bash
sudo certbot --nginx -d erp.maxdoors.uz -d www.erp.maxdoors.uz
```

Email manzilini kiriting va savolarga javob bering.

### 5.2. Auto-renewal tekshirish
SSL sertifikat avtomatik yangilanishini tekshirish:

```bash
sudo certbot renew --dry-run
```

### 5.3. HTTPS tekshirish
Brauzerda oching: https://erp.maxdoors.uz

Qulf belgisi ko'rinishi kerak 🔒

---

## 6. Muammolarni Hal Qilish

### 6.1. Site ochilmayapti

**Nginx statusini tekshirish:**
```bash
sudo systemctl status nginx
```

**Nginx loglarini ko'rish:**
```bash
sudo tail -f /var/log/nginx/erp.maxdoors.uz_error.log
```

**Nginx ni qayta ishga tushirish:**
```bash
sudo systemctl restart nginx
```

### 6.2. SSL xatosi

**DNS tekshirish:**
```bash
dig erp.maxdoors.uz
```

**SSL ni qo'lda olish:**
```bash
sudo certbot --nginx -d erp.maxdoors.uz
```

### 6.3. Fayllar yuklanmayapti

**Ruxsatlarni tekshirish:**
```bash
ls -la /var/www/erp.maxdoors.uz
```

**Ruxsatlarni tuzatish:**
```bash
sudo chown -R www-data:www-data /var/www/erp.maxdoors.uz
sudo chmod -R 755 /var/www/erp.maxdoors.uz
```

### 6.4. Flutter app bo'sh ekran

**Brauzer konsolini tekshirish:**
- F12 bosing
- Console tabini oching
- Xatolarni ko'ring

**Keng tarqalgan muammo:** MIME type xatosi
**Yechim:** Nginx konfiguratsiyasida MIME types to'g'riligini tekshiring.

### 6.5. Firewall muammosi

**UFW statusini tekshirish:**
```bash
sudo ufw status
```

**HTTP/HTTPS ochish:**
```bash
sudo ufw allow 'Nginx Full'
sudo ufw reload
```

---

## 📝 Foydali Komandalar

### Nginx
```bash
# Status
sudo systemctl status nginx

# Start
sudo systemctl start nginx

# Stop
sudo systemctl stop nginx

# Restart
sudo systemctl restart nginx

# Reload (config o'zgarganda)
sudo systemctl reload nginx

# Config test
sudo nginx -t
```

### Loglar
```bash
# Access log
sudo tail -f /var/log/nginx/erp.maxdoors.uz_access.log

# Error log
sudo tail -f /var/log/nginx/erp.maxdoors.uz_error.log

# Oxirgi 100 qator
sudo tail -n 100 /var/log/nginx/erp.maxdoors.uz_error.log
```

### SSL
```bash
# Sertifikat ma'lumotlari
sudo certbot certificates

# Sertifikatni yangilash
sudo certbot renew

# Test yangilash
sudo certbot renew --dry-run
```

### Backup
```bash
# Backup yaratish
sudo tar -czf /var/www/backup_$(date +%Y%m%d_%H%M%S).tar.gz -C /var/www/erp.maxdoors.uz .

# Backup qaytarish
sudo tar -xzf /var/www/backup_20240101_120000.tar.gz -C /var/www/erp.maxdoors.uz/
```

---

## 🔄 Yangilanishlarni Deploy Qilish

Har safar kod o'zgarganda:

### Tez usul (avtomatik):
```bash
./deploy.sh
```

### Qo'lda:
```bash
# 1. Build
flutter build web --release

# 2. Serverga yuklash
scp -r build/web/* root@45.138.159.195:/var/www/erp.maxdoors.uz/

# 3. Nginx reload
ssh root@45.138.159.195 "sudo systemctl reload nginx"
```

---

## 🔒 Xavfsizlik Tavsiyalari

1. **Root parolini o'zgartiring:**
```bash
passwd
```

2. **Yangi foydalanuvchi yarating:**
```bash
adduser deploy
usermod -aG sudo deploy
```

3. **SSH key ishlatish:**
```bash
ssh-keygen -t rsa -b 4096
ssh-copy-id root@45.138.159.195
```

4. **Firewall sozlang:**
```bash
sudo ufw enable
sudo ufw allow ssh
sudo ufw allow 'Nginx Full'
```

5. **Fail2ban o'rnating:**
```bash
sudo apt install fail2ban
sudo systemctl enable fail2ban
```

---

## 📞 Yordam

Muammo yuzaga kelsa:

1. **Loglarni tekshiring**
2. **Nginx konfiguratsiyasini test qiling:** `sudo nginx -t`
3. **DNS ni tekshiring:** `dig erp.maxdoors.uz`
4. **Firewall ni tekshiring:** `sudo ufw status`

---

## ✅ Deploy Checklist

Har safar deploy qilishdan oldin:

- [ ] DNS sozlangan va tarqalgan
- [ ] Server tayyorlangan (Nginx, Certbot)
- [ ] Flutter build muvaffaqiyatli
- [ ] Backup yaratilgan
- [ ] Fayllar serverga yuklangan
- [ ] Ruxsatlar to'g'ri
- [ ] Nginx reload qilingan
- [ ] Site brauzerda ochilmoqda
- [ ] SSL ishlayapti (agar sozlangan bo'lsa)

---

**Muvaffaqiyatli deploy! 🎉**

Savollar bo'lsa, texnik yordam bilan bog'laning.
