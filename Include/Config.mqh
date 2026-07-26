//+------------------------------------------------------------------+
//|                    MT5 Smart Money ICT EA                         |
//|                         Konfigürasyon                             |
//+------------------------------------------------------------------+
#property copyright "Smart Money Trading"
#property version   "1.0"
#property strict

#ifndef __CONFIG_MQH__
#define __CONFIG_MQH__

// ============================================================
// RİSK YÖNETİMİ PARAMETRELERİ
// ============================================================

input group "=== RİSK YÖNETİMİ ===";
input ENUM_RISK_MODE RiskMode = RISK_MODE_PERCENT;           // Risk modu
input double FixedLot = 0.1;                                  // Sabit lot
input double RiskPercent = 1.0;                               // Risk yüzdesi
input double MaxDailyLoss = 100.0;                            // Günlük max zarar (USD)
input double MaxDailyProfit = 300.0;                          // Günlük max kar (USD)
input int MaxDailyTrades = 5;                                 // Günlük max işlem sayısı
input int MaxOpenPositions = 2;                               // Max açık pozisyon
input double StopLossPoints = 50.0;                           // Stop Loss (pips)
input double TakeProfitPoints = 100.0;                        // Take Profit (pips)
input double TrailingStopPoints = 30.0;                       // Trailing Stop (pips)
input double BreakEvenPoints = 20.0;                          // Break Even (pips)
input double PartialClosePercent = 0.5;                       // Kısmi kapat %
input double RiskRewardRatio = 2.0;                           // Risk/Ödül oranı
input double MaxDrawdownPercent = 10.0;                       // Max Drawdown %
input double MinAccountBalance = 500.0;                       // Min hesap bakiyesi (USD)

// ============================================================
// FİLTRE PARAMETRELERİ
// ============================================================

input group "=== FİLTRELER ===";
input double MaxSpread = 3.0;                                 // Max spread (pips)
input double MinVolume = 1000;                                // Min hacim
input double ATRMultiplier = 1.0;                             // ATR çarpanı
input int EMAPeriod = 20;                                     // EMA periyodu
input int ADXPeriod = 14;                                     // ADX periyodu
input double MinADX = 20.0;                                   // Min ADX değeri
input int RSIPeriod = 14;                                     // RSI periyodu
input double RSIOversold = 30.0;                              // RSI oversold
input double RSIOverbought = 70.0;                            // RSI overbought
input bool FilterWeekends = true;                             // Hafta sonu filtresi
input bool FilterMondayOpen = true;                           // Pazartesi ilk saatleri
input bool FilterFridayClose = true;                          // Cuma kapanışı filtresi
input int StartHour = 8;                                      // İşlem başlangıç saati
input int EndHour = 22;                                       // İşlem bitiş saati

// ============================================================
// SMART MONEY CONCEPTS PARAMETRELERİ
// ============================================================

input group "=== SMART MONEY (ICT) ===";
input double FVGSize = 10.0;                                  // FVG boyutu (pips)
input double OrderBlockSensitivity = 0.8;                     // Order Block hassasiyeti
input double FibonacciLower = 0.62;                           // Fibonacci alt (62%)
input double FibonacciUpper = 0.79;                           // Fibonacci üst (79%)
input bool EnableLiquiditySweep = true;                       // Likidite sweep
input bool EnableOrderBlock = true;                           // Order block
input bool EnableFVG = true;                                  // FVG
input bool EnableBreaker = true;                              // Breaker block
input bool EnableMitigation = true;                           // Mitigation block
input bool EnableKillZones = true;                            // Kill zones

// ============================================================
// KILL ZONE SAATLERİ (UTC)
// ============================================================

input group "=== KILL ZONE SAATLERİ ===";
input int LondonOpenHour = 8;                                 // Londra açılış
input int NewYorkOpenHour = 13;                               // New York açılış
input int LondonCloseHour = 16;                               // Londra kapanış

// ============================================================
// BACKTESTING PARAMETRELERİ
// ============================================================

input group "=== BACKTESTING ===";
input bool VisualMode = false;                                // Visual mode
input int SlippagePoints = 2;                                 // Slippage (pips)

// ============================================================
// ENUM TANIMLARI
// ============================================================

enum ENUM_RISK_MODE
{
  RISK_MODE_FIXED = 0,                                        // Sabit lot
  RISK_MODE_PERCENT = 1                                       // Risk yüzdesi
};

enum ENUM_SIGNAL_TYPE
{
  SIGNAL_NONE = 0,
  SIGNAL_BUY = 1,
  SIGNAL_SELL = 2
};

enum ENUM_MARKET_STRUCTURE
{
  STRUCTURE_UPTREND = 1,
  STRUCTURE_DOWNTREND = -1,
  STRUCTURE_NEUTRAL = 0
};

enum ENUM_LIQUIDITY_TYPE
{
  LIQUIDITY_NONE = 0,
  LIQUIDITY_EQUAL_HIGH = 1,
  LIQUIDITY_EQUAL_LOW = 2,
  LIQUIDITY_STOP_HUNT = 3
};

enum ENUM_ORDER_BLOCK_TYPE
{
  OB_NONE = 0,
  OB_BULLISH = 1,
  OB_BEARISH = 2
};

// ============================================================
// MAGIC NUMBER
// ============================================================

const int MAGIC_NUMBER = 202607261;                           // EA Magic Number
const string EA_NAME = "MT5 Smart Money ICT EA";
const string EA_VERSION = "1.0";

// ============================================================
// YAPI TANIMLARI (Structures)
// ============================================================

// İşlem bilgileri yapısı
struct TradeSignal
{
  ENUM_SIGNAL_TYPE SignalType;                                // Sinyal tipi
  double EntryPrice;                                          // Giriş fiyatı
  double StopLoss;                                            // Stop loss
  double TakeProfit;                                          // Take profit
  double Lot;                                                 // Lot miktarı
  string Reason;                                              // İşlem nedeni
  datetime SignalTime;                                        // Sinyal zamanı
};

// Market yapısı bilgileri
struct MarketStructure
{
  ENUM_MARKET_STRUCTURE Trend;                                // Trend yönü
  double HighestHigh;                                         // Kat seviyesi
  double LowestLow;                                           // Taban seviyesi
  bool BosConfirmed;                                          // BOS doğrulandı
  bool ChochConfirmed;                                        // CHoCH doğrulandı
  datetime StructureTime;                                     // Yapı zamanı
};

// Order Block bilgileri
struct OrderBlockInfo
{
  ENUM_ORDER_BLOCK_TYPE BlockType;                            // Block tipi
  double BlockHigh;                                           // Block üst
  double BlockLow;                                            // Block alt
  int FormationBar;                                           // Oluştuğu bar
  bool IsValid;                                               // Geçerli mi
  double MitigationPrice;                                     // Mitigation fiyatı
};

// Fair Value Gap bilgileri
struct FVGInfo
{
  bool IsBullish;                                             // Bullish mi
  double GapHigh;                                             // Gap üst
  double GapLow;                                              // Gap alt
  int FormationBar;                                           // Oluştuğu bar
  bool IsValid;                                               // Geçerli mi
  double MitigationPrice;                                     // Mitigation fiyatı
};

// Likidite bilgileri
struct LiquidityInfo
{
  ENUM_LIQUIDITY_TYPE LiquidityType;                          // Likidite tipi
  double Level;                                               // Likidite seviyesi
  bool Swept;                                                 // Swept mi
  int SweptBar;                                               // Swept olduğu bar
  datetime SweptTime;                                         // Swept zamanı
};

// İşlem yönetimi bilgileri
struct PositionManagement
{
  ulong TicketNumber;                                         // Pozisyon ticket
  double EntryPrice;                                          // Giriş fiyatı
  double CurrentStopLoss;                                     // Mevcut SL
  double CurrentTakeProfit;                                   // Mevcut TP
  bool BreakEvenMoved;                                        // BE taşındı mı
  bool PartialClosed;                                         // Kısmi kapatıldı mı
  double RemainingLot;                                        // Kalan lot
  datetime OpenTime;                                          // Açılış zamanı
};

#endif