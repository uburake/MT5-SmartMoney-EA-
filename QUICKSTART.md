# MT5 Smart Money ICT EA - Başlangıç Rehberi

## 🎯 5 Dakikada Başla

### 1. Dosyaları Hazırla
```
1. Repository'i indir
2. Include/ klasörünü MT5 Include klasörüne kopyala
3. MT5-SmartMoney-EA.mq5 dosyasını MT5 Experts klasörüne kopyala
```

### 2. Derle
```
MT5 → Navigator → Expert Advisors → MT5-SmartMoney-EA.mq5
Sağ Tık → Compile
```

### 3. Çizelgeye Ekle
```
1. EUR/USD grafiğini aç (H1)
2. Navigator → Expert Advisors → MT5-SmartMoney-EA drag-and-drop yap
3. Parametreleri iyiye al (aşağıya bak)
4. OK
```

### 4. Parametreleri Ayarla (Başlangıçlar için)

**Risk Yönetimi Tab:**
- RiskMode: RISK_MODE_PERCENT
- RiskPercent: 0.5%
- FixedLot: 0.1
- MaxDailyLoss: 100
- MaxDailyProfit: 300
- StopLossPoints: 50
- TakeProfitPoints: 100

**Filtreler Tab:**
- MaxSpread: 3.0
- MinADX: 25
- FilterWeekends: true
- StartHour: 8
- EndHour: 22

**Smart Money Tab:**
- FVGSize: 10.0
- OrderBlockSensitivity: 0.8
- EnableLiquiditySweep: true
- EnableOrderBlock: true
- EnableFVG: true
- EnableKillZones: true

### 5. Hazır!

EA artık çalışıyor! Terminal penceresinde logları göreceksiniz.

---

## 🧪 Backtesting Yap

```
1. Ctrl + R (Strategy Tester'ı aç)
2. Expert Advisor: MT5-SmartMoney-EA
3. Symbol: EURUSD
4. Timeframe: H1
5. Tarih: 2025-2026
6. Model: Every tick
7. Start →
```

Raporunu kontrol et:
- Net Profit: Pozitif olmalı
- Drawdown %: 20% altında
- Win Rate: 50%+ 
- Profit Factor: 1.5+

---

## 📊 Canlı İşleme Başlamadan Önce

✅ Minimum 2-3 hafta backtesting
✅ Farklı zaman dilimlerinde test (H1, H4, D1)
✅ Farklı sembollerle test (EURUSD, GBPUSD, AUDUSD)
✅ Demo hesapta 1-2 hafta çalıştır
✅ Parametreleri iyice anla
✅ Risk yönetimini doğru ayarla
✅ Stop Loss'u asla devre dışı bırakma

---

## ⚡ Hızlı Çözümler

### EA Açılmıyor
→ Tools → Options → Expert Advisors → "Allow live trading" işaretle

### İşlem Açılmıyor
→ Spread filtresi, MinADX, hafta sonu kontrol et

### Compile Hatası
→ Include dosyaları yolunu kontrol et

### Çok zarar
→ Risk % düşür, Stop Loss'u koru

---

## 📚 Daha Fazla Bilgi

Detaylı dokümantasyon için [README.md](README.md) oku.

---

## 🎓 Smart Money Konseptleri

**BOS (Break of Structure)**: Piyasa yapısının önceki high/low'u kırması

**CHoCH (Change of Character)**: Momentum değişimi (up-down-up veya down-up-down)

**Order Block**: Fiyatın geri geldiği güçlü momentum mumları

**FVG (Fair Value Gap)**: Mumlar arasında oluşan fiyat boşlukları

**Liquidity Sweep**: Önceki high/low'un tetiklenmesi sonra ters yönde hareket

**Kill Zones**: Piyasa açılış saatleri (London, New York)

---

**Başarılı ticaretler! 🚀**