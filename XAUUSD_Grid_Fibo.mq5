//+------------------------------------------------------------------+
//|                                              XAUUSD_Grid_Fibo.mq5 |
//|                                                                    |
//|  Indicador exclusivo para XAUUSD                                   |
//|  - Linhas horizontais a cada $50                                   |
//|  - Fibonacci (0%,25%,50%,75%,100%) entre cada nível                |
//+------------------------------------------------------------------+
#property copyright "Custom"
#property version   "1.20"
#property indicator_chart_window
#property indicator_plots 0

//--- Enum de cores para dropdown
enum ENUM_CORES
{
   COR_GREEN       = 0,  // Verde
   COR_LIME        = 1,  // Verde Limão
   COR_DARKGREEN   = 2,  // Verde Escuro
   COR_RED         = 3,  // Vermelho
   COR_CRIMSON     = 4,  // Carmesim
   COR_BLUE        = 5,  // Azul
   COR_DODGERBLUE  = 6,  // Azul Dodger
   COR_ROYALBLUE   = 7,  // Azul Royal
   COR_GOLD        = 8,  // Dourado
   COR_YELLOW      = 9,  // Amarelo
   COR_ORANGE      = 10, // Laranja
   COR_WHITE       = 11, // Branco
   COR_SILVER      = 12, // Prata
   COR_GRAY        = 13, // Cinza
   COR_MAGENTA     = 14, // Magenta
   COR_PURPLE      = 15, // Roxo
   COR_CYAN        = 16, // Ciano
   COR_CORAL       = 17, // Coral
   COR_KHAKI       = 18, // Khaki
   COR_TOMATO      = 19, // Tomate
};

//--- Inputs
input group "=== Grade Principal ==="
input double            InpInterval    = 50.0;           // Intervalo de preço ($)
input double            InpPriceMin    = 2500.0;         // Preço mínimo da grade
input double            InpPriceMax    = 4500.0;         // Preço máximo da grade
input bool              InpShowLabels  = true;           // Mostrar labels de preço
input int               InpLabelBars   = 20;             // Distância do label (barras à frente)

input group "=== Linhas Principais ($50) ==="
input ENUM_CORES        InpGridColorE  = COR_GREEN;      // Cor
input ENUM_LINE_STYLE   InpGridStyle   = STYLE_SOLID;    // Estilo
input int               InpGridWidth   = 1;              // Espessura

input group "=== Fibonacci 25% ==="
input ENUM_CORES        InpFibo25ColorE = COR_DODGERBLUE; // Cor 25%
input ENUM_LINE_STYLE   InpFibo25Style  = STYLE_DOT;      // Estilo 25%
input int               InpFibo25Width  = 1;               // Espessura 25%

input group "=== Fibonacci 50% ==="
input ENUM_CORES        InpFibo50ColorE = COR_GOLD;       // Cor 50%
input ENUM_LINE_STYLE   InpFibo50Style  = STYLE_DOT;      // Estilo 50%
input int               InpFibo50Width  = 1;               // Espessura 50%

input group "=== Fibonacci 75% ==="
input ENUM_CORES        InpFibo75ColorE = COR_DODGERBLUE; // Cor 75%
input ENUM_LINE_STYLE   InpFibo75Style  = STYLE_DOT;      // Estilo 75%
input int               InpFibo75Width  = 1;               // Espessura 75%

//+------------------------------------------------------------------+
//| Variáveis globais                                                   |
//+------------------------------------------------------------------+
const string PREFIX = "XAUUSD_GF_";
color GridColor, Fibo25Color, Fibo50Color, Fibo75Color;

//+------------------------------------------------------------------+
//| Converte enum para color                                           |
//+------------------------------------------------------------------+
color EnumToColor(ENUM_CORES c)
{
   switch(c)
   {
      case COR_GREEN:      return(clrGreen);
      case COR_LIME:       return(clrLime);
      case COR_DARKGREEN:  return(clrDarkGreen);
      case COR_RED:        return(clrRed);
      case COR_CRIMSON:    return(clrCrimson);
      case COR_BLUE:       return(clrBlue);
      case COR_DODGERBLUE: return(clrDodgerBlue);
      case COR_ROYALBLUE:  return(clrRoyalBlue);
      case COR_GOLD:       return(clrGold);
      case COR_YELLOW:     return(clrYellow);
      case COR_ORANGE:     return(clrOrange);
      case COR_WHITE:      return(clrWhite);
      case COR_SILVER:     return(clrSilver);
      case COR_GRAY:       return(clrGray);
      case COR_MAGENTA:    return(clrMagenta);
      case COR_PURPLE:     return(clrPurple);
      case COR_CYAN:       return(clrCyan);
      case COR_CORAL:      return(clrCoral);
      case COR_KHAKI:      return(clrKhaki);
      case COR_TOMATO:     return(clrTomato);
      default:             return(clrWhite);
   }
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                           |
//+------------------------------------------------------------------+
int OnInit()
{
   string sym = Symbol();
   if(StringFind(sym, "XAUUSD") < 0 && StringFind(sym, "GOLD") < 0)
   {
      Print("Este indicador é exclusivo para XAUUSD/GOLD. Símbolo atual: ", sym);
      return(INIT_FAILED);
   }

   GridColor   = EnumToColor(InpGridColorE);
   Fibo25Color = EnumToColor(InpFibo25ColorE);
   Fibo50Color = EnumToColor(InpFibo50ColorE);
   Fibo75Color = EnumToColor(InpFibo75ColorE);

   DrawAllLevels();
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization                                   |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, PREFIX);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                                |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   return(rates_total);
}

//+------------------------------------------------------------------+
//| Redesenha ao mudar o gráfico                                       |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE)
   {
      UpdateLabelPositions();
   }
}

//+------------------------------------------------------------------+
//| Calcula datetime futuro para posicionar labels                     |
//+------------------------------------------------------------------+
datetime GetLabelTime()
{
   datetime barTimes[];
   int copied = CopyTime(Symbol(), Period(), 0, 1, barTimes);
   if(copied <= 0) return(TimeCurrent());

   long periodSec = PeriodSeconds(Period());
   return(barTimes[0] + (datetime)(periodSec * InpLabelBars));
}

//+------------------------------------------------------------------+
//| Atualiza posição dos labels ao scrollar/zoom                       |
//+------------------------------------------------------------------+
void UpdateLabelPositions()
{
   if(!InpShowLabels) return;

   datetime labelTime = GetLabelTime();
   int total = ObjectsTotal(0, 0, OBJ_TEXT);

   for(int i = 0; i < total; i++)
   {
      string name = ObjectName(0, i, 0, OBJ_TEXT);
      if(StringFind(name, PREFIX) == 0)
      {
         double price = ObjectGetDouble(0, name, OBJPROP_PRICE);
         ObjectMove(0, name, 0, labelTime, price);
      }
   }
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Desenha todos os níveis                                            |
//+------------------------------------------------------------------+
void DrawAllLevels()
{
   ObjectsDeleteAll(0, PREFIX);

   double startLevel = MathFloor(InpPriceMin / InpInterval) * InpInterval;
   if(startLevel < InpPriceMin)
      startLevel += InpInterval;

   datetime labelTime = GetLabelTime();

   for(double price = startLevel; price <= InpPriceMax; price += InpInterval)
   {
      //--- Linha principal
      string mainName = PREFIX + "Main_" + DoubleToString(price, 0);
      CreateHLine(mainName, price, GridColor, InpGridStyle, InpGridWidth);

      if(InpShowLabels)
      {
         string labelName = PREFIX + "Label_" + DoubleToString(price, 0);
         CreatePriceLabel(labelName, price, labelTime,
                          "$" + DoubleToString(price, 0), GridColor);
      }

      //--- Fibonacci entre este nível e o próximo
      double nextPrice = price + InpInterval;
      if(nextPrice <= InpPriceMax)
      {
         double range = nextPrice - price;

         //--- 25%
         double fibo25 = price + range * 0.25;
         string name25 = PREFIX + "F25_" + DoubleToString(price, 0);
         CreateHLine(name25, fibo25, Fibo25Color, InpFibo25Style, InpFibo25Width);
         if(InpShowLabels)
         {
            string lbl25 = PREFIX + "LF25_" + DoubleToString(price, 0);
            CreatePriceLabel(lbl25, fibo25, labelTime, "25%", Fibo25Color);
         }

         //--- 50%
         double fibo50 = price + range * 0.50;
         string name50 = PREFIX + "F50_" + DoubleToString(price, 0);
         CreateHLine(name50, fibo50, Fibo50Color, InpFibo50Style, InpFibo50Width);
         if(InpShowLabels)
         {
            string lbl50 = PREFIX + "LF50_" + DoubleToString(price, 0);
            CreatePriceLabel(lbl50, fibo50, labelTime, "50%", Fibo50Color);
         }

         //--- 75%
         double fibo75 = price + range * 0.75;
         string name75 = PREFIX + "F75_" + DoubleToString(price, 0);
         CreateHLine(name75, fibo75, Fibo75Color, InpFibo75Style, InpFibo75Width);
         if(InpShowLabels)
         {
            string lbl75 = PREFIX + "LF75_" + DoubleToString(price, 0);
            CreatePriceLabel(lbl75, fibo75, labelTime, "75%", Fibo75Color);
         }
      }
   }

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Cria linha horizontal                                              |
//+------------------------------------------------------------------+
void CreateHLine(const string name, double price, color clr, ENUM_LINE_STYLE style, int width)
{
   if(ObjectFind(0, name) >= 0)
      ObjectDelete(0, name);

   ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Cria label de preço posicionado à frente                           |
//+------------------------------------------------------------------+
void CreatePriceLabel(const string name, double price, datetime time, string text, color clr)
{
   if(ObjectFind(0, name) >= 0)
      ObjectDelete(0, name);

   ObjectCreate(0, name, OBJ_TEXT, 0, time, price);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}
//+------------------------------------------------------------------+
