import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/sms_service.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_card.dart';
import '../widgets/skeleton_transaction_card.dart';
import '../theme/app_theme.dart';
import 'analytics_screen.dart';
import 'groups_screen.dart';
import 'activity_screen.dart';
import 'profile_screen.dart';
import '../providers/transaction_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SmsService _smsService = SmsService();
  // State is now managed by TransactionProvider, no local tx state needed

  @override
  void initState() {
    super.initState();
    // Provider loads automatically on create, but we can force refresh if needed
    // Provider.of<TransactionProvider>(context, listen: false).loadTransactions();
  }

  Future<void> _syncSms() async {
    // Show loading? Provider handles it if we call load.
    // Sync SMS to DB first
    await _smsService.getTransactions(); // This parses and inserts to DB
    // Then refresh provider
    if (!mounted) return;
    await Provider.of<TransactionProvider>(context, listen: false).refresh();
  }

  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Pages for IndexedStack
    final List<Widget> pages = [
      _buildHomeContent(),
      const ActivityScreen(), 
      const GroupsScreen(),
      const AnalyticsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            )
          ]
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primaryGreen,
          unselectedItemColor: Colors.grey[400],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          showUnselectedLabels: true,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: Opacity(opacity: 0.5, child: Image.asset('assets/icons/nav_home.png', width: 24, height: 24)), 
              activeIcon: Image.asset('assets/icons/nav_home.png', width: 28, height: 28),
              label: 'Home'
            ),
            BottomNavigationBarItem(
              icon: Opacity(opacity: 0.5, child: Image.asset('assets/icons/nav_activity.png', width: 24, height: 24)),
              activeIcon: Image.asset('assets/icons/nav_activity.png', width: 28, height: 28),
              label: 'Activity'
            ),
            BottomNavigationBarItem(
              icon: Opacity(opacity: 0.5, child: Image.asset('assets/icons/nav_groups.png', width: 24, height: 24)),
              activeIcon: Image.asset('assets/icons/nav_groups.png', width: 28, height: 28),
              label: 'Groups'
            ),
            BottomNavigationBarItem(
              icon: Opacity(opacity: 0.5, child: Image.asset('assets/icons/nav_reports.png', width: 24, height: 24)),
              activeIcon: Image.asset('assets/icons/nav_reports.png', width: 28, height: 28),
              label: 'Reports'
            ),
            const BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
      floatingActionButton: _selectedIndex == 0 ? FloatingActionButton.extended(
        onPressed: _syncSms,
        backgroundColor: AppTheme.primaryGreen,
        elevation: 4,
        icon: const Icon(Icons.sync, color: Colors.white),
        label: const Text('Sync SMS', style: TextStyle(color: Colors.white)),
      ) : null,
    );
  }

  Widget _buildHomeContent() {
    final provider = Provider.of<TransactionProvider>(context);
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _syncSms,
        color: AppTheme.primaryGreen,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildBalanceCard(),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Transactions',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        // Switch to Activity Tab
                        _onItemTapped(1); 
                      },
                      child: const Text('View All', style: TextStyle(color: AppTheme.primaryGreen)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (provider.isLoading)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 5,
                  itemBuilder: (context, index) {
                    return const SkeletonTransactionCard();
                  },
                )
              else if (provider.transactions.isEmpty)
                _buildEmptyState()
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: provider.transactions.length > 5 ? 5 : provider.transactions.length,
                  itemBuilder: (context, index) {
                    return TransactionCard(transaction: provider.transactions[index]);
                  },
                ),
                // Add padding at bottom for FAB
                const SizedBox(height: 80), 
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryGreen, width: 2),
            ),
            child: const CircleAvatar(
              radius: 22,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
              backgroundColor: AppTheme.lightGreen,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
              Text('Dennis Mutuku!', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () {}, 
            icon: const Icon(Icons.notifications_outlined),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white, 
              padding: const EdgeInsets.all(12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              shadowColor: Colors.black.withOpacity(0.05),
              elevation: 5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    final currencyFormat = NumberFormat.currency(symbol: 'KES ', decimalDigits: 0);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        gradient: LinearGradient(
          colors: [AppTheme.primaryGreen, const Color(0xFF00A804)], // Slightly brighter gradient
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Sent (In DB)',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('MTD', style: TextStyle(color: Colors.white, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            currencyFormat.format(Provider.of<TransactionProvider>(context).totalSpent),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: -1.0,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildSummaryItem(Icons.arrow_downward, 'Income', currencyFormat.format(Provider.of<TransactionProvider>(context).totalReceived))),
              const SizedBox(width: 12),
              Expanded(child: _buildSummaryItem(Icons.arrow_upward, 'Expense', currencyFormat.format(Provider.of<TransactionProvider>(context).totalSpent))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String label, String amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white24,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                const SizedBox(height: 2),
                Text(
                  amount, 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green[50],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.sms_failed_outlined, size: 48, color: AppTheme.primaryGreen.withOpacity(0.5)),
          ),
          const SizedBox(height: 16),
          Text(
            'No transactions found',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[800], fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap "Sync SMS" to load your M-Pesa messages.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
