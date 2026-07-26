//+------------------------------------------------------------------+
//|                    MT5 Smart Money ICT EA                         |
//|                      Loglama Sistemi                              |
//+------------------------------------------------------------------+
#property copyright "Smart Money Trading"
#property version   "1.0"
#property strict

#ifndef __LOGGER_MQH__
#define __LOGGER_MQH__

#include "Config.mqh"

// ============================================================
// LOGGER SINIFI
// ============================================================

class Logger
{
private:
    string m_logBuffer;                                       // Log buffer
    int m_tradeCounter;                                       // İşlem sayacı

public:
    Logger() : m_tradeCounter(0) {}                           // Constructor
    ~Logger() {}                                              // Destructor

    // ============================================================
    // İŞLEM LOG'U YAZDIR
    // ============================================================
    void LogTrade(TradeSignal &signal, double balance, double equity)
    {
        m_tradeCounter++;
        string signalText = (signal.SignalType == SIGNAL_BUY) ? "LONG" : "SHORT";
        
        PrintFormat("\n========== İŞLEM #%d ==========", m_tradeCounter);
        PrintFormat("Sinyal Tipi: %s", signalText);
        PrintFormat("Giriş Fiyatı: %.5f", signal.EntryPrice);
        PrintFormat("Stop Loss: %.5f", signal.StopLoss);
        PrintFormat("Take Profit: %.5f", signal.TakeProfit);
        PrintFormat("Lot: %.2f", signal.Lot);
        PrintFormat("Risk/Ödül: %.2f", (MathAbs(signal.TakeProfit - signal.EntryPrice) / MathAbs(signal.EntryPrice - signal.StopLoss)));
        PrintFormat("Neden: %s", signal.Reason);
        PrintFormat("Bakiye: %.2f USD", balance);
        PrintFormat("Equity: %.2f USD", equity);
        PrintFormat("Zaman: %s", TimeToString(signal.SignalTime, TIME_DATE|TIME_MINUTES));
        PrintFormat("================================\n");
    }

    // ============================================================
    // MARKET YAPISI LOG'U
    // ============================================================
    void LogMarketStructure(MarketStructure &structure)
    {
        string trendText;
        if (structure.Trend == STRUCTURE_UPTREND)
            trendText = "YÜKSELIŞ";
        else if (structure.Trend == STRUCTURE_DOWNTREND)
            trendText = "DÜŞÜŞ";
        else
            trendText = "NÖTR";

        PrintFormat("\n--- Market Yapısı ---");
        PrintFormat("Trend: %s", trendText);
        PrintFormat("Yüksek: %.5f | Alçak: %.5f", structure.HighestHigh, structure.LowestLow);
        PrintFormat("BOS Doğrulandı: %s", (structure.BosConfirmed ? "EVET" : "HAYIR"));
        PrintFormat("CHoCH Doğrulandı: %s", (structure.ChochConfirmed ? "EVET" : "HAYIR"));
    }

    // ============================================================
    // SINYAL DETAYLARI LOG'U
    // ============================================================
    void LogSignalDetails(
        ENUM_SIGNAL_TYPE signalType,
        bool bosPresent,
        bool chochPresent,
        bool liquiditySwept,
        ENUM_ORDER_BLOCK_TYPE obType,
        bool fvgPresent,
        double atr,
        double spread,
        double rsi)
    {
        string typeText = (signalType == SIGNAL_BUY) ? "LONG" : "SHORT";
        
        PrintFormat("\n--- Sinyal Detayları [%s] ---", typeText);
        PrintFormat("BOS Mevcut: %s", (bosPresent ? "EVET" : "HAYIR"));
        PrintFormat("CHoCH Mevcut: %s", (chochPresent ? "EVET" : "HAYIR"));
        PrintFormat("Likidite Swept: %s", (liquiditySwept ? "EVET" : "HAYIR"));
        PrintFormat("Order Block: %s", (obType != OB_NONE ? "EVET" : "HAYIR"));
        PrintFormat("FVG Mevcut: %s", (fvgPresent ? "EVET" : "HAYIR"));
        PrintFormat("ATR: %.5f | Spread: %.1f pips | RSI: %.2f");
    }

    // ============================================================
    // HATA LOG'U
    // ============================================================
    void LogError(string errorMessage, int errorCode = 0)
    {
        PrintFormat("\n[HATA] %s", errorMessage);
        if (errorCode != 0)
            PrintFormat("Hata Kodu: %d - %s", errorCode, GetErrorDescription(errorCode));
        PrintFormat("Zaman: %s", TimeToString(TimeCurrent(), TIME_DATE|TIME_MINUTES));
    }

    // ============================================================
    // UYARI LOG'U
    // ============================================================
    void LogWarning(string warningMessage)
    {
        PrintFormat("[UYARI] %s", warningMessage);
    }

    // ============================================================
    // DURUM LOG'U
    // ============================================================
    void LogStatus(double balance, double equity, int openPositions, double dailyProfit, double dailyLoss)
    {
        PrintFormat("\n--- Hesap Durumu ---");
        PrintFormat("Bakiye: %.2f USD", balance);
        PrintFormat("Equity: %.2f USD", equity);
        PrintFormat("Açık Pozisyonlar: %d", openPositions);
        PrintFormat("Günlük Kâr: %.2f USD | Günlük Zarar: %.2f USD", dailyProfit, dailyLoss);
        PrintFormat("Net Günlük P/L: %.2f USD", dailyProfit - dailyLoss);
    }

    // ============================================================
    // POZİSYON KAPAMA LOG'U
    // ============================================================
    void LogPositionClose(ulong ticket, double closePrice, double profit, string reason)
    {
        PrintFormat("\n--- Pozisyon Kapatıldı ---");
        PrintFormat("Ticket: %I64u", ticket);
        PrintFormat("Kapanış Fiyatı: %.5f", closePrice);
        PrintFormat("Kâr/Zarar: %.2f USD", profit);
        PrintFormat("Neden: %s", reason);
    }

    // ============================================================
    // HATA AÇIKLAMASI AL
    // ============================================================
    string GetErrorDescription(int errorCode)
    {
        switch(errorCode)
        {
            case 0: return "Hata Yok";
            case 128: return "Trade Context Busy";
            case 129: return "Invalid Order";
            case 130: return "Invalid Trade Volume";
            case 131: return "Invalid Price";
            case 132: return "Invalid Stops";
            case 133: return "Trade Disabled";
            case 134: return "Market Closed";
            case 135: return "Not Enough Money";
            case 138: return "Requote";
            case 141: return "Too Many Requests";
            case 145: return "Modification Denied";
            case 146: return "Trade Context Busy Again";
            case 147: return "Trade Timeout";
            case 148: return "Invalid Order Type";
            case 149: return "Trade Volume is too small";
            case 150: return "Trade Volume is too large";
            case 151: return "Unknown symbol";
            case 152: return "Wrong commission type";
            case 153: return "Wrong commission value";
            default: return "Bilinmeyen Hata";
        }
    }
};

#endif