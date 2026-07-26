//+------------------------------------------------------------------+
//|                    MT5 Smart Money ICT EA                         |
//|                      İndikatörler                                 |
//+------------------------------------------------------------------+
#property copyright "Smart Money Trading"
#property version   "1.0"
#property strict

#ifndef __INDICATORS_MQH__
#define __INDICATORS_MQH__

#include "Config.mqh"

// ============================================================
// İNDİKATÖRLER SINIFI
// ============================================================

class Indicators
{
private:
    int m_emaHandle;                                         // EMA handle
    int m_atrHandle;                                         // ATR handle
    int m_adxHandle;                                         // ADX handle
    int m_rsiHandle;                                         // RSI handle

public:
    Indicators()
    {
        // İndikatör handle'larını oluştur
        m_emaHandle = iMA(_Symbol, _Period, EMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
        m_atrHandle = iATR(_Symbol, _Period, 14);
        m_adxHandle = iADX(_Symbol, _Period, ADXPeriod);
        m_rsiHandle = iRSI(_Symbol, _Period, RSIPeriod, PRICE_CLOSE);

        if (m_emaHandle == INVALID_HANDLE || m_atrHandle == INVALID_HANDLE ||
            m_adxHandle == INVALID_HANDLE || m_rsiHandle == INVALID_HANDLE)
        {
            Print("Hata: İndikatör handle'ları oluşturulamadı");
        }
    }

    ~Indicators()
    {
        // Handle'ları serbest bırak
        if (m_emaHandle != INVALID_HANDLE) ReleasedHandle(m_emaHandle);
        if (m_atrHandle != INVALID_HANDLE) ReleasedHandle(m_atrHandle);
        if (m_adxHandle != INVALID_HANDLE) ReleasedHandle(m_adxHandle);
        if (m_rsiHandle != INVALID_HANDLE) ReleasedHandle(m_rsiHandle);
    }

    // ============================================================
    // EMA DEĞERİNİ AL
    // ============================================================
    double GetEMA(int shift = 0)
    {
        double emaBuffer[];
        ArraySetAsSeries(emaBuffer, true);
        
        if (CopyBuffer(m_emaHandle, 0, shift, 1, emaBuffer) <= 0)
            return 0;

        return emaBuffer[0];
    }

    // ============================================================
    // ATR DEĞERİNİ AL
    // ============================================================
    double GetATR(int shift = 0)
    {
        double atrBuffer[];
        ArraySetAsSeries(atrBuffer, true);
        
        if (CopyBuffer(m_atrHandle, 0, shift, 1, atrBuffer) <= 0)
            return 0;

        return atrBuffer[0];
    }

    // ============================================================
    // ADX DEĞERİNİ AL
    // ============================================================
    double GetADX(int shift = 0)
    {
        double adxBuffer[];
        ArraySetAsSeries(adxBuffer, true);
        
        if (CopyBuffer(m_adxHandle, 0, shift, 1, adxBuffer) <= 0)
            return 0;

        return adxBuffer[0];
    }

    // ============================================================
    // RSI DEĞERİNİ AL
    // ============================================================
    double GetRSI(int shift = 0)
    {
        double rsiBuffer[];
        ArraySetAsSeries(rsiBuffer, true);
        
        if (CopyBuffer(m_rsiHandle, 0, shift, 1, rsiBuffer) <= 0)
            return 0;

        return rsiBuffer[0];
    }

    // ============================================================
    // ATR VOLATILITE FİLTRESİ
    // ============================================================
    bool IsATRVolatileEnough(double minATR = 10.0)
    {
        double atr = GetATR(0) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);
        return atr >= minATR;
    }

    // ============================================================
    // ADX TREND GÜCÜ KONTROL
    // ============================================================
    bool IsADXStrong(double minADXValue = 20.0)
    {
        double adx = GetADX(0);
        return adx >= minADXValue;
    }

    // ============================================================
    // RSI AŞIRI ALIM/SATIM KONTROL
    // ============================================================
    bool IsRSIOversold(double oversoldLevel = 30.0)
    {
        double rsi = GetRSI(0);
        return rsi <= oversoldLevel;
    }

    bool IsRSIOverbought(double overboughtLevel = 70.0)
    {
        double rsi = GetRSI(0);
        return rsi >= overboughtLevel;
    }

    // ============================================================
    // KAPANIŞI AL
    // ============================================================
    double GetClose(int shift = 0)
    {
        return iClose(_Symbol, _Period, shift);
    }

    // ============================================================
    // AÇILIŞ DEĞERİNİ AL
    // ============================================================
    double GetOpen(int shift = 0)
    {
        return iOpen(_Symbol, _Period, shift);
    }

    // ============================================================
    // YÜKSEK DEĞERİNİ AL
    // ============================================================
    double GetHigh(int shift = 0)
    {
        return iHigh(_Symbol, _Period, shift);
    }

    // ============================================================
    // ALÇAK DEĞERİNİ AL
    // ============================================================
    double GetLow(int shift = 0)
    {
        return iLow(_Symbol, _Period, shift);
    }

    // ============================================================
    // HACIM AL
    // ============================================================
    long GetVolume(int shift = 0)
    {
        return iVolume(_Symbol, _Period, shift);
    }

    // ============================================================
    // HANDLE'I SERBEST BIRAK
    // ============================================================
    void ReleasedHandle(int handle)
    {
        if (handle != INVALID_HANDLE)
            IndicatorRelease(handle);
    }
};

#endif