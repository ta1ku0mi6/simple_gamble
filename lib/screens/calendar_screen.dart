import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedMonth = DateTime.now();
  int? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 60,
                floating: true,
                pinned: false,
                backgroundColor: Colors.transparent,
                title: Text(
                  'カレンダー',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildMonthSelector(isDark),
                      const SizedBox(height: 16),
                      _buildCalendar(provider, isDark),
                    ],
                  ),
                ),
              ),
              if (_selectedDay != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: _buildDayTransactionsHeader(provider, isDark),
                  ),
                ),
              if (_selectedDay != null) _buildDayTransactionsList(provider),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final selectedDate = _selectedDay != null
              ? DateTime(_selectedMonth.year, _selectedMonth.month, _selectedDay!)
              : DateTime.now();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddTransactionScreen(initialDate: selectedDate),
            ),
          );
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Widget _buildMonthSelector(bool isDark) {
    final formatter = DateFormat('yyyy年M月');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded, size: 28),
            onPressed: () {
              setState(() {
                _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
                _selectedDay = null;
              });
            },
            splashRadius: 24,
          ),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedMonth,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                initialDatePickerMode: DatePickerMode.year,
              );
              if (picked != null) {
                setState(() {
                  _selectedMonth = DateTime(picked.year, picked.month, 1);
                  _selectedDay = null;
                });
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                formatter.format(_selectedMonth),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded, size: 28),
            onPressed: () {
              setState(() {
                _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
                _selectedDay = null;
              });
            },
            splashRadius: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(TransactionProvider provider, bool isDark) {
    final dailyBalances = provider.getDailyBalances(_selectedMonth.year, _selectedMonth.month);
    final firstDayOfMonth = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final lastDayOfMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final startWeekday = firstDayOfMonth.weekday % 7;

    final formatter = NumberFormat('#,###');
    final weekDays = ['日', '月', '火', '水', '木', '金', '土'];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: weekDays.asMap().entries.map((entry) {
                final index = entry.key;
                final day = entry.value;
                final color = index == 0
                    ? const Color(0xFFEF4444)
                    : index == 6
                        ? const Color(0xFF3B82F6)
                        : (isDark ? Colors.grey.shade400 : Colors.grey.shade600);
                return Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: color,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            ...List.generate(6, (weekIndex) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: List.generate(7, (dayIndex) {
                    final dayNumber = weekIndex * 7 + dayIndex - startWeekday + 1;
                    if (dayNumber < 1 || dayNumber > daysInMonth) {
                      return const Expanded(child: SizedBox(height: 56));
                    }

                    final balance = dailyBalances[dayNumber];
                    final isSelected = _selectedDay == dayNumber;
                    final isToday = DateTime.now().year == _selectedMonth.year &&
                        DateTime.now().month == _selectedMonth.month &&
                        DateTime.now().day == dayNumber;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDay = _selectedDay == dayNumber ? null : dayNumber;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 56,
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [
                                      Theme.of(context).colorScheme.primary,
                                      Theme.of(context).colorScheme.primary.withOpacity(0.8),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: !isSelected
                                ? (isToday
                                    ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                                    : null)
                                : null,
                            border: isToday && !isSelected
                                ? Border.all(
                                    color: Theme.of(context).colorScheme.primary,
                                    width: 2,
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontWeight: isToday || isSelected ? FontWeight.w600 : FontWeight.w500,
                                  fontSize: 14,
                                  color: isSelected
                                      ? Colors.white
                                      : dayIndex == 0
                                          ? const Color(0xFFEF4444)
                                          : dayIndex == 6
                                              ? const Color(0xFF3B82F6)
                                              : (isDark ? Colors.white : Colors.black87),
                                ),
                              ),
                              if (balance != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    balance >= 0
                                        ? '+${_formatCompact(balance)}'
                                        : _formatCompact(balance),
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: isSelected
                                          ? Colors.white.withOpacity(0.9)
                                          : balance >= 0
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFEF4444),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _formatCompact(int value) {
    final absValue = value.abs();
    if (absValue >= 10000) {
      return '${(value / 10000).toStringAsFixed(1)}万';
    } else if (absValue >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}千';
    }
    return NumberFormat('#,###').format(value);
  }

  Widget _buildDayTransactionsHeader(TransactionProvider provider, bool isDark) {
    final transactions = provider.getTransactionsByDate(
      _selectedMonth.year,
      _selectedMonth.month,
      _selectedDay!,
    );

    final formatter = NumberFormat('#,###');
    final dayBalance = transactions.fold(0, (sum, t) => sum + t.amount);
    final isPositive = dayBalance >= 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPositive
              ? [const Color(0xFF10B981), const Color(0xFF059669)]
              : [const Color(0xFFEF4444), const Color(0xFFDC2626)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_selectedMonth.month}月$_selectedDay日',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${transactions.length}件の記録',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Text(
            '${isPositive ? '+' : ''}${formatter.format(dayBalance)}円',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayTransactionsList(TransactionProvider provider) {
    final transactions = provider.getTransactionsByDate(
      _selectedMonth.year,
      _selectedMonth.month,
      _selectedDay!,
    );

    if (transactions.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.event_busy_rounded,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  '記録がありません',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TransactionTile(transaction: transactions[index]),
            );
          },
          childCount: transactions.length,
        ),
      ),
    );
  }
}
