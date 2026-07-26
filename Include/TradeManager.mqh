//+------------------------------------------------------------------+
//|                    MT5 Smart Money ICT EA                         |
//|                    Ticaret Yönetimi                               |
//+------------------------------------------------------------------+
#property copyright "Smart Money Trading"
#property version   "1.0"
#property strict

#ifndef __TRADEMANAGER_MQH__
#define __TRADEMANAGER_MQH__

#include "Config.mqh"
#include "RiskManager.mqh"
#include "Logger.mqh"
#include <Trade\Trade.mqh>

// ============================================================
// TRADE MANAGER SINIFI
// ============================================================

class TradeManager
{
private:
    CTrade m_trade;                                           // Trade nesnesi
    RiskManager m_riskManager;                                // Risk yöneticisi
    Logger m_logger;                                          // Logger
    ulong m_lastOrderTicket;                                  // Son sipariş ticket
    datetime m_lastOrderTime;                                 // Son sipariş zamanı
    bool m_orderInProgress;                                   // Sipariş devam ediyor mu

public:
    TradeManager() : m_lastOrderTicket(0), m_orderInProgress(false) 
    {
        m_trade.SetDeviationInPoints(SlippagePoints);
        m_trade.SetAsyncMode(false);
    }
    ~TradeManager() {}

    // ============================================================
    // LONG POZİSYON AÇ
    // ============================================================
    bool OpenBuyOrder(TradeSignal &signal)
    {
        if (!CheckOrderPrerequisites())
            return false;

        // Double order engelle
        if (IsLastOrderTooRecent())
        {
            m_logger.LogWarning("Çok yakın zamanda sipariş açıldı - Bekleyiniz");
            return false;
        }

        // Yeniden deneme mekanizması
        for (int i = 0; i < 3; i++)
        {
            m_trade.SetMagicNumber(MAGIC_NUMBER);
            m_trade.SetDeviationInPoints(SlippagePoints);

            if (m_trade.Buy(signal.Lot, _Symbol, signal.EntryPrice, signal.StopLoss, signal.TakeProfit))
            {
                m_lastOrderTicket = m_trade.ResultOrder();
                m_lastOrderTime = TimeCurrent();
                m_orderInProgress = false;

                m_logger.LogTrade(signal, 
                    m_riskManager.GetAccountBalance(), 
                    m_riskManager.GetAccountEquity());

                return true;
            }
            else
            {
                int error = GetLastError();
                m_logger.LogError("LONG sipariş açılamadı", error);
                
                // Trade Context Busy hatası
                if (error == 128 || error == 146)
                {
                    Sleep(500);
                    continue;
                }
                else
                {
                    break;
                }
            }
        }

        return false;
    }

    // ============================================================
    // SHORT POZİSYON AÇ
    // ============================================================
    bool OpenSellOrder(TradeSignal &signal)
    {
        if (!CheckOrderPrerequisites())
            return false;

        // Double order engelle
        if (IsLastOrderTooRecent())
        {
            m_logger.LogWarning("Çok yakın zamanda sipariş açıldı - Bekleyiniz");
            return false;
        }

        // Yeniden deneme mekanizması
        for (int i = 0; i < 3; i++)
        {
            m_trade.SetMagicNumber(MAGIC_NUMBER);
            m_trade.SetDeviationInPoints(SlippagePoints);

            if (m_trade.Sell(signal.Lot, _Symbol, signal.EntryPrice, signal.StopLoss, signal.TakeProfit))
            {
                m_lastOrderTicket = m_trade.ResultOrder();
                m_lastOrderTime = TimeCurrent();
                m_orderInProgress = false;

                m_logger.LogTrade(signal, 
                    m_riskManager.GetAccountBalance(), 
                    m_riskManager.GetAccountEquity());

                return true;
            }
            else
            {
                int error = GetLastError();
                m_logger.LogError("SHORT sipariş açılamadı", error);
                
                // Trade Context Busy hatası
                if (error == 128 || error == 146)
                {
                    Sleep(500);
                    continue;
                }
                else
                {
                    break;
                }
            }
        }

        return false;
    }

    // ============================================================
    // POZİSYON KAPAT
    // ============================================================
    bool ClosePosition(ulong ticket, string reason)
    {
        if (!PositionSelectByTicket(ticket))
        {
            m_logger.LogError("Pozisyon bulunamadı: " + IntegerToString(ticket));
            return false;
        }

        double closePrice = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) 
            ? SymbolInfoDouble(_Symbol, SYMBOL_BID)
            : SymbolInfoDouble(_Symbol, SYMBOL_ASK);

        // Yeniden deneme mekanizması
        for (int i = 0; i < 3; i++)
        {
            m_trade.SetMagicNumber(MAGIC_NUMBER);

            if (m_trade.PositionClose(ticket))
            {
                double profit = PositionGetDouble(POSITION_PROFIT);
                m_logger.LogPositionClose(ticket, closePrice, profit, reason);
                m_riskManager.UpdateDailyProfitLoss(profit);
                return true;
            }
            else
            {
                int error = GetLastError();
                m_logger.LogError("Pozisyon kapatanamadı", error);
                
                if (error == 128 || error == 146)
                {
                    Sleep(500);
                    continue;
                }
                else
                {
                    break;
                }
            }
        }

        return false;
    }

    // ============================================================
    // STOP LOSS'U BREAK EVEN'A TAŞI
    // ============================================================
    bool MoveStopLossToBreakEven(ulong ticket, double breakEvenPoints)
    {
        if (!PositionSelectByTicket(ticket))
            return false;

        double entryPrice = PositionGetDouble(POSITION_PRICE_OPEN);
        double currentSL = PositionGetDouble(POSITION_SL);
        ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
        double breakEvenDistance = breakEvenPoints * SymbolInfoDouble(_Symbol, SYMBOL_POINT);

        double newSL = 0;

        if (posType == POSITION_TYPE_BUY)
        {
            newSL = entryPrice + breakEvenDistance;
            if (newSL > currentSL)
            {
                m_trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP));
                m_logger.LogWarning(StringFormat("Break Even Aktif: SL = %.5f", newSL));
                return true;
            }
        }
        else if (posType == POSITION_TYPE_SELL)
        {
            newSL = entryPrice - breakEvenDistance;
            if (newSL < currentSL)
            {
                m_trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP));
                m_logger.LogWarning(StringFormat("Break Even Aktif: SL = %.5f", newSL));
                return true;
            }
        }

        return false;
    }

    // ============================================================
    // TRAILING STOP UYGULA
    // ============================================================
    bool ApplyTrailingStop(ulong ticket, double trailingStopPoints)
    {
        if (!PositionSelectByTicket(ticket))
            return false;

        double entryPrice = PositionGetDouble(POSITION_PRICE_OPEN);
        double currentPrice = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) 
            ? SymbolInfoDouble(_Symbol, SYMBOL_BID)
            : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
        double currentSL = PositionGetDouble(POSITION_SL);
        ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
        double trailingDistance = trailingStopPoints * SymbolInfoDouble(_Symbol, SYMBOL_POINT);

        double newSL = 0;

        if (posType == POSITION_TYPE_BUY)
        {
            newSL = currentPrice - trailingDistance;
            if (newSL > currentSL)
            {
                m_trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP));
                return true;
            }
        }
        else if (posType == POSITION_TYPE_SELL)
        {
            newSL = currentPrice + trailingDistance;
            if (newSL < currentSL)
            {
                m_trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP));
                return true;
            }
        }

        return false;
    }

    // ============================================================
    // KISMI POZİSYON KAPAT
    // ============================================================
    bool PartialClosePosition(ulong ticket, double partialPercent)
    {
        if (!PositionSelectByTicket(ticket))
            return false;

        double volume = PositionGetDouble(POSITION_VOLUME);
        double partialVolume = volume * partialPercent;

        // Minimum lot kontrol
        double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
        if (partialVolume < minLot)
            return false;

        m_trade.SetMagicNumber(MAGIC_NUMBER);
        
        if (m_trade.PositionClosePartial(ticket, partialVolume))
        {
            m_logger.LogWarning(StringFormat("Kısmi kapama: %.2f lot", partialVolume));
            return true;
        }

        return false;
    }

    // ============================================================
    // TÜM AÇIK POZİSYONLARI KAPAT
    // ============================================================
    void CloseAllPositions(string reason = "EA Kapatıyor")
    {
        for (int i = PositionsTotal() - 1; i >= 0; i--)
        {
            ulong ticket = PositionGetTicket(i);
            if (PositionSelectByTicket(ticket))
            {
                if (PositionGetString(POSITION_SYMBOL) == _Symbol &&
                    PositionGetInteger(POSITION_MAGIC) == MAGIC_NUMBER)
                {
                    ClosePosition(ticket, reason);
                }
            }
        }
    }

    // ============================================================
    // AÇIK POZİSYON BILGİSİ AL
    // ============================================================
    bool GetOpenPositionInfo(ulong ticket, PositionManagement &posInfo)
    {
        if (!PositionSelectByTicket(ticket))
            return false;

        posInfo.TicketNumber = ticket;
        posInfo.EntryPrice = PositionGetDouble(POSITION_PRICE_OPEN);
        posInfo.CurrentStopLoss = PositionGetDouble(POSITION_SL);
        posInfo.CurrentTakeProfit = PositionGetDouble(POSITION_TP);
        posInfo.RemainingLot = PositionGetDouble(POSITION_VOLUME);
        posInfo.OpenTime = (datetime)PositionGetInteger(POSITION_TIME);

        return true;
    }

    // ============================================================
    // SİPARİŞ ÖNKOŞULLARI KONTROL
    // ============================================================
    bool CheckOrderPrerequisites()
    {
        // Spread kontrol
        double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
        double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
        double spread = (ask - bid) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);

        if (spread > MaxSpread)
        {
            m_logger.LogWarning(StringFormat("Spread çok yüksek: %.1f pips", spread));
            return false;
        }

        // Günlük zarar limiti kontrol
        if (m_riskManager.IsDailyLossLimitExceeded())
        {
            m_logger.LogWarning("Günlük zarar limiti aşıldı");
            return false;
        }

        // Günlük kar hedefi kontrol
        if (m_riskManager.IsDailyProfitReached())
        {
            m_logger.LogWarning("Günlük kar hedefi ulaşıldı");
            return false;
        }

        // Günlük işlem sayısı kontrol
        if (m_riskManager.IsDailyTradeCountExceeded())
        {
            m_logger.LogWarning("Günlük işlem sayısı sınırı aşıldı");
            return false;
        }

        // Drawdown kontrol
        if (m_riskManager.IsDrawdownExceeded())
        {
            m_logger.LogWarning("Maksimum Drawdown aşıldı");
            return false;
        }

        // Hesap bakiyesi kontrol
        if (!m_riskManager.IsAccountBalanceSufficient())
        {
            m_logger.LogWarning("Hesap bakiyesi yetersiz");
            return false;
        }

        return true;
    }

    // ============================================================
    // SON SİPARİŞ ÇOK YAKINDA MI
    // ============================================================
    bool IsLastOrderTooRecent(int secondsThreshold = 5)
    {
        return (TimeCurrent() - m_lastOrderTime) < secondsThreshold;
    }

    // ============================================================
    // GETTER METODLARI
    // ============================================================
    ulong GetLastOrderTicket() const { return m_lastOrderTicket; }
    RiskManager& GetRiskManager() { return m_riskManager; }
};

#endif