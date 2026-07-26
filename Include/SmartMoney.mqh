//+------------------------------------------------------------------+
//|                    MT5 Smart Money ICT EA                         |
//|                   Smart Money Concepts (ICT)                      |
//+------------------------------------------------------------------+
#property copyright "Smart Money Trading"
#property version   "1.0"
#property strict

#ifndef __SMARTMONEY_MQH__
#define __SMARTMONEY_MQH__

#include "Config.mqh"
#include "Indicators.mqh"
#include "Logger.mqh"

// ============================================================
// SMART MONEY SINIFI
// ============================================================

class SmartMoney
{
private:
    Indicators m_indicators;                                  // İndikatörler
    Logger m_logger;                                          // Logger
    MarketStructure m_structure;                              // Market yapısı
    OrderBlockInfo m_lastOrderBlock;                          // Son order block
    FVGInfo m_lastFVG;                                        // Son FVG
    LiquidityInfo m_liquidity;                                // Likidite bilgisi

public:
    SmartMoney() {}
    ~SmartMoney() {}

    // ============================================================
    // BREAK OF STRUCTURE (BOS) TESPITI
    // ============================================================
    bool DetectBreaOfStructure(int lookbackBars = 50)
    {
        double close = m_indicators.GetClose(0);
        double highestHigh = iHighest(_Symbol, _Period, MODE_HIGH, lookbackBars, 1);
        double lowestLow = iLowest(_Symbol, _Period, MODE_LOW, lookbackBars, 1);

        m_structure.HighestHigh = m_indicators.GetHigh(highestHigh);
        m_structure.LowestLow = m_indicators.GetLow(lowestLow);

        // Yükseliş trendinde BOS (kapanış önceki highest high'ı kırması)
        if (m_structure.Trend == STRUCTURE_UPTREND)
        {
            if (close > m_structure.HighestHigh)
            {
                m_structure.BosConfirmed = true;
                m_logger.LogWarning("BOS Tespit Edildi (BULLISH)");
                return true;
            }
        }
        // Düşüş trendinde BOS (kapanış önceki lowest low'ı kırması)
        else if (m_structure.Trend == STRUCTURE_DOWNTREND)
        {
            if (close < m_structure.LowestLow)
            {
                m_structure.BosConfirmed = true;
                m_logger.LogWarning("BOS Tespit Edildi (BEARISH)");
                return true;
            }
        }

        return false;
    }

    // ============================================================
    // CHANGE OF CHARACTER (CHoCH) TESPITI
    // ============================================================
    bool DetectChangeOfCharacter(int lookbackBars = 20)
    {
        // Son üç mumun yönü kontrol et
        double close0 = m_indicators.GetClose(0);
        double close1 = m_indicators.GetClose(1);
        double close2 = m_indicators.GetClose(2);
        double close3 = m_indicators.GetClose(3);

        // Yükseliş CHoCH: Baş aşağı düşüş sonra yükseliş
        if (close3 < close2 && close2 > close1 && close1 < close0)
        {
            m_structure.ChochConfirmed = true;
            m_structure.Trend = STRUCTURE_UPTREND;
            m_logger.LogWarning("CHoCH Tespit Edildi (BULLISH)");
            return true;
        }

        // Düşüş CHoCH: Baş aşağı yükseliş sonra düşüş
        if (close3 > close2 && close2 < close1 && close1 > close0)
        {
            m_structure.ChochConfirmed = true;
            m_structure.Trend = STRUCTURE_DOWNTREND;
            m_logger.LogWarning("CHoCH Tespit Edildi (BEARISH)");
            return true;
        }

        return false;
    }

    // ============================================================
    // BULLISH ORDER BLOCK TESPITI
    // ============================================================
    OrderBlockInfo DetectBullishOrderBlock(int lookbackBars = 100)
    {
        OrderBlockInfo ob;
        ob.BlockType = OB_NONE;
        ob.IsValid = false;

        if (!EnableOrderBlock)
            return ob;

        // En son düşüşte yüksek volatilite olan mum bul
        for (int i = 5; i < lookbackBars; i++)
        {
            double high = m_indicators.GetHigh(i);
            double low = m_indicators.GetLow(i);
            double close = m_indicators.GetClose(i);
            double open = m_indicators.GetOpen(i);

            // Güçlü momentum mumu (büyük vücut)
            double bodySize = MathAbs(close - open);
            double wickSize = high - low;

            if (bodySize > (wickSize * OrderBlockSensitivity) && close < open)
            {
                // Sonraki mumlar daha yüksek
                if (m_indicators.GetClose(i - 1) > high)
                {
                    ob.BlockType = OB_BULLISH;
                    ob.BlockHigh = high;
                    ob.BlockLow = low;
                    ob.FormationBar = i;
                    ob.IsValid = true;
                    m_logger.LogWarning("Bullish Order Block Tespit Edildi");
                    break;
                }
            }
        }

        m_lastOrderBlock = ob;
        return ob;
    }

    // ============================================================
    // BEARISH ORDER BLOCK TESPITI
    // ============================================================
    OrderBlockInfo DetectBearishOrderBlock(int lookbackBars = 100)
    {
        OrderBlockInfo ob;
        ob.BlockType = OB_NONE;
        ob.IsValid = false;

        if (!EnableOrderBlock)
            return ob;

        // En son yükselişte yüksek volatilite olan mum bul
        for (int i = 5; i < lookbackBars; i++)
        {
            double high = m_indicators.GetHigh(i);
            double low = m_indicators.GetLow(i);
            double close = m_indicators.GetClose(i);
            double open = m_indicators.GetOpen(i);

            // Güçlü momentum mumu (büyük vücut)
            double bodySize = MathAbs(close - open);
            double wickSize = high - low;

            if (bodySize > (wickSize * OrderBlockSensitivity) && close > open)
            {
                // Sonraki mumlar daha düşük
                if (m_indicators.GetClose(i - 1) < low)
                {
                    ob.BlockType = OB_BEARISH;
                    ob.BlockHigh = high;
                    ob.BlockLow = low;
                    ob.FormationBar = i;
                    ob.IsValid = true;
                    m_logger.LogWarning("Bearish Order Block Tespit Edildi");
                    break;
                }
            }
        }

        m_lastOrderBlock = ob;
        return ob;
    }

    // ============================================================
    // BULLISH FAIR VALUE GAP (FVG) TESPITI
    // ============================================================
    FVGInfo DetectBullishFVG()
    {
        FVGInfo fvg;
        fvg.IsBullish = true;
        fvg.IsValid = false;

        if (!EnableFVG)
            return fvg;

        // Son 3 mumdan FVG bul
        double high0 = m_indicators.GetHigh(0);
        double low0 = m_indicators.GetLow(0);
        double high1 = m_indicators.GetHigh(1);
        double low1 = m_indicators.GetLow(1);
        double high2 = m_indicators.GetHigh(2);
        double low2 = m_indicators.GetLow(2);

        // Bullish FVG: mum 2'nin high < mum 0'ın low
        if (high2 < low0)
        {
            double gapSize = (low0 - high2) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);

            if (gapSize >= FVGSize)
            {
                fvg.IsBullish = true;
                fvg.GapHigh = low0;
                fvg.GapLow = high2;
                fvg.IsValid = true;
                m_logger.LogWarning(StringFormat("Bullish FVG Tespit Edildi (Gap: %.1f pips)", gapSize));
            }
        }

        m_lastFVG = fvg;
        return fvg;
    }

    // ============================================================
    // BEARISH FAIR VALUE GAP (FVG) TESPITI
    // ============================================================
    FVGInfo DetectBearishFVG()
    {
        FVGInfo fvg;
        fvg.IsBullish = false;
        fvg.IsValid = false;

        if (!EnableFVG)
            return fvg;

        // Son 3 mumdan FVG bul
        double high0 = m_indicators.GetHigh(0);
        double low0 = m_indicators.GetLow(0);
        double high1 = m_indicators.GetHigh(1);
        double low1 = m_indicators.GetLow(1);
        double high2 = m_indicators.GetHigh(2);
        double low2 = m_indicators.GetLow(2);

        // Bearish FVG: mum 2'nin low > mum 0'ın high
        if (low2 > high0)
        {
            double gapSize = (low2 - high0) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);

            if (gapSize >= FVGSize)
            {
                fvg.IsBullish = false;
                fvg.GapHigh = low2;
                fvg.GapLow = high0;
                fvg.IsValid = true;
                m_logger.LogWarning(StringFormat("Bearish FVG Tespit Edildi (Gap: %.1f pips)", gapSize));
            }
        }

        m_lastFVG = fvg;
        return fvg;
    }

    // ============================================================
    // LİKİDİTE SWEEP TESPITI
    // ============================================================
    LiquidityInfo DetectLiquiditySweep(int lookbackBars = 50)
    {
        LiquidityInfo liq;
        liq.LiquidityType = LIQUIDITY_NONE;
        liq.Swept = false;

        if (!EnableLiquiditySweep)
            return liq;

        // En son highest high bul (yüksek likidite)
        int highestIndex = iHighest(_Symbol, _Period, MODE_HIGH, lookbackBars, 1);
        double highestLevel = m_indicators.GetHigh(highestIndex);

        // En son lowest low bul (düşük likidite)
        int lowestIndex = iLowest(_Symbol, _Period, MODE_LOW, lookbackBars, 1);
        double lowestLevel = m_indicators.GetLow(lowestIndex);

        double currentPrice = m_indicators.GetClose(0);

        // Equal High Sweep
        if (currentPrice >= highestLevel && m_indicators.GetClose(1) < highestLevel)
        {
            liq.LiquidityType = LIQUIDITY_EQUAL_HIGH;
            liq.Level = highestLevel;
            liq.Swept = true;
            liq.SweptBar = 0;
            liq.SweptTime = TimeCurrent();
            m_logger.LogWarning("Equal High Liquidity Sweep Tespit Edildi");
        }

        // Equal Low Sweep
        if (currentPrice <= lowestLevel && m_indicators.GetClose(1) > lowestLevel)
        {
            liq.LiquidityType = LIQUIDITY_EQUAL_LOW;
            liq.Level = lowestLevel;
            liq.Swept = true;
            liq.SweptBar = 0;
            liq.SweptTime = TimeCurrent();
            m_logger.LogWarning("Equal Low Liquidity Sweep Tespit Edildi");
        }

        m_liquidity = liq;
        return liq;
    }

    // ============================================================
    // OPTİMAL TRADE ENTRY (OTE) BÖLGESİ HESAPLA
    // ============================================================
    double CalculateOTE(double swingHigh, double swingLow)
    {
        // Fibonacci 62%-79% bölgesinin orta noktası
        double range = swingHigh - swingLow;
        double midpoint = swingLow + (range * 0.705); // (0.62 + 0.79) / 2

        return midpoint;
    }

    // ============================================================
    // PREMIUM/DISCOUNT BÖLGESİ KONTROL
    // ============================================================
    bool IsInPremiumZone(double price, double referenceHigh, double referenceLow)
    {
        // Premium: reference high'ın üstünde
        return price > referenceHigh;
    }

    bool IsInDiscountZone(double price, double referenceHigh, double referenceLow)
    {
        // Discount: reference low'ın altında
        return price < referenceLow;
    }

    // ============================================================
    // BREAKEr BLOCK TESPITI
    // ============================================================
    OrderBlockInfo DetectBreakerBlock(int lookbackBars = 100)
    {
        OrderBlockInfo breaker;
        breaker.BlockType = OB_NONE;
        breaker.IsValid = false;

        if (!EnableBreaker)
            return breaker;

        // Breaker block = Order block'in yeni high/low'u kırması
        OrderBlockInfo ob = GetLastOrderBlock();

        if (ob.IsValid)
        {
            double currentHigh = m_indicators.GetHigh(0);
            double currentLow = m_indicators.GetLow(0);

            if (ob.BlockType == OB_BULLISH && currentHigh > ob.BlockHigh)
            {
                breaker.BlockType = OB_BULLISH;
                breaker.BlockHigh = currentHigh;
                breaker.BlockLow = ob.BlockHigh;
                breaker.IsValid = true;
                m_logger.LogWarning("Bullish Breaker Block Tespit Edildi");
            }
            else if (ob.BlockType == OB_BEARISH && currentLow < ob.BlockLow)
            {
                breaker.BlockType = OB_BEARISH;
                breaker.BlockHigh = ob.BlockLow;
                breaker.BlockLow = currentLow;
                breaker.IsValid = true;
                m_logger.LogWarning("Bearish Breaker Block Tespit Edildi");
            }
        }

        return breaker;
    }

    // ============================================================
    // MİTİGATION BLOCK TESPITI
    // ============================================================
    double CalculateMitigationLevel(OrderBlockInfo &ob)
    {
        // Mitigation = Order block'in orta noktası
        return (ob.BlockHigh + ob.BlockLow) / 2.0;
    }

    // ============================================================
    // GETTER METODLARI
    // ============================================================
    MarketStructure GetMarketStructure() const { return m_structure; }
    OrderBlockInfo GetLastOrderBlock() const { return m_lastOrderBlock; }
    FVGInfo GetLastFVG() const { return m_lastFVG; }
    LiquidityInfo GetLiquidity() const { return m_liquidity; }

    // ============================================================
    // MARKET YAPI GÜNCELLE
    // ============================================================
    void UpdateMarketStructure(ENUM_MARKET_STRUCTURE trend)
    {
        m_structure.Trend = trend;
        m_structure.StructureTime = TimeCurrent();
    }
};

#endif