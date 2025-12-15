# 🚀 Tezkor Boshlash - 5 Daqiqada Deploy

Bu qo'llanma sizga ilovani tez deploy qilish uchun minimal qadamlarni ko'rsatadi.

## 📋 Oldindan Talab

- ✅ Flutter o'rnatilgan
- ✅ Server SSH kirishi (root@45.138.159.195)
- ✅ DNS sozlangan (erp.maxdoors.uz → 45.138.159.195)

---

## 🎯 Uch Qadam Deploy

### 1️⃣ Serverni Sozlash (Faqat Birinchi Marta)

**Kompyuteringizdan serverga ulanish:**
```bash
ssh root@45.138.159.195
```

**Server setup skriptini yuklash va ishga tushirish:**
```bash
# Skriptni yuklash (kompyuteringizdan)
scp server-setup.sh root@45.138.159.195:/root/

# Serverda ishga tushirish
ssh root@45.138.159.195
chmod +x server-setup.sh
sudo ./server-setup.sh
```

✅ **Tayyor!** Server Nginx, SSL va barcha kerakli sozlamalar bilan tayyorlandi.

---

### 2️⃣ Ilovani Deploy Qilish

**Windows uchun:**
```cmd
deploy.bat
```

Keyin qo'lda serverga yuklang (ko'rsatmalar ekranda).

**Linux/Mac uchun:**
```bash
chmod +x quick-deploy.sh
./quick-deploy.sh
```

✅ **Tayyor!** Ilova erp.maxdoors.uz da live!

---

### 3️⃣ SSL O'rnatish (HTTPS)

Serverda:
```bash
sudo certbot --nginx -d erp.maxdoors.uz -d www.erp.maxdoors.uz
```

Email kiriting va savollarga "Yes" deb javob bering.

✅ **Tayyor!** HTTPS ishlayapti: https://erp.maxdoors.uz 🔒

---

## 🔄 Keyingi Deploy (Yangilanishlar)

Kod o'zgarganda faqat shu komandani yuring:

**Linux/Mac:**
```bash
./quick-deploy.sh
```

**Windows:**
```cmd
deploy.bat
```

---

## 🆘 Tezkor Yordam

### Site ochilmayapti?

**1. Nginx tekshiring:**
```bash
ssh root@45.138.159.195
sudo systemctl status nginx
```

**2. Loglarni ko'ring:**
```bash
sudo tail -f /var/log/nginx/erp.maxdoors.uz_error.log
```

**3. Nginx restart:**
```bash
sudo systemctl restart nginx
```

### DNS muammosi?

```bash
nslookup erp.maxdoors.uz
```

Agar 45.138.159.195 ko'rsatmasa, DNS provayderda A record qo'shilganligini tekshiring.

### SSL muammosi?

```bash
ssh root@45.138.159.195
sudo certbot certificates
```

---

## 📁 Deploy Skriptlari

| Fayl | Maqsad | Platform |
|------|--------|----------|
| `quick-deploy.sh` | Tezkor deploy (tavsiya) | Linux/Mac |
| `deploy.sh` | To'liq deploy | Linux/Mac |
| `deploy.bat` | Deploy | Windows |
| `server-setup.sh` | Server sozlash | Server |
| `setup-ssh-key.sh` | SSH key sozlash | Linux/Mac |

---

## 🎯 Deploy Checklist

Har safar deploy qilishdan oldin:

```
✓ Flutter build muvaffaqiyatli
✓ Serverga SSH kirish mumkin
✓ DNS ishlayapti
✓ Nginx ishlab turibdi
```

---

## 📞 Aloqa

Muammo yuzaga kelsa, to'liq qo'llanmani ko'ring: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)

---

**Deploy vaqti: ~5 daqiqa ⚡**

Happy deploying! 🎉
