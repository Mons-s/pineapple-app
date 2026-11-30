import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../theme.dart';

class OrderTimelineScreen extends StatelessWidget {
  final PineappleOrder order;
  const OrderTimelineScreen({super.key, required this.order});

  static const _steps = [
    _Step(
      status: 'placed',
      label: 'Order placed',
      description: 'Your order has been received by FreshPine.',
      icon: Icons.receipt_long_rounded,
    ),
    _Step(
      status: 'confirmed',
      label: 'Confirmed by farm',
      description: 'The farm has confirmed your order and is preparing it.',
      icon: Icons.check_circle_rounded,
    ),
    _Step(
      status: 'out_for_delivery',
      label: 'Out for delivery',
      description: 'Your pineapples are on the way to you!',
      icon: Icons.local_shipping_rounded,
    ),
    _Step(
      status: 'delivered',
      label: 'Delivered',
      description: 'Order delivered. Enjoy your fresh pineapples!',
      icon: Icons.inventory_2_rounded,
    ),
  ];

  static const _statusOrder = ['placed', 'confirmed', 'out_for_delivery', 'delivered'];

  String _displayId(String id) {
    final parts = id.split('_');
    return '#${parts.length > 1 ? parts.last : id}';
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'pm' : 'am';
    final min = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, $h:$min $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final isCancelled = order.status == 'cancelled';
    final currentIndex = isCancelled ? -1 : _statusOrder.indexOf(order.status);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3EE),
      appBar: AppBar(
        title: Text('Order ${_displayId(order.id)}'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE4DFD2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('🍍', style: TextStyle(fontSize: 22)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Grade ${order.grade} Pineapple · ${order.quantityKg.toStringAsFixed(0)} kg',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF16281F),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '₹${order.totalAmount.toStringAsFixed(0)} · ${order.deliverySlot}',
                              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      _StatusChip(status: order.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0xFFF0EBE0)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: Color(0xFF5A7060)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          order.addressLine,
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text(
              'Order timeline',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF16281F),
              ),
            ),
            const SizedBox(height: 16),

            // Cancelled state
            if (isCancelled)
              _CancelledCard(createdAt: order.createdAt, formatDate: _formatDate)
            else
              // Timeline
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE4DFD2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _steps.length,
                  itemBuilder: (_, i) {
                    final step = _steps[i];
                    final isDone = currentIndex >= i;
                    final isActive = currentIndex == i;
                    final isLast = i == _steps.length - 1;
                    final timestamp = i == 0 ? _formatDate(order.createdAt) : null;

                    return _TimelineStep(
                      step: step,
                      isDone: isDone,
                      isActive: isActive,
                      isLast: isLast,
                      timestamp: timestamp,
                    );
                  },
                ),
              ),

            const SizedBox(height: 24),

            // Order details section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE4DFD2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Order details',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16281F))),
                  const SizedBox(height: 14),
                  _DetailRow(
                      label: 'Price',
                      value: '₹${order.pricePerKgSnapshot.toStringAsFixed(0)}/kg × ${order.quantityKg.toStringAsFixed(0)} kg'),
                  _DetailRow(
                      label: 'Delivery fee',
                      value: '₹${order.deliveryFeeSnapshot.toStringAsFixed(0)} (${order.distanceKm.toStringAsFixed(1)} km)'),
                  _DetailRow(
                      label: 'Total',
                      value: '₹${order.totalAmount.toStringAsFixed(0)}',
                      bold: true),
                  const Divider(height: 20, color: Color(0xFFF0EBE0)),
                  _DetailRow(label: 'Payment', value: 'Cash on delivery'),
                  _DetailRow(label: 'Placed on', value: _formatDate(order.createdAt)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final _Step step;
  final bool isDone;
  final bool isActive;
  final bool isLast;
  final String? timestamp;

  const _TimelineStep({
    required this.step,
    required this.isDone,
    required this.isActive,
    required this.isLast,
    this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    final Color circleColor = isDone
        ? (isActive ? AppTheme.primary : AppTheme.primary.withOpacity(0.7))
        : const Color(0xFFE4DFD2);
    final Color iconColor = isDone ? Colors.white : const Color(0xFFB0A898);
    final Color lineColor =
        isDone && !isActive ? AppTheme.primary.withOpacity(0.4) : const Color(0xFFE4DFD2);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left column: circle + line
          SizedBox(
            width: 60,
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: circleColor,
                    shape: BoxShape.circle,
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppTheme.primary.withOpacity(0.3),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(step.icon, size: 18, color: iconColor),
                ),
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: Container(width: 2, color: lineColor),
                    ),
                  ),
                if (isLast) const SizedBox(height: 20),
              ],
            ),
          ),

          // Right column: label + description
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isDone ? FontWeight.w700 : FontWeight.w500,
                            color: isDone
                                ? const Color(0xFF16281F)
                                : Colors.grey.shade400,
                          ),
                        ),
                      ),
                      if (timestamp != null)
                        Text(
                          timestamp!,
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                    ],
                  ),
                  if (isDone) ...[
                    const SizedBox(height: 4),
                    Text(
                      step.description,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelledCard extends StatelessWidget {
  final DateTime createdAt;
  final String Function(DateTime) formatDate;

  const _CancelledCard({required this.createdAt, required this.formatDate});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF3F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3CECA)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cancel_outlined, size: 40, color: Color(0xFFB23A2E)),
          const SizedBox(height: 10),
          const Text(
            'Order cancelled',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFFB23A2E),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Placed on ${formatDate(createdAt)}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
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
    final cfg = switch (status) {
      'placed' => (l: 'Pending', bg: const Color(0xFFFFF3E0), fg: const Color(0xFFE65100)),
      'confirmed' => (l: 'Confirmed', bg: const Color(0xFFE3F0FB), fg: const Color(0xFF1565C0)),
      'out_for_delivery' => (l: 'On the way', bg: const Color(0xFFE3EEE7), fg: AppTheme.primary),
      'delivered' => (l: 'Delivered', bg: const Color(0xFFE3EEE7), fg: AppTheme.success),
      'cancelled' => (l: 'Cancelled', bg: const Color(0xFFF6DCD6), fg: const Color(0xFFB23A2E)),
      _ => (l: status, bg: Colors.grey.shade100, fg: Colors.grey),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: cfg.bg, borderRadius: BorderRadius.circular(8)),
      child: Text(cfg.l,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cfg.fg)),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _DetailRow({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontSize: 13,
                    color: const Color(0xFF16281F),
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

class _Step {
  final String status;
  final String label;
  final String description;
  final IconData icon;
  const _Step({
    required this.status,
    required this.label,
    required this.description,
    required this.icon,
  });
}
