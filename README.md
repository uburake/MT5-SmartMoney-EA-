# MT5 Smart Money ICT Expert Advisor

[![Version](https://img.shields.io/badge/version-1.0-blue.svg)](https://github.com/uburake/MT5-SmartMoney-EA-)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![MQL5](https://img.shields.io/badge/language-MQL5-important.svg)](https://www.mql5.com/)
[![MT5](https://img.shields.io/badge/platform-MetaTrader%205-blue.svg)](https://www.metatrader5.com/)

## 📖 Açıklama

Profesyonel seviyede, tamamen otomatik çalışan bir MetaTrader 5 Expert Advisor. Smart Money Concepts (ICT) stratejisini kullanarak otomatik ticaret yapmaktadır.

### ⚙️ Kullanılan Teknolojiler

- **Dil**: MQL5
- **Platform**: MetaTrader 5 (MT5)
- **Mimarı**: Modüler, SOLID prensipleri ile uyumlu
- **Standart Kütüphane**: CTrade (MT5 Trade Klası)

---

## 🎯 Özellikler

### Smart Money Concepts (ICT) Stratejisi

✅ **Break of Structure (BOS)** - Piyasa yapısının kırılması
✅ **Change of Character (CHoCH)** - Karakter değişimi
✅ **Order Block** - Bullish & Bearish order block tespiti
✅ **Fair Value Gap (FVG)** - Fiyat boşlukları
✅ **Liquidity Sweep** - Likidite alımı (Equal High/Low, Stop Hunt)
✅ **Optimal Trade Entry (OTE)** - Fibonacci 62%-79% bölgesi
✅ **Kill Zones** - London Open, New York Open, London Close
✅ **Premium & Discount Zones** - Fiyat bölge analizi

### Risk Yönetimi

- 💰 **Dinamik Lot Hesaplama** - Risk % veya sabit lot
- 🛑 **Stop Loss & Take Profit** - Ayarlanabilir
- 📈 **Trailing Stop** - ATR tabanlı
- ⚖️ **Break Even** - Kar oluştuktan sonra otomatik
- 📊 **Kısmi Pozisyon Kapatma** - Belirli kârda
- 📉 **Risk/Ödül Oranı** - Minimum 2:1 önerisi
- 💵 **Günlük Zarar Limiti** - Maksimum günlük kayıp
- 💸 **Günlük Kar Hedefi** - Maksimum günlük kar
- 📌 **Maksimum Açık Pozisyon** - Aynı anda
- 📍 **Maksimum Drawdown** - Hesap koruması
- 💳 **Minimum Hesap Bakiyesi** - Güvenlik

### Filtreler

- 📊 **Spread Filtresi** - Maksimum spread
- 📈 **ATR Volatilite Filtresi** - Minimum hareket
- 📊 **Hacim Filtresi** - Minimum işlem hacmi
- 📉 **EMA Trend Filtresi** - Trend yönü
- 📊 **ADX Trend Gücü** - Minimum trend kuvveti
- 🔔 **RSI Filtresi** - Aşırı alım/satım
- ⏰ **Saatsal Filtreler** - İşlem saatleri
- 🚫 **Hafta Sonu Filtresi** - Cuma-Pazartesi
- 🚫 **Kill Zone Filtresi** - Haberler sırasında

### Sistem Özellikleri

- 🔐 **Magic Number** - Pozisyon takibi
- 🔄 **Retry Mekanizması** - Başarısız siparişleri tekrar dene
- 🛡️ **Trade Context Busy** - Hatası yönetimi
- 📝 **Kapsamlı Logging** - Tüm işlemler kaydedilir
- 🔍 **Hata Yönetimi** - Detaylı hata raporlaması
- ✅ **Backtesting Uyumlu** - Strategy Tester ile çalışır
- 🎨 **Visual Mode** - Grafik görüntüleme
- 📊 **Optimization** - Parametreleri optimize et

---

## 📁 Dosya Yapısı

```
MT5-SmartMoney-EA/
├── Include/
│   ├── Config.mqh              # Tüm konfigürasyonlar & yapılar
│   ├── Logger.mqh              # Loglama sistemi
│   ├── RiskManager.mqh         # Risk yönetimi
│   ├── Indicators.mqh          # İndikatör hesaplamaları
│   ├── Filters.mqh             # Filtreler
│   ├── SmartMoney.mqh          # ICT Stratejisi
│   └── TradeManager.mqh        # Ticaret yönetimi
├── MT5-SmartMoney-EA.mq5       # Ana Expert Advisor
├── README.md                   # Bu dosya
└── LICENSE                     # MIT Lisansı
```

---

## 🚀 Kurulum & Kullanım

### Adım 1: Dosyaları İndir

```bash
git clone https://github.com/uburake/MT5-SmartMoney-EA-.git
```

### Adım 2: MT5'te Yerleştir

1. **Include dosyalarını** → `C:\Users\[Kullanıcı]\AppData\Roaming\MetaQuotes\Terminal\[Terminal ID]\MQL5\Include\`
2. **EA dosyasını** → `C:\Users\[Kullanıcı]\AppData\Roaming\MetaQuotes\Terminal\[Terminal ID]\MQL5\Experts\`

Veya MT5'te **File → Open Data Folder** yaparak otomatik konumu bul.

### Adım 3: EA'yı Derle

```
MT5 → Navigator → Expert Advisors → MT5-SmartMoney-EA.mq5 → Sağ Tık → Compile
```

Veya MetaEditor'da **F7** tuşuna bas.

### Adım 4: Çizelgeye Ekle

1. MT5'te işlem görmek istediğiniz sembolü açın (EUR/USD, GBP/USD vb.)
2. Zaman dilimini seçin (H1, H4, D1 önerişi)
3. **Navigator → Expert Advisors → MT5-SmartMoney-EA** → Çizelgeye sürükle
4. **EA parametrelerini ayarla** (aşağıya bakınız)
5. **OK** butonuna tıkla

---

## ⚙️ Parametreler

### Risk Yönetimi

| Parametre | Varsayılan | Açıklama |
|-----------|-----------|----------|
| RiskMode | RISK_MODE_PERCENT | Sabit Lot veya Risk % |
| FixedLot | 0.1 | Sabit lot miktarı |
| RiskPercent | 1.0 | Hesabın % kaçı riskte |
| MaxDailyLoss | 100.0 | Maksimum günlük zarar (USD) |
| MaxDailyProfit | 300.0 | Maksimum günlük kar (USD) |
| MaxDailyTrades | 5 | Günlük maksimum işlem sayısı |
| MaxOpenPositions | 2 | Aynı anda açık pozisyon |
| StopLossPoints | 50.0 | Stop Loss (pips) |
| TakeProfitPoints | 100.0 | Take Profit (pips) |
| TrailingStopPoints | 30.0 | Trailing Stop (pips) |
| BreakEvenPoints | 20.0 | Break Even (pips) |
| PartialClosePercent | 0.5 | Kısmi kapama % (50%) |
| RiskRewardRatio | 2.0 | Risk/Ödül oranı |
| MaxDrawdownPercent | 10.0 | Maksimum Drawdown % |
| MinAccountBalance | 500.0 | Minimum hesap bakiyesi (USD) |

### Filtreler

| Parametre | Varsayılan | Açıklama |
|-----------|-----------|----------|
| MaxSpread | 3.0 | Maksimum spread (pips) |
| MinVolume | 1000 | Minimum hacim |
| ATRMultiplier | 1.0 | ATR çarpanı |
| EMAPeriod | 20 | EMA periyodu |
| ADXPeriod | 14 | ADX periyodu |
| MinADX | 20.0 | Minimum ADX değeri |
| RSIPeriod | 14 | RSI periyodu |
| RSIOversold | 30.0 | RSI oversold seviyesi |
| RSIOverbought | 70.0 | RSI overbought seviyesi |
| FilterWeekends | true | Hafta sonu filtresi |
| FilterMondayOpen | true | Pazartesi ilk saatleri |
| FilterFridayClose | true | Cuma kapanışı filtresi |
| StartHour | 8 | İşlem başlama saati (UTC) |
| EndHour | 22 | İşlem bitme saati (UTC) |

### Smart Money (ICT)

| Parametre | Varsayılan | Açıklama |
|-----------|-----------|----------|
| FVGSize | 10.0 | FVG boyutu (pips) |
| OrderBlockSensitivity | 0.8 | Order Block hassasiyeti |
| FibonacciLower | 0.62 | Fibonacci alt seviye |
| FibonacciUpper | 0.79 | Fibonacci üst seviye |
| EnableLiquiditySweep | true | Likidite sweep aktif mi |
| EnableOrderBlock | true | Order block aktif mi |
| EnableFVG | true | FVG aktif mi |
| EnableBreaker | true | Breaker block aktif mi |
| EnableMitigation | true | Mitigation aktif mi |
| EnableKillZones | true | Kill zones aktif mi |

### Kill Zone Saatleri (UTC)

| Parametre | Varsayılan | Açıklama |
|-----------|-----------|----------|
| LondonOpenHour | 8 | Londra açılışı saati |
| NewYorkOpenHour | 13 | New York açılışı saati |
| LondonCloseHour | 16 | Londra kapanışı saati |

### Backtesting

| Parametre | Varsayılan | Açıklama |
|-----------|-----------|----------|
| VisualMode | false | Visual mode |
| SlippagePoints | 2 | Slippage (pips) |

---

## 💡 Önerilen Ayarlar

### Başlangıç Kullanıcıları

```
RiskMode: RISK_MODE_PERCENT
RiskPercent: 0.5%
StopLossPoints: 50
TakeProfitPoints: 100
MaxDailyLoss: 100 USD
MaxDailyProfit: 300 USD
MaxOpenPositions: 1
MinADX: 25
TimeFrame: H1
```

### Orta Seviye

```
RiskMode: RISK_MODE_PERCENT
RiskPercent: 1.0%
StopLossPoints: 40
TakeProfitPoints: 100
MaxDailyLoss: 200 USD
MaxDailyProfit: 500 USD
MaxOpenPositions: 2
MinADX: 20
TimeFrame: H4
```

### İleri Seviye

```
RiskMode: RISK_MODE_PERCENT
RiskPercent: 1.5%
StopLossPoints: 30
TakeProfitPoints: 100
MaxDailyLoss: 300 USD
MaxDailyProfit: 1000 USD
MaxOpenPositions: 3
MinADX: 18
TimeFrame: D1
```

---

## 📊 Backtesting (Strategy Tester)

### Backtesting Adımları

1. MT5'te **Görünüm → Strategy Tester** aç (Ctrl+R)
2. **Expert Advisor**: MT5-SmartMoney-EA seç
3. **Symbol**: EUR/USD (örnek)
4. **Timeframe**: H1 (başlangıç için)
5. **Tarih**: Yeterli geçmiş veri seç (minimum 6 ay)
6. **Model**: "Open Prices only" veya "Every tick"
7. **Başlat**: "Start" tuşuna tıkla
8. **Sonuçları inceле**: Raporu kontrol et

### Sonuçları Değerlendirme

- **Profitability Factor**: > 1.5 iyidir
- **Drawdown %**: < 20% ideal
- **Win Rate**: > 50% kabul edilebilir
- **Profit Factor**: > 2.0 harika
- **Total Net Profit**: Pozitif olmalı
- **Recovery Factor**: > 2.0 iyi

---

## 📝 Terminal Logları

EA çalışırken terminal loglarında şöyle şeyler göreceksiniz:

```
========== İŞLEM #1 ==========
Sinyal Tipi: LONG
Giriş Fiyatı: 1.09500
Stop Loss: 1.09450
Take Profit: 1.09600
Lot: 0.25
Risk/Ödül: 2.0
Neden: LONG Signal: BOS + CHoCH + Liquidity Swept + Bullish OB + FVG
Bakiye: 10500.00 USD
Equity: 10520.50 USD
Zaman: 2026.07.26 14:30
================================
```

---

## ⚠️ Önemli Uyarılar

⚠️ **RİSK UYARISI**: Bu EA risk içerir. Geri dönülemez kayıplara yol açabilir.

1. **Küçük hesapla başla** - Minimum $500-1000
2. **Stop Loss kullan** - Hiçbir zaman devre dışı bırakma
3. **Risk yönetimini ayarla** - Günlük limitleri belirle
4. **Backtesting yap** - Live trade'e geçmeden önce
5. **Kontrol et** - İlk haftada sık sık kontrolü yapabilirsin
6. **Leverage dikkat** - Aşırı leverage kullanma
7. **Haberler önce** - Önemli haberler öncesi işlem açma
8. **Gece takibini** - Açık pozisyonu sadece kapat

---

## 🔧 Sorun Giderme

### EA Başlamıyor

**Hata**: "Unauthorized EA"
- ✅ **Çözüm**: Tools → Options → Expert Advisors → "Allow live trading" ve "Allow AlgoTrading" işaretle

**Hata**: "Compile Error"
- ✅ **Çözüm**: Include dosyalarının yolunu kontrol et. Include/ klasörü doğru yerde mi?

### İşlem Açılmıyor

**Problem**: EA aktif ama işlem açılmıyor
- ✅ **Kontrol et**: 
  - Spread filter kontrolü
  - Market açık mı
  - Yeterli bakiye var mı
  - Filtreleri düşür

**Problem**: "Not Enough Money"
- ✅ **Çözüm**: Risk % veya sabit lot değerini düşür

### Garip Davranışlar

**Problem**: Aynı işlem defalarca açılıyor
- ✅ **Çözüm**: EA'yı sil, yeniden derle, MT5'i yeniden başlat

---

## 📚 Kaynaklar

- [MQL5 Dokümantasyon](https://www.mql5.com/en/docs)
- [Smart Money Concepts (YouTube)](https://www.youtube.com/results?search_query=smart+money+concepts+ICT)
- [MetaTrader 5 Tutorial](https://www.metatrader5.com/en/tutorial)
- [Trading Concepts](https://www.investopedia.com/)

---

## 📄 Lisans

MIT License - Detaylar için [LICENSE](LICENSE) dosyasını oku.

---

## 🤝 Katkı

Buglar bildirin veya improvements önerileri gönderin!

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/AmazingFeature`)
3. Commit edin (`git commit -m 'Add some AmazingFeature'`)
4. Push yapın (`git push origin feature/AmazingFeature`)
5. Pull Request açın

---

## 📞 İletişim

**GitHub**: [@uburake](https://github.com/uburake)

---

## ✨ Versiyon Tarihi

### v1.0 (2026-07-26)
- ✅ İlk release
- ✅ Tüm ICT yapıları entegre
- ✅ Risk yönetimi sistemi
- ✅ Modüler kod yapısı
- ✅ Kapsamlı logging

---

## 📌 Not

Bu Expert Advisor eğitim amaçlı oluşturulmuştur. Gerçek ticarette kullanmadan önce kapsamlı testler yapınız.

**Happy Trading! 🚀**