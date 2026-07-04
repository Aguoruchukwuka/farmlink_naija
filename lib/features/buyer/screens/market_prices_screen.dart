// lib/features/buyer/screens/market_prices_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/market_provider.dart';
import '../../../core/providers/messages_provider.dart';
import '../../../shared/utils/nav_utils.dart';
import '../../../shared/widgets/market_price_row.dart';

class MarketPricesScreen extends StatefulWidget {
  const MarketPricesScreen({super.key});

  @override
  State<MarketPricesScreen> createState() => _MarketPricesScreenState();
}

class _MarketPricesScreenState extends State<MarketPricesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MarketProvider>().loadMarketPrices();
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        context.read<MessagesProvider>().refreshUnreadCount(userId);
      }
    });
  }

  void _go(String route, {bool replace = false}) {
    if (replace) {
      Navigator.pushReplacementNamed(context, route);
    } else {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final auth   = context.watch<AuthProvider>();
    final msgs   = context.watch<MessagesProvider>();
    final role   = auth.currentUser?.role ?? UserRole.buyer;

    // Prices is index 2 for both roles in our nav scheme.
    final navIndex = 2;

    return Scaffold(
      appBar: AppBar(title: const Text('Market Prices')),
      body: market.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => context.read<MarketProvider>().loadMarketPrices(),
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: Crop.values.map((crop) {
                  final price = market.getPriceForCrop(crop.code);
                  return MarketPriceRow(crop: crop, pricePerKg: price);
                }).toList(),
              ),
            ),
      bottomNavigationBar: NavUtils.build(
        context: context,
        role: role,
        currentIndex: navIndex,
        unreadCount: msgs.unreadCount,
        navigate: _go,
      ),
    );
  }
}
