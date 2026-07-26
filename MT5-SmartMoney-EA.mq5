//+------------------------------------------------------------------+
//|                    MT5 Smart Money ICT EA                         |
//|                       Ana Expert Advisor                          |
//|                                                                    |
//| Bu EA tamamen otomatik çalışan, profesyonel seviyede             |
//| Smart Money Concepts (ICT) stratejisini kullanmaktadır.          |
//|                                                                    |
//| Özellikler:                                                       |
//| - Break of Structure (BOS) Tespiti                                |
//| - Change of Character (CHoCH) Analizi                             |
//| - Order Block Tespiti (Bullish/Bearish)                          |
//| - Fair Value Gap (FVG) Tespiti                                    |
//| - Likidite Sweep Analizi                                         |
//| - Kill Zone Filtreleri                                           |
//| - Gelişmiş Risk Yönetimi                                         |
//| - Trailing Stop ve Break Even                                    |
//| - Kısmi Pozisyon Kapatma                                         |
//| - Kapsamlı Loglama Sistemi                                       |
//+------------------------------------------------------------------+

#property copyright "Smart Money Trading"
#property version   "1.0"
#property description "Professional MT5 Expert Advisor - Smart Money ICT Strategy"
#property icon       "Images\\Expert.ico"

// Başlık bilgileri
#property strict

// Tüm modülleri dahil et
#include "Include\\Config.mqh"
#include "Include\\Logger.mqh"
#include "Include\\RiskManager.mqh"
#include "Include\\Indicators.mqh"
#include "Include\\Filters.mqh"
#include "Include\\SmartMoney.mqh"
#include "Include\\TradeManager.mqh"

// ============================================================
// GLOBAL NESNELER
// ============================================================

Logger g_logger;                                              // Loglama sistemi
RiskManager g_riskManager;                                    // Risk yönetimi
Indicators g_indicators;                                      // İndikatörler
Filters g_filters;                                            // Filtreler
SmartMoney g_smartMoney;                                      // Smart Money
TradeManager g_tradeManager;                                  // Ticaret yönetimi

// ============================================================
// DURUMLAR
// ============================================================

bool g_isInitialized = false;                                 // EA başlatıldı mı
datetime g_lastBarTime = 0;                                  // Son bar zamanı
int g_errorCount = 0;                                         // Hata sayısı

// ============================================================
// OnInit - EA BAŞLATILMA
// ============================================================

int OnInit()
{
    Print("\n" + StringFormat("%s v%s - Başlatılıyor...", EA_NAME, EA_VERSION));
    Print("Symbol: " + _Symbol + " | Timeframe: " + IntegerToString(Period()));
    Print("Magic Number: " + IntegerToString(MAGIC_NUMBER));

    // Symbol kontrolü
    if (!SymbolSelect(_Symbol, true))
    {
        g_logger.LogError("Symbol seçilemedi: " + _Symbol);
        return INIT_FAILED;
    }

    // Market açık mı kontrol
    if (!SymbolIsSynchronized(_Symbol))
    {
        g_logger.LogError("Symbol senkronize değil");
        return INIT_FAILED;
    }

    g_isInitialized = true;
    g_logger.LogWarning("EA başarıyla başlatıldı!");

    return INIT_SUCCEEDED;
}

// ============================================================
// OnDeinit - EA KAPATILMA
// ============================================================

void OnDeinit(const int reason)
{
    Print("\nEA kapatılıyor...");
    
    // Tüm pozisyonları kapat
    g_tradeManager.CloseAllPositions("EA Deinitialized");
    
    Print("EA kapatıldı");
}

// ============================================================
// OnTick - HER TİKTE ÇALıŞAN ANA FONKSİYON
// ============================================================

void OnTick()
{
    // EA başlatıldı mı kontrol
    if (!g_isInitialized)
        return;

    // Her bar'da bir kez çalış (Double tick engelle)
    if (g_lastBarTime == iTime(_Symbol, _Period, 0))
        return;

    g_lastBarTime = iTime(_Symbol, _Period, 0);

    try
    {
        // Risk yönetimi istatistiklerini güncelle
        g_riskManager.UpdateDailyStats();

        // Açık pozisyonları yönet
        ManageOpenPositions();

        // Yeni işlem sinyalleri kontrol et
        CheckForTradeSignals();

        // Hata sayısını sıfırla (başarılı tick)
        g_errorCount = 0;
    }
    catch (const int error)
    {
        g_errorCount++;
        g_logger.LogError("OnTick hatası", error);

        // Çok fazla hata oluşursa EA'yı durdur
        if (g_errorCount > 10)
        {
            g_logger.LogError("Çok fazla hata - EA durduruluyor");
            ExpertRemove();
        }
    }
}

// ============================================================
// AÇIK POZİSYONLARI YÖNET
// ============================================================

void ManageOpenPositions()
{
    for (int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if (!PositionSelectByTicket(PositionGetTicket(i)))
            continue;

        // Sadece bu EA'nın pozisyonlarını yönet
        if (PositionGetString(POSITION_SYMBOL) != _Symbol ||
            PositionGetInteger(POSITION_MAGIC) != MAGIC_NUMBER)
            continue;

        ulong ticket = PositionGetTicket(i);
        ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
        double entryPrice = PositionGetDouble(POSITION_PRICE_OPEN);
        double currentProfit = PositionGetDouble(POSITION_PROFIT);

        // Break Even uygula
        if (currentProfit > (BreakEvenPoints * SymbolInfoDouble(_Symbol, SYMBOL_POINT) * 
            PositionGetDouble(POSITION_VOLUME) * SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE)))
        {
            g_tradeManager.MoveStopLossToBreakEven(ticket, BreakEvenPoints);
        }

        // Trailing Stop uygula
        g_tradeManager.ApplyTrailingStop(ticket, TrailingStopPoints);

        // Ters sinyal oluştu mu kontrol
        CheckReverseSignal(ticket, posType);
    }
}

// ============================================================
// TERS SİNYAL KONTROL
// ============================================================

void CheckReverseSignal(ulong ticket, ENUM_POSITION_TYPE currentPosType)
{
    // LONG pozisyonda SHORT sinyal oluştu mu
    if (currentPosType == POSITION_TYPE_BUY)
    {
        if (IsShortSignal())
        {
            g_tradeManager.ClosePosition(ticket, "Ters SHORT sinyal");
            return;
        }
    }
    // SHORT pozisyonda LONG sinyal oluştu mu
    else if (currentPosType == POSITION_TYPE_SELL)
    {
        if (IsLongSignal())
        {
            g_tradeManager.ClosePosition(ticket, "Ters LONG sinyal");
            return;
        }
    }
}

// ============================================================
// TICARET SİNYALLERİNİ KONTROL ET
// ============================================================

void CheckForTradeSignals()
{
    // Filtreleri kontrol et
    if (!g_filters.CheckAllFilters())
        return;

    // Açık pozisyon sayısını kontrol et
    if (g_riskManager.GetOpenPositionCount() >= MaxOpenPositions)
        return;

    // Risk yönetimi kontrollerini yap
    if (g_riskManager.IsDailyLossLimitExceeded() ||
        g_riskManager.IsDailyProfitReached() ||
        g_riskManager.IsDailyTradeCountExceeded() ||
        g_riskManager.IsDrawdownExceeded() ||
        !g_riskManager.IsAccountBalanceSufficient())
    {
        return;
    }

    // LONG sinyali kontrol et
    if (IsLongSignal())
    {
        TradeSignal signal = GenerateLongSignal();
        if (signal.SignalType == SIGNAL_BUY)
        {
            if (g_tradeManager.OpenBuyOrder(signal))
            {
                g_riskManager.IncrementDailyTradeCount();
            }
        }
    }
    // SHORT sinyali kontrol et
    else if (IsShortSignal())
    {
        TradeSignal signal = GenerateShortSignal();
        if (signal.SignalType == SIGNAL_SELL)
        {
            if (g_tradeManager.OpenSellOrder(signal))
            {
                g_riskManager.IncrementDailyTradeCount();
            }
        }
    }
}

// ============================================================
// LONG SİNYALİ KONTROL
// ============================================================

bool IsLongSignal()
{
    // EMA trend filtresi
    double close = g_indicators.GetClose(0);
    double ema = g_indicators.GetEMA(0);

    if (close <= ema)
        return false;

    // ADX trend gücü
    if (!g_filters.CheckADXStrengthFilter())
        return false;

    // Break of Structure
    if (!g_smartMoney.DetectBreaOfStructure(50))
        return false;

    // Change of Character
    if (!g_smartMoney.DetectChangeOfCharacter(20))
        return false;

    // Likidite Sweep
    LiquidityInfo liq = g_smartMoney.DetectLiquiditySweep(50);
    if (!liq.Swept)
        return false;

    // Order Block
    OrderBlockInfo ob = g_smartMoney.DetectBullishOrderBlock(100);
    if (!ob.IsValid)
        return false;

    // FVG
    FVGInfo fvg = g_smartMoney.DetectBullishFVG();
    if (!fvg.IsValid)
        return false;

    // RSI filtresi
    if (!g_filters.CheckRSIFilter(SIGNAL_BUY))
        return false;

    return true;
}

// ============================================================
// SHORT SİNYALİ KONTROL
// ============================================================

bool IsShortSignal()
{
    // EMA trend filtresi
    double close = g_indicators.GetClose(0);
    double ema = g_indicators.GetEMA(0);

    if (close >= ema)
        return false;

    // ADX trend gücü
    if (!g_filters.CheckADXStrengthFilter())
        return false;

    // Break of Structure
    if (!g_smartMoney.DetectBreaOfStructure(50))
        return false;

    // Change of Character
    if (!g_smartMoney.DetectChangeOfCharacter(20))
        return false;

    // Likidite Sweep
    LiquidityInfo liq = g_smartMoney.DetectLiquiditySweep(50);
    if (!liq.Swept)
        return false;

    // Order Block
    OrderBlockInfo ob = g_smartMoney.DetectBearishOrderBlock(100);
    if (!ob.IsValid)
        return false;

    // FVG
    FVGInfo fvg = g_smartMoney.DetectBearishFVG();
    if (!fvg.IsValid)
        return false;

    // RSI filtresi
    if (!g_filters.CheckRSIFilter(SIGNAL_SELL))
        return false;

    return true;
}

// ============================================================
// LONG SİNYAL OLUŞTUR
// ============================================================

TradeSignal GenerateLongSignal()
{
    TradeSignal signal;
    signal.SignalType = SIGNAL_BUY;
    signal.SignalTime = TimeCurrent();

    double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    signal.EntryPrice = ask;

    // Stop Loss ve Take Profit hesapla
    double sl, tp;
    g_riskManager.CalculateStopAndProfit(SIGNAL_BUY, signal.EntryPrice, sl, tp);
    signal.StopLoss = sl;
    signal.TakeProfit = tp;

    // Lot hesapla
    double slPoints = MathAbs(signal.EntryPrice - signal.StopLoss) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    signal.Lot = g_riskManager.CalculateOptimalLot(slPoints, signal.EntryPrice, SYMBOL_TRADE_TICK_TYPE_BUY);

    signal.Reason = "LONG Signal: BOS + CHoCH + Liquidity Swept + Bullish OB + FVG";

    return signal;
}

// ============================================================
// SHORT SİNYAL OLUŞTUR
// ============================================================

TradeSignal GenerateShortSignal()
{
    TradeSignal signal;
    signal.SignalType = SIGNAL_SELL;
    signal.SignalTime = TimeCurrent();

    double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    signal.EntryPrice = bid;

    // Stop Loss ve Take Profit hesapla
    double sl, tp;
    g_riskManager.CalculateStopAndProfit(SIGNAL_SELL, signal.EntryPrice, sl, tp);
    signal.StopLoss = sl;
    signal.TakeProfit = tp;

    // Lot hesapla
    double slPoints = MathAbs(signal.StopLoss - signal.EntryPrice) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    signal.Lot = g_riskManager.CalculateOptimalLot(slPoints, signal.EntryPrice, SYMBOL_TRADE_TICK_TYPE_SELL);

    signal.Reason = "SHORT Signal: BOS + CHoCH + Liquidity Swept + Bearish OB + FVG";

    return signal;
}

// ============================================================
// OnStart - BACKTESTING
// ============================================================

void OnStart()
{
    // Backtesting için OnInit'i çağır
    OnInit();
}

// ============================================================
// SONUÇ
// ============================================================

/*
 EXPERT ADVISOR ÖZELLİKLERİ:
 
 ✓ Break of Structure (BOS) Tespiti
 ✓ Change of Character (CHoCH) Analizi
 ✓ Bullish & Bearish Order Block Tespiti
 ✓ Fair Value Gap (FVG) Tespiti
 ✓ Likidite Sweep Analizi
 ✓ Optimal Trade Entry (OTE) Bölgesi
 ✓ Kill Zone Filtreleri (London, NY, Close)
 ✓ Gelişmiş Risk Yönetimi
 ✓ Dinamik Lot Hesaplama
 ✓ Trailing Stop
 ✓ Break Even
 ✓ Kısmi Pozisyon Kapatma
 ✓ Spread Filtresi
 ✓ ATR Volatilite Filtresi
 ✓ ADX Trend Gücü Filtresi
 ✓ EMA Trend Filtresi
 ✓ RSI Filtresi
 ✓ Saatsal Filtreler
 ✓ Maksimum Günlük Zarar Limiti
 ✓ Maksimum Günlük Kar Hedefi
 ✓ Maksimum Günlük İşlem Sayısı
 ✓ Maksimum Açık Pozisyon
 ✓ Maksimum Drawdown Limiti
 ✓ Minimum Hesap Bakiyesi Kontrolü
 ✓ Hata Yönetimi & Retry Mekanizması
 ✓ Kapsamlı Loglama Sistemi
 ✓ SOLID Prensiplerine Uygun Modüler Kod
 ✓ Backtesting Uyumluluğu
 ✓ Tüm Parametreler İnput Olarak Ayarlanabilir
 
 KULLANIM:
 
 1. MT5 Platformında bu EA'yı açın
 2. Tercih ettiğiniz sembol (EUR/USD, GBP/USD vb.) seçin
 3. Zaman dilimini ayarlayın (H1, H4, D1 önerilir)
 4. Giriş ayarlarını yapılandırın (Risk %, Lot, Stop Loss, vb.)
 5. Strategy Tester'da backtest yapın
 6. Sonuçlar uygunsa live trade'e geçin
 
 NOT: Riskinizi yönetin, stop loss'u her zaman kullanın!
*/