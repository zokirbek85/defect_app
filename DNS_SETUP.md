# DNS Sozlash - erp.maxdoors.uz

## ❗ Muhim
DNS hali sozlanmagan yoki tarqalmagan. Shuning uchun `erp.maxdoors.uz` ochilmayapti.

---

## 🌐 DNS Sozlash Qadamlari

### 1. Domen Provayderingizga Kiring

Maxdoors.uz domenini qayerda sotib olgan bo'lsangiz, o'sha panel/dashboard ga kiring:

- **Regru.uz** - https://www.reg.ru
- **Beget.com** - https://beget.com
- **Cloudflare** - https://dash.cloudflare.com
- **Yoki boshqa provayderingiz**

### 2. DNS Management Bo'limini Toping

Odatda quyidagi nomlar bilan bo'ladi:
- "DNS Management"
- "DNS Records"
- "DNS Settings"
- "Управление DNS"
- "Zone File"

### 3. A Record Qo'shing

Yangi DNS yozuv yarating:

```
Type:     A
Name:     erp
Host:     @ yoki maxdoors.uz (provayderga qarab)
Value:    45.138.159.195
TTL:      3600 (yoki Auto)
```

**Misol (CloudFlare):**
```
Type: A
Name: erp
IPv4: 45.138.159.195
Proxy status: DNS only (greycloud, not proxied)
TTL: Auto
```

**Misol (Reg.ru):**
```
Тип: A
Имя субдомена: erp
IP адрес: 45.138.159.195
TTL: 3600
```

### 4. Saqlash va Tarqalishni Kutish

- **Saqlang** (Save/Apply)
- **Kutish vaqti:** 5-60 daqiqa (ba'zan 24 soatgacha)
- **Tezroq tarqalish uchun:** TTL ni 300 (5 minut) qilib qo'ying

---

## ✅ DNS Tekshirish

### Online Tools

1. **DNS Checker** - https://dnschecker.org
   - Domenda `erp.maxdoors.uz` ni kiriting
   - A record `45.138.159.195` ni ko'rsatishi kerak
   - Barcha lokatsiyalarda yashil bo'lishi kerak

2. **WhatsMyDNS** - https://whatsmydns.net
   - Domain: `erp.maxdoors.uz`
   - Type: A

### Terminal/CMD

**Windows:**
```cmd
nslookup erp.maxdoors.uz
```

Natija:
```
Server:  [DNS server name]
Address: [DNS server IP]

Name:    erp.maxdoors.uz
Address: 45.138.159.195
```

**Linux/Mac:**
```bash
dig erp.maxdoors.uz +short
# Natija: 45.138.159.195
```

---

## 🚀 Vaqtinchalik Yechim (Hosts File)

DNS tarqalishini kutmasdan test qilish uchun:

### Windows

**1. Notepad ni Admin sifatida oching:**
- Start → Notepad ni toping
- Right-click → "Run as administrator"

**2. Hosts faylini oching:**
- File → Open
- `C:\Windows\System32\drivers\etc\hosts` ni oching
- File type: "All Files" ni tanlang

**3. Quyidagi qatorni qo'shing:**
```
45.138.159.195    erp.maxdoors.uz
```

**4. Saqlang** (Ctrl+S)

**5. DNS cache ni tozalang:**
```cmd
ipconfig /flushdns
```

**6. Brauzerda test qiling:**
```
http://erp.maxdoors.uz
```

### Linux/Mac

```bash
# Hosts faylini tahrirlash
sudo nano /etc/hosts

# Quyidagi qatorni qo'shing:
45.138.159.195    erp.maxdoors.uz

# Saqlash: Ctrl+X, Y, Enter

# DNS cache tozalash
sudo dscacheutil -flushcache (Mac)
sudo systemd-resolve --flush-caches (Linux)
```

---

## ⚠️ Eslatma

**Hosts faylini o'zgartirish faqat vaqtinchalik test uchun!**

- Faqat sizning kompyuteringizda ishlaydi
- Boshqa foydalanuvchilar uchun ishlamaydi
- DNS to'g'ri sozlangandan keyin hosts faylidagi qatorni o'chiring

---

## 🔧 DNS Muammolarini Hal Qilish

### Muammo 1: DNS tarqalmayapti

**Yechim:**
- TTL ni 300 ga kamaytiring
- 24 soat kuting
- DNS provayderingizga murojaat qiling

### Muammo 2: Noto'g'ri IP ko'rsatyapti

**Yechim:**
- DNS yozuvni qayta tekshiring
- IP to'g'riligini tasdiqlang: `45.138.159.195`
- Eski yozuvlarni o'chiring

### Muammo 3: DNS ishlayapti, lekin sayt ochilmaydi

**Tekshirish:**
```bash
# Serverdan test
ssh root@45.138.159.195
curl -I http://localhost -H "Host: erp.maxdoors.uz"

# Nginx statusni tekshirish
sudo systemctl status nginx
```

---

## 📞 Yordam

Agar muammo davom etsa:

1. DNS provayderingizning Support ga murojaat qiling
2. Screenshot va xato xabarlarini yuboring
3. Quyidagi ma'lumotlarni taqdim eting:
   - Domen: maxdoors.uz
   - Subdomain: erp
   - IP: 45.138.159.195
   - Record type: A

---

## ✅ Muvaffaqiyatli Sozlash Natijasi

DNS to'g'ri sozlangach:

- ✅ `nslookup erp.maxdoors.uz` → `45.138.159.195`
- ✅ `http://erp.maxdoors.uz` → Flutter ilovangiz ochiladi
- ✅ Barcha qurilmalardan ochiladi
- ✅ SSL sertifikat olish mumkin bo'ladi

---

**Omad! 🚀**
