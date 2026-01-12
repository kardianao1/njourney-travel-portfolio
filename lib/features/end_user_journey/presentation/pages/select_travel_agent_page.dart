import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'trip_summary_page.dart';

class SelectTravelAgentPage extends StatefulWidget {
  const SelectTravelAgentPage({super.key});

  @override
  State<SelectTravelAgentPage> createState() => _SelectTravelAgentPageState();
}

class _SelectTravelAgentPageState extends State<SelectTravelAgentPage> {
  // Dummy data agen (portfolio sederhana)
  final List<_AgentItem> allAgents = [
    _AgentItem(
      name: 'Lila Tours & Travel',
      tier: 'Gold',
      travelAgentRating: 4.5,
      tourGuideRating: 4.0,
      price: 550000,
    ),
    _AgentItem(
      name: 'Honey Bee Travel',
      tier: 'Platinum',
      travelAgentRating: 4.1,
      tourGuideRating: 2.5,
      price: 753000,
    ),
    _AgentItem(
      name: 'Bali Aga Travel',
      tier: 'Titanium',
      travelAgentRating: 4.5,
      tourGuideRating: 2.5,
      price: 453000,
    ),
    _AgentItem(
      name: 'Diorama Tours',
      tier: 'Bronze',
      travelAgentRating: 4.2,
      tourGuideRating: 3.2,
      price: 853000,
    ),
    _AgentItem(
      name: 'Dandelion Tours',
      tier: 'Bronze',
      travelAgentRating: 4.0,
      tourGuideRating: 3.0,
      price: 620000,
    ),
  ];

  // State filter sederhana
  bool sortByPrice = false;

  @override
  Widget build(BuildContext context) {
    final agents = [...allAgents];
    if (sortByPrice) {
      agents.sort((a, b) => a.price.compareTo(b.price));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Select Travel Agent',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F7FB),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      sortByPrice = !sortByPrice;
                    });
                  },
                  icon: const Icon(
                    Icons.filter_list,
                    size: 18,
                  ),
                  label: Text(
                    sortByPrice ? 'Price offer' : 'Filter',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D8AFF),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Info jumlah agen
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '300+ Travel Agents Available',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // List agen
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: agents.length,
              itemBuilder: (context, index) {
                final agent = agents[index];
                return _AgentCard(
                  agent: agent,
                  onTap: () {
                    // 👉 saat kartu diklik, buka Trip Summary
                    Get.to(
                      () => TripSummaryPage(
                        agentName: agent.name,
                        tier: agent.tier,
                        travelAgentRating: agent.travelAgentRating,
                        tourGuideRating: agent.tourGuideRating,
                        price: agent.price,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------- MODEL KECIL -----------------
class _AgentItem {
  final String name;
  final String tier;
  final double travelAgentRating;
  final double tourGuideRating;
  final int price;

  _AgentItem({
    required this.name,
    required this.tier,
    required this.travelAgentRating,
    required this.tourGuideRating,
    required this.price,
  });
}

// ----------------- KARTU AGEN -----------------
class _AgentCard extends StatelessWidget {
  final _AgentItem agent;
  final VoidCallback onTap;

  const _AgentCard({
    required this.agent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
            // Baris atas: logo dummy + nama + tier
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
                    agent.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _TierBadge(tier: agent.tier),
              ],
            ),
            const SizedBox(height: 8),
            // Baris rating & price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ratingColumn(
                  label: 'Travel Agent',
                  value: agent.travelAgentRating,
                  color: Colors.green,
                ),
                _ratingColumn(
                  label: 'Tour Guide',
                  value: agent.tourGuideRating,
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
                      'IDR ${agent.price.toStringAsFixed(0)}.00',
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
      ),
    );
  }

  Widget _ratingColumn({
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
            Icon(
              Icons.star,
              size: 14,
              color: color,
            ),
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
}

class _TierBadge extends StatelessWidget {
  final String tier;

  const _TierBadge({required this.tier});

  @override
  Widget build(BuildContext context) {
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
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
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
}
