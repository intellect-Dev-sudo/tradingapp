import '../../models/stock_model.dart';

class StockConstants {
  static const List<String> availableSymbols = [
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
    'ICICIBANK',
    'SBIN',
    'ITC',
    'LT',
    'BHARTIARTL',
    'AXISBANK',
  ];

  static final Map<String, Stock> initialStocks = {
    'RELIANCE': const Stock(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd',
      ltp: 2950.40,
      previousClose: 2930.00,
      change: 20.40,
      changePercent: 0.70,
    ),
    'TCS': const Stock(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      ltp: 3845.00,
      previousClose: 3870.00,
      change: -25.00,
      changePercent: -0.65,
    ),
    'INFY': const Stock(
      symbol: 'INFY',
      companyName: 'Infosys Limited',
      ltp: 1520.15,
      previousClose: 1510.00,
      change: 10.15,
      changePercent: 0.67,
    ),
    'HDFCBANK': const Stock(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank Ltd',
      ltp: 1682.50,
      previousClose: 1675.00,
      change: 7.50,
      changePercent: 0.45,
    ),
    'ICICIBANK': const Stock(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank Ltd',
      ltp: 1125.80,
      previousClose: 1132.00,
      change: -6.20,
      changePercent: -0.55,
    ),
    'SBIN': const Stock(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      ltp: 842.30,
      previousClose: 835.00,
      change: 7.30,
      changePercent: 0.87,
    ),
    'ITC': const Stock(
      symbol: 'ITC',
      companyName: 'ITC Limited',
      ltp: 472.10,
      previousClose: 470.00,
      change: 2.10,
      changePercent: 0.45,
    ),
    'LT': const Stock(
      symbol: 'LT',
      companyName: 'Larsen & Toubro Ltd',
      ltp: 3612.00,
      previousClose: 3580.00,
      change: 32.00,
      changePercent: 0.89,
    ),
    'BHARTIARTL': const Stock(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel Ltd',
      ltp: 1425.60,
      previousClose: 1430.00,
      change: -4.40,
      changePercent: -0.31,
    ),
    'AXISBANK': const Stock(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank Ltd',
      ltp: 1184.20,
      previousClose: 1175.00,
      change: 9.20,
      changePercent: 0.78,
    ),
  };
}
