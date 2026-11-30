import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../models/batch.dart';
import '../../services/app_state.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onViewAllOrders;
  const DashboardScreen({super.key, this.onViewAllOrders});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final orders = appState.orders;
    final batches = appState.batches;

    final pendingCount = orders.where((o) => o.status == 'placed').length;
    final inTransitCount = orders.where((o) => o.status == 'out_for_delivery').length;
    final totalOrders = orders.length;
    final revenue = orders
        .where((o) => o.status != 'cancelled')
        .fold<double>(0, (sum, o) => sum + o.totalAmount);

    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    final now = DateTime.now();
    final dateStr = '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3EE),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Dashboard',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16281F))),
                    Text(dateStr,
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                  ],
                ),
                if (pendingCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      border: Border.all(color: const Color(0xFFFFB74D)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.notifications_active_rounded,
                            color: Color(0xFFE65100), size: 16),
                        const SizedBox(width: 8),
                        Text(
                          '$pendingCount order${pendingCount > 1 ? 's' : ''} waiting for confirmation',
                          style: const TextStyle(
                              color: Color(0xFFE65100),
                              fontSize: 13,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),

            Row(
              children: [
                _MetricTile(
                  label: 'Total orders',
                  value: '$totalOrders',
                  icon: Icons.receipt_long_rounded,
                  color: const Color(0xFF2F6B4F),
                ),
                const SizedBox(width: 16),
                _MetricTile(
                  label: 'Total revenue',
                  value: '₹${revenue.toStringAsFixed(0)}',
                  icon: Icons.currency_rupee_rounded,
                  color: const Color(0xFFD98F27),
                ),
                const SizedBox(width: 16),
                _MetricTile(
                  label: 'Pending confirmation',
                  value: '$pendingCount',
                  icon: Icons.pending_actions_rounded,
                  color: const Color(0xFFB25E1A),
                  urgent: pendingCount > 0,
                ),
                const SizedBox(width: 16),
                _MetricTile(
                  label: 'Out for delivery',
                  value: '$inTransitCount',
                  icon: Icons.local_shipping_rounded,
                  color: const Color(0xFF1565C0),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _ChartCard(orders: orders),
            const SizedBox(height: 20),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _RecentOrdersCard(orders: orders.take(5).toList(), onViewAll: onViewAllOrders),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 2,
                  child: _StockCard(batches: batches),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool urgent;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.urgent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: urgent
              ? Border.all(color: const Color(0xFFFFB74D), width: 1.5)
              : Border.all(color: const Color(0xFFE4DFD2)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                if (urgent)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: Color(0xFFE65100), shape: BoxShape.circle),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(value,
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()])),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _RecentOrdersCard extends StatelessWidget {
  final List<PineappleOrder> orders;
  final VoidCallback? onViewAll;
  const _RecentOrdersCard({required this.orders, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE4DFD2)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Recent Orders',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16281F))),
                TextButton(
                    onPressed: onViewAll,
                    child: const Text('View all',
                        style: TextStyle(color: Color(0xFF2F6B4F), fontSize: 12))),
              ],
            ),
          ),
          const Divider(height: 16, thickness: 1, color: Color(0xFFF0EBE0)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              children: [
                _TH('Order', flex: 1),
                _TH('Buyer', flex: 2),
                _TH('Qty', flex: 1),
                _TH('Distance', flex: 1),
                _TH('Slot', flex: 1),
                _TH('Status', flex: 1),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0EBE0)),
          ...orders.map((o) => _OrderRow(order: o)),
        ],
      ),
    );
  }
}

class _TH extends StatelessWidget {
  final String text;
  final int flex;
  const _TH(this.text, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(text,
          style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8A9690),
              letterSpacing: 0.5)),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final PineappleOrder order;
  const _OrderRow({required this.order});

  String _displayId(String id) {
    final parts = id.split('_');
    return parts.length > 1 ? '#${parts.last}' : id;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF5F3EE)))),
      child: Row(
        children: [
          Expanded(
              flex: 1,
              child: Text(_displayId(order.id),
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF16281F)))),
          Expanded(
              flex: 2,
              child: Text(order.buyerName,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF16281F)))),
          Expanded(
              flex: 1,
              child: Text('${order.quantityKg.toStringAsFixed(0)} kg',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF16281F)))),
          Expanded(
              flex: 1,
              child: Text('${order.distanceKm.toStringAsFixed(1)} km',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF16281F)))),
          Expanded(
              flex: 1,
              child: Text(order.deliverySlot,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF5A7060)))),
          Expanded(flex: 1, child: _StatusChip(status: order.status)),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final config = switch (status) {
      'placed' => (l: 'Pending', bg: const Color(0xFFFFF3E0), fg: const Color(0xFFE65100)),
      'confirmed' => (l: 'Confirmed', bg: const Color(0xFFE3F0FB), fg: const Color(0xFF1565C0)),
      'out_for_delivery' => (l: 'In transit', bg: const Color(0xFFE3EEE7), fg: const Color(0xFF2F6B4F)),
      'delivered' => (l: 'Delivered', bg: const Color(0xFFF0EBE0), fg: const Color(0xFF5A7060)),
      'cancelled' => (l: 'Cancelled', bg: const Color(0xFFF6DCD6), fg: const Color(0xFFB23A2E)),
      _ => (l: status, bg: Colors.grey.shade100, fg: Colors.grey),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: config.bg, borderRadius: BorderRadius.circular(6)),
      child: Text(config.l,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: config.fg)),
    );
  }
}

class _StockCard extends StatelessWidget {
  final List<Batch> batches;
  const _StockCard({required this.batches});

  @override
  Widget build(BuildContext context) {
    final lowBatches = batches.where((b) => b.stockKg < 30).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE4DFD2)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Text('Stock Remaining',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF16281F))),
          ),
          const Divider(height: 24, thickness: 1, color: Color(0xFFF0EBE0)),
          ...batches.map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _StockRow(batch: b),
              )),
          if (lowBatches.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFCC80)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Color(0xFFE65100), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Grade ${lowBatches.map((b) => b.grade).join(', ')} stock is low. Consider restocking soon.',
                        style: const TextStyle(fontSize: 12, color: Color(0xFFE65100)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else
            const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _ChartCard extends StatefulWidget {
  final List<PineappleOrder> orders;
  const _ChartCard({required this.orders});

  @override
  State<_ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<_ChartCard> {
  bool _showRevenue = false;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final counts = List<double>.filled(7, 0);
    final revenues = List<double>.filled(7, 0);

    for (final order in widget.orders) {
      if (order.status == 'cancelled') continue;
      final orderDay = DateTime(
          order.createdAt.year, order.createdAt.month, order.createdAt.day);
      final diff = today.difference(orderDay).inDays;
      if (diff >= 0 && diff < 7) {
        final idx = 6 - diff;
        counts[idx]++;
        revenues[idx] += order.totalAmount;
      }
    }

    final values = _showRevenue ? revenues : counts;
    final maxVal = values.fold<double>(0, (m, v) => v > m ? v : m);

    final dayLabels = List.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return names[d.weekday - 1];
    });

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE4DFD2)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Last 7 Days',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16281F))),
              Row(
                children: [
                  _ChartToggle(
                    label: 'Orders',
                    active: !_showRevenue,
                    color: const Color(0xFF2F6B4F),
                    onTap: () => setState(() => _showRevenue = false),
                  ),
                  const SizedBox(width: 6),
                  _ChartToggle(
                    label: 'Revenue',
                    active: _showRevenue,
                    color: const Color(0xFFD98F27),
                    onTap: () => setState(() => _showRevenue = true),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (maxVal == 0)
            SizedBox(
              height: 140,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bar_chart_rounded,
                        size: 40, color: Colors.grey.shade200),
                    const SizedBox(height: 8),
                    Text('No orders in the last 7 days',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade400)),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 140,
              child: CustomPaint(
                size: Size.infinite,
                painter: _BarChartPainter(
                  values: values,
                  maxVal: maxVal,
                  barColor: _showRevenue
                      ? const Color(0xFFD98F27)
                      : const Color(0xFF2F6B4F),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(
              7,
              (i) => Expanded(
                child: Text(dayLabels[i],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF8A9690))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartToggle extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _ChartToggle({
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? color.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? color : const Color(0xFFE4DFD2),
          ),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? color : Colors.grey.shade500)),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<double> values;
  final double maxVal;
  final Color barColor;

  _BarChartPainter({
    required this.values,
    required this.maxVal,
    required this.barColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFF0EBE0)
      ..strokeWidth = 1;
    final barPaint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;

    for (int g = 1; g <= 4; g++) {
      final y = size.height * (1 - g / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final n = values.length;
    final groupW = size.width / n;
    final barW = groupW * 0.5;

    for (int i = 0; i < n; i++) {
      if (values[i] == 0) continue;
      final barH = (values[i] / maxVal) * size.height;
      final x = groupW * i + (groupW - barW) / 2;
      final y = size.height - barH;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barW, barH),
          const Radius.circular(4),
        ),
        barPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter old) =>
      old.values != values || old.maxVal != maxVal || old.barColor != barColor;
}

class _StockRow extends StatelessWidget {
  final Batch batch;
  const _StockRow({required this.batch});

  @override
  Widget build(BuildContext context) {
    final isLow = batch.stockKg < 30;
    final color = isLow ? const Color(0xFFB23A2E) : const Color(0xFF2F6B4F);
    final maxKg = batch.grade == 'A' ? 300.0 : 150.0;
    final label = batch.grade == 'A' ? 'Grade A · Premium' : 'Grade B · Standard';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF16281F))),
              Row(
                children: [
                  Text('${batch.stockKg.toStringAsFixed(0)} kg',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700, color: color)),
                  if (isLow) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF6DCD6),
                          borderRadius: BorderRadius.circular(4)),
                      child: const Text('low',
                          style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFFB23A2E),
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (batch.stockKg / maxKg).clamp(0.0, 1.0),
              backgroundColor: color.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text('₹${batch.pricePerKg.toStringAsFixed(0)}/kg',
              style: const TextStyle(fontSize: 11, color: Color(0xFF8A9690))),
        ],
      ),
    );
  }
}
