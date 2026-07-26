//+------------------------------------------------------------------+
//|                    MT5 Smart Money ICT EA                         |
//|                      Risk Yönetimi                                |
//+------------------------------------------------------------------+
#property copyright "Smart Money Trading"
#property version   "1.0"
#property strict

#ifndef __RISKMANAGER_MQH__
#define __RISKMANAGER_MQH__

#include "Config.mqh"
#include "Logger.mqh"

// ============================================================
// RISK MANAGER SINIFI
// ============================================================

class RiskManager
{
private:
    double m_accountBalance;                                  // Hesap bakiyesi
    double m_accountEquity;                                   // Hesap equity'si
    double m_dailyProfit;                                     // Günlük kâr
    double m_dailyLoss;                                       // Günlük zarar
    int m_dailyTradeCount;                                    // Günlük işlem sayısı
    datetime m_lastResetTime;                                 // Son sıfırlama zamanı
    Logger m_logger;                                          // Logger nesnesi

public:
    RiskManager() : m_dailyProfit(0), m_dailyLoss(0), 
                    m_dailyTradeCount(0), m_lastResetTime(TimeCurrent()) {}
    ~RiskManager() {}

    // ============================================================
    // GÜNLÜK İSTATİSTİKLERİ GÜNCELLE
    // ============================================================
    void UpdateDailyStats()
    {
        // Günlük sıfırlama kontrolü (Pazartesi 00:00 UTC)
        if (TimeCurrent() - m_lastResetTime > 86400)
        {
            ResetDailyStats();
        }

        m_accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);
        m_accountEquity = AccountInfoDouble(ACCOUNT_EQUITY);
    }

    // ============================================================
    // GÜNLÜK İSTATİSTİKLERİ SIFIRLA
    // ============================================================
    void ResetDailyStats()
    {
        m_dailyProfit = 0;
        m_dailyLoss = 0;
        m_dailyTradeCount = 0;
        m_lastResetTime = TimeCurrent();
        m_logger.LogWarning("Günlük istatistikler sıfırlandı");
    }

    // ============================================================
    // OPTIMAL LOT HESAPLA
    // ============================================================
    double CalculateOptimalLot(double stopLossPoints, double entryPrice, ENUM_SYMBOL_TRADE_TICK_TYPE tickType)
    {
        // Risk modu kontrolü
        if (RiskMode == RISK_MODE_FIXED)
        {
            return FixedLot;
        }

        // Risk yüzdesine göre lot hesapla
        double risk = m_accountBalance * (RiskPercent / 100.0);
        double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
        double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
        
        if (tickSize <= 0 || tickValue <= 0)
        {
            m_logger.LogError("Tick bilgisi alınamadı");
            return FixedLot;
        }

        // Lot hesaplaması
        double pipsValue = (stopLossPoints * tickValue) / tickSize;
        double lot = risk / pipsValue;

        // Minimum ve maksimum lot kontrolü
        double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
        double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
        double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

        lot = MathMax(minLot, MathMin(lot, maxLot));
        lot = MathRound(lot / lotStep) * lotStep;

        return lot;
    }

    // ============================================================
    // GÜNLÜK ZARAR LİMİTİ KONTROL
    // ============================================================
    bool IsDailyLossLimitExceeded()
    {
        return m_dailyLoss >= MaxDailyLoss;
    }

    // ============================================================
    // GÜNLÜK KAR HEDEFİ KONTROL
    // ============================================================
    bool IsDailyProfitReached()
    {
        return m_dailyProfit >= MaxDailyProfit;
    }

    // ============================================================
    // GÜNLÜK İŞLEM SAYISI KONTROL
    // ============================================================
    bool IsDailyTradeCountExceeded()
    {
        return m_dailyTradeCount >= MaxDailyTrades;
    }

    // ============================================================
    // DRAWDOWN KONTROL
    // ============================================================
    bool IsDrawdownExceeded()
    {
        double maxDrawdown = m_accountBalance * (MaxDrawdownPercent / 100.0);
        double currentDrawdown = m_accountBalance - m_accountEquity;
        
        return currentDrawdown >= maxDrawdown;
    }

    // ============================================================
    // HESAP BAKİYESİ KONTROL
    // ============================================================
    bool IsAccountBalanceSufficient()
    {
        return m_accountBalance >= MinAccountBalance;
    }

    // ============================================================
    // AÇIK POZİSYON SAYISINI AL
    // ============================================================
    int GetOpenPositionCount()
    {
        int count = 0;
        for (int i = 0; i < PositionsTotal(); i++)
        {
            if (PositionSelectByTicket(PositionGetTicket(i)))
            {
                if (PositionGetString(POSITION_SYMBOL) == _Symbol &&
                    PositionGetInteger(POSITION_MAGIC) == MAGIC_NUMBER)
                {
                    count++;
                }
            }
        }
        return count;
    }

    // ============================================================
    // AÇIK POZİSYON SAYISI KONTROL
    // ============================================================
    bool CanOpenNewPosition()
    {
        return GetOpenPositionCount() < MaxOpenPositions;
    }

    // ============================================================
    // SPREAD KONTROL
    // ============================================================
    bool IsSpreadAcceptable()
    {
        double spread = (SymbolInfoDouble(_Symbol, SYMBOL_ASK) - SymbolInfoDouble(_Symbol, SYMBOL_BID)) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);
        return spread <= MaxSpread;
    }

    // ============================================================
    // IŞLEM SAAT FİLTRESİ
    // ============================================================
    bool IsTradeTimeAllowed()
    {
        if (!FilterWeekends)
            return true;

        int dayOfWeek = TimeDayOfWeek(TimeCurrent());
        int hour = TimeHour(TimeCurrent());

        // Hafta sonu kontrolü
        if (dayOfWeek == 0 || dayOfWeek == 6)
            return false;

        // Pazartesi ilk saatleri kontrolü
        if (FilterMondayOpen && dayOfWeek == 1 && hour < StartHour)
            return false;

        // Cuma kapanışı kontrolü
        if (FilterFridayClose && dayOfWeek == 5 && hour >= EndHour)
            return false;

        // Saatler kontrolü
        return (hour >= StartHour && hour < EndHour);
    }

    // ============================================================
    // STOP LOSS VE TAKE PROFIT AYARLA
    // ============================================================
    void CalculateStopAndProfit(ENUM_SIGNAL_TYPE signalType, 
                                double entryPrice,
                                double &outStopLoss,
                                double &outTakeProfit)
    {
        double stopLossDistance = StopLossPoints * SymbolInfoDouble(_Symbol, SYMBOL_POINT);
        double takeProfitDistance = TakeProfitPoints * SymbolInfoDouble(_Symbol, SYMBOL_POINT);

        if (signalType == SIGNAL_BUY)
        {
            outStopLoss = entryPrice - stopLossDistance;
            outTakeProfit = entryPrice + takeProfitDistance;
        }
        else
        {
            outStopLoss = entryPrice + stopLossDistance;
            outTakeProfit = entryPrice - takeProfitDistance;
        }
    }

    // ============================================================
    // GÜNLÜK KAR/ZARAR GÜNCELLE
    // ============================================================
    void UpdateDailyProfitLoss(double profitLoss)
    {
        if (profitLoss > 0)
            m_dailyProfit += profitLoss;
        else
            m_dailyLoss += MathAbs(profitLoss);
    }

    // ============================================================
    // GÜNLÜK İŞLEM SAYISINI ARTIR
    // ============================================================
    void IncrementDailyTradeCount()
    {
        m_dailyTradeCount++;
    }

    // ============================================================
    // GETTER METODLARı
    // ============================================================
    double GetAccountBalance() const { return m_accountBalance; }
    double GetAccountEquity() const { return m_accountEquity; }
    double GetDailyProfit() const { return m_dailyProfit; }
    double GetDailyLoss() const { return m_dailyLoss; }
    int GetDailyTradeCount() const { return m_dailyTradeCount; }
};

#endif