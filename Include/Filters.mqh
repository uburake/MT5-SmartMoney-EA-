//+------------------------------------------------------------------+
//|                    MT5 Smart Money ICT EA                         |
//|                      Filtreler                                    |
//+------------------------------------------------------------------+
#property copyright "Smart Money Trading"
#property version   "1.0"
#property strict

#ifndef __FILTERS_MQH__
#define __FILTERS_MQH__

#include "Config.mqh"
#include "Indicators.mqh"
#include "Logger.mqh"

// ============================================================
// FİLTRE SINIFI
// ============================================================

class Filters
{
private:
    Indicators m_indicators;                                  // İndikatörler
    Logger m_logger;                                          // Logger

public:
    Filters() {}
    ~Filters() {}

    // ============================================================
    // SPREAD FİLTRESİ
    // ============================================================
    bool CheckSpreadFilter()
    {
        double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
        double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
        double spread = (ask - bid) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);

        if (spread > MaxSpread)
        {
            m_logger.LogWarning(StringFormat("Spread filtresi başarısız: %.1f pips (Max: %.1f pips)", spread, MaxSpread));
            return false;
        }

        return true;
    }

    // ============================================================
    // VOLATİLİTE FİLTRESİ (ATR)
    // ============================================================
    bool CheckVolatilityFilter()
    {
        double atr = m_indicators.GetATR(0) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);
        double minATR = 10.0 * ATRMultiplier;

        if (atr < minATR)
        {
            m_logger.LogWarning(StringFormat("ATR filtresi başarısız: %.2f pips (Min: %.2f pips)", atr, minATR));
            return false;
        }

        return true;
    }

    // ============================================================
    // HACIM FİLTRESİ
    // ============================================================
    bool CheckVolumeFilter()
    {
        long volume = m_indicators.GetVolume(0);

        if (volume < (long)MinVolume)
        {
            m_logger.LogWarning(StringFormat("Hacim filtresi başarısız: %I64d (Min: %.0f)", volume, MinVolume));
            return false;
        }

        return true;
    }

    // ============================================================
    // EMA TREND FİLTRESİ
    // ============================================================
    ENUM_MARKET_STRUCTURE CheckEMATrendFilter()
    {
        double close = m_indicators.GetClose(0);
        double ema = m_indicators.GetEMA(0);

        if (close > ema)
            return STRUCTURE_UPTREND;
        else if (close < ema)
            return STRUCTURE_DOWNTREND;
        else
            return STRUCTURE_NEUTRAL;
    }

    // ============================================================
    // ADX TREND GÜCÜ FİLTRESİ
    // ============================================================
    bool CheckADXStrengthFilter()
    {
        double adx = m_indicators.GetADX(0);

        if (adx < MinADX)
        {
            m_logger.LogWarning(StringFormat("ADX filtresi başarısız: %.2f (Min: %.2f)", adx, MinADX));
            return false;
        }

        return true;
    }

    // ============================================================
    // RSI FİLTRESİ
    // ============================================================
    bool CheckRSIFilter(ENUM_SIGNAL_TYPE signalType)
    {
        double rsi = m_indicators.GetRSI(0);

        if (signalType == SIGNAL_BUY)
        {
            if (rsi >= RSIOverbought)
            {
                m_logger.LogWarning(StringFormat("RSI filtresi başarısız (LONG): %.2f (Max: %.2f)", rsi, RSIOverbought));
                return false;
            }
        }
        else if (signalType == SIGNAL_SELL)
        {
            if (rsi <= RSIOversold)
            {
                m_logger.LogWarning(StringFormat("RSI filtresi başarısız (SHORT): %.2f (Min: %.2f)", rsi, RSIOversold));
                return false;
            }
        }

        return true;
    }

    // ============================================================
    // SAATSAL FİLTRELER
    // ============================================================
    bool CheckTimeFilters()
    {
        int dayOfWeek = TimeDayOfWeek(TimeCurrent());
        int hour = TimeHour(TimeCurrent());

        // Hafta sonu kontrolü
        if (FilterWeekends && (dayOfWeek == 0 || dayOfWeek == 6))
        {
            m_logger.LogWarning("Hafta sonu işlem açılmıyor");
            return false;
        }

        // Pazartesi ilk saatleri kontrolü
        if (FilterMondayOpen && dayOfWeek == 1 && hour < StartHour)
        {
            m_logger.LogWarning("Pazartesi ilk saatlerde işlem açılmıyor");
            return false;
        }

        // Cuma kapanışı kontrolü
        if (FilterFridayClose && dayOfWeek == 5 && hour >= EndHour)
        {
            m_logger.LogWarning("Cuma kapanışına yakın yeni işlem açılmıyor");
            return false;
        }

        // Saatler kontrolü
        if (hour < StartHour || hour >= EndHour)
        {
            m_logger.LogWarning(StringFormat("İşlem saatleri dışında: %02d:00 (Saatler: %02d:00 - %02d:00)", hour, StartHour, EndHour));
            return false;
        }

        return true;
    }

    // ============================================================
    // KILL ZONE KONTROL
    // ============================================================
    bool IsInKillZone()
    {
        if (!EnableKillZones)
            return false;

        int hour = TimeHour(TimeCurrent());

        // Londra açılışı
        if (hour == LondonOpenHour)
            return true;

        // New York açılışı
        if (hour == NewYorkOpenHour)
            return true;

        // Londra kapanışı
        if (hour == LondonCloseHour)
            return true;

        return false;
    }

    // ============================================================
    // TÜM FİLTRELERİ KONTROL ET
    // ============================================================
    bool CheckAllFilters(ENUM_SIGNAL_TYPE signalType = SIGNAL_NONE)
    {
        // Spread filtresi
        if (!CheckSpreadFilter())
            return false;

        // Volatilite filtresi
        if (!CheckVolatilityFilter())
            return false;

        // Hacim filtresi
        if (!CheckVolumeFilter())
            return false;

        // ADX filtresi
        if (!CheckADXStrengthFilter())
            return false;

        // Zaman filtreleri
        if (!CheckTimeFilters())
            return false;

        // Kill zone kontrolü
        if (IsInKillZone())
        {
            m_logger.LogWarning("Kill Zone içinde - İşlem açılmıyor");
            return false;
        }

        // RSI filtresi (sinyal türü verilmişse)
        if (signalType != SIGNAL_NONE)
        {
            if (!CheckRSIFilter(signalType))
                return false;
        }

        return true;
    }
};

#endif