import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'select_payment_method_page.dart';
class TripSummaryPage extends StatelessWidget {
  final String agentName;
  final String tier;
  final double travelAgentRating;
  final double tourGuideRating;
  final int price;

  const TripSummaryPage({
    super.key,
    required this.agentName,
    required this.tier,
    required this.travelAgentRating,
    required this.tourGuideRating,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trip Summary',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F7FB),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAgentCard(),

            const SizedBox(height: 16),

            _sectionTitle('Your Trip Plan'),
            const SizedBox(height: 8),
            _buildTripPlanCard(),

            const SizedBox(height: 16),

            _sectionTitle('Total'),
            const SizedBox(height: 8),
            _buildTotalCard(),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                 Get.to(() => const SelectPaymentMethodPage());
                 },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D8AFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Continue to Payment',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }
  // ========= BAGIAN KARTU AGEN =========

  Widget _buildAgentCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // top row
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFFE0E0E0),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  agentName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              _tierBadge(tier),
            ],
          ),
          const SizedBox(height: 8),
          // ratings & price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ratingRow(
                label: 'Travel Agent',
                value: travelAgentRating,
                color: Colors.green,
              ),
              _ratingRow(
                label: 'Tour Guide',
                value: tourGuideRating,
                color: Colors.orange,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Price Offer',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    'IDR ${price.toStringAsFixed(0)}.00',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0D8AFF),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ratingRow({
    required String label,
    required double value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        ),
        Row(
          children: [
            Icon(Icons.star, size: 14, color: color),
            const SizedBox(width: 2),
            Text(
              value.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tierBadge(String tier) {
    Color color;
    switch (tier.toLowerCase()) {
      case 'gold':
        color = const Color(0xFFFFC107);
        break;
      case 'platinum':
        color = const Color(0xFF00BCD4);
        break;
      case 'titanium':
        color = const Color(0xFF673AB7);
        break;
      case 'bronze':
        color = const Color(0xFF8D6E63);
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        tier,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // ========= BAGIAN YOUR TRIP PLAN (DENGAN ICON) =========

  Widget _buildTripPlanCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header kecil
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Your Trip Plan',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Icon(
                Icons.edit_outlined,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
          const SizedBox(height: 8),

          _summaryLabel('Travel Guide Language'),
          _summaryText('Indonesia, English'),

          const SizedBox(height: 8),

          _summaryLabel('Accommodation'),
          _iconBullet(
            icon: Icons.people_alt,
            text: '3 Total Guest(s)',
          ),
          _iconBullet(
            icon: Icons.hotel,
            text: 'Hotel (3-Star Preferred - 1 Suite Room)',
          ),
          _iconBullet(
            icon: Icons.restaurant,
            text: 'Meals',
          ),
          _iconBullet(
            icon: Icons.local_taxi,
            text: 'Basic Car A (2-4 People)',
          ),
          _iconBullet(
            icon: Icons.directions_car_filled,
            text: 'Mitsubishi X-Pander',
          ),

          const SizedBox(height: 8),

          _summaryLabel('Trip Length'),
          _summaryText('1 Day Trip (Apr 27-28, 2021)'),

          const SizedBox(height: 8),

          _summaryLabel('Destination'),
          _summaryLink('Day 1 - Jatiluwih Rice Terrace'),
        ],
      ),
    );
  }

  Widget _summaryLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        color: Colors.grey,
      ),
    );
  }

  Widget _summaryText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _iconBullet({
    required IconData icon,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.grey[800],
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryLink(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: Color(0xFF0D8AFF),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              '1',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF0D8AFF),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========= BAGIAN TOTAL =========

  Widget _buildTotalCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'IDR ${price.toStringAsFixed(0)}.00',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0D8AFF),
          ),
        ),
      ),
    );
  }
}
