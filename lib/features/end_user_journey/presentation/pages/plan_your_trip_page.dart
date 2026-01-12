import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'select_travel_agent_page.dart';


class PlanYourTripPage extends StatefulWidget {
  const PlanYourTripPage({super.key});

  @override
  State<PlanYourTripPage> createState() => _PlanYourTripPageState();
}

class _PlanYourTripPageState extends State<PlanYourTripPage> {
  // ---- STATE SEDERHANA (dummy, tidak pakai API) ----
  final List<String> guideLanguages = [
    'English',
    'Indonesia',
    'Japanese',
    'Mandarin',
    'French',
  ];
  final Set<String> selectedLanguages = {'English', 'Indonesia'};

  int totalGuest = 2;
  bool includeHotel = true;
  bool includeMeals = true;

  bool isHotel = true; // hotel / villa
  int preferredStar = 4;

  int suiteRooms = 1;
  int doubleRooms = 0;
  int singleRooms = 0;

  String selectedTransport = 'Basic Car A (2 - 4 People)';
  String tripLength = '1 Day (Apr 27 - 28)';
  String destinationSummary = '(0 of 120 Km)';

  // ---------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Plan your trip',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F7FB),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Travel Guide Language'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: guideLanguages.map((lang) {
                      final selected = selectedLanguages.contains(lang);
                      return ChoiceChip(
                        label: Text(lang),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            if (selected) {
                              selectedLanguages.remove(lang);
                            } else {
                              selectedLanguages.add(lang);
                            }
                          });
                        },
                        selectedColor: const Color(0xFF0D8AFF),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.black87,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: selected
                                ? const Color(0xFF0D8AFF)
                                : Colors.grey.shade300,
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),
                  _sectionTitle('Accommodation'),
                  const SizedBox(height: 12),

                  // Total Guest + Include Hotel
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Guest'),
                      Row(
                        children: [
                          IconButton(
                            onPressed: totalGuest > 1
                                ? () => setState(() => totalGuest--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$totalGuest',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          IconButton(
                            onPressed: () =>
                                setState(() => totalGuest++),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  _switchTile(
                    title: 'Include Hotel',
                    value: includeHotel,
                    onChanged: (v) =>
                        setState(() => includeHotel = v),
                  ),

                  const SizedBox(height: 8),
                  // Toggle Hotel / Villa
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        _segmentedButton(
                          label: 'Hotel',
                          selected: isHotel,
                          onTap: () =>
                              setState(() => isHotel = true),
                        ),
                        _segmentedButton(
                          label: 'Villa',
                          selected: !isHotel,
                          onTap: () =>
                              setState(() => isHotel = false),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  // Preferred Star
                  const Text(
                    'Preferred Star',
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(5, (index) {
                      final starIndex = index + 1;
                      final selected = starIndex <= preferredStar;
                      return IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () =>
                            setState(() => preferredStar = starIndex),
                        icon: Icon(
                          selected
                              ? Icons.star
                              : Icons.star_border,
                          color: selected
                              ? const Color(0xFFFFB300)
                              : Colors.grey,
                          size: 22,
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 8),
                  // Number of Room type (Suite / Double / Single)
                  const Text(
                    'No. of Room',
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      _roomCounter(
                        label: 'Suite',
                        icon: Icons.king_bed_rounded,
                        value: suiteRooms,
                        onChanged: (v) =>
                            setState(() => suiteRooms = v),
                      ),
                      _roomCounter(
                        label: 'Double Bed',
                        icon: Icons.bed_rounded,
                        value: doubleRooms,
                        onChanged: (v) =>
                            setState(() => doubleRooms = v),
                      ),
                      _roomCounter(
                        label: 'Single Bed',
                        icon: Icons.single_bed_rounded,
                        value: singleRooms,
                        onChanged: (v) =>
                            setState(() => singleRooms = v),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),
                  _switchTile(
                    title: 'Include Meals',
                    value: includeMeals,
                    onChanged: (v) =>
                        setState(() => includeMeals = v),
                  ),

                  const SizedBox(height: 16),
                  _sectionTitle('Transportation Type'),
                  const SizedBox(height: 8),
                  _dropdownField(
                    value: selectedTransport,
                    items: const [
                      'Basic Car A (2 - 4 People)',
                      'Van (4 - 8 People)',
                      'Bus (20 - 30 People)',
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => selectedTransport = v);
                      }
                    },
                  ),

                  const SizedBox(height: 16),
                  _sectionTitle('Trip Details'),
                  const SizedBox(height: 8),
                  _dropdownField(
                    label: 'Trip length',
                    value: tripLength,
                    items: const [
                      '1 Day (Apr 27 - 28)',
                      '3 Days (May 01 - 03)',
                      '5 Days (Jun 10 - 15)',
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => tripLength = v);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  _destinationSelector(destinationSummary),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // ---- BOTTOM BUTTON ----
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, -2),
                )
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D8AFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  Get.to(() => const SelectTravelAgentPage());
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Next: tampilkan daftar Travel Agent (portfolio).',
                      ),
                    ),
                  );
                },
                child: const Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Travel Agent',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios,
                        color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- WIDGET BANTUAN ----------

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

  Widget _segmentedButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: selected
                  ? const Color(0xFF0D8AFF)
                  : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _switchTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        Switch(
          value: value,
          activeColor: const Color(0xFF0D8AFF),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _dropdownField({
    String? label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding:
                const EdgeInsets.only(bottom: 4),
            child: Text(
              label,
              style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey),
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(8),
            border: Border.all(
              color: Colors.grey.shade300,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(e),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _roomCounter({
    required String label,
    required IconData icon,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Expanded(
      child: Container(
        margin:
            const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(8),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 18,
                color: const Color(0xFF0D8AFF)),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 11),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: value > 0
                      ? () => onChanged(value - 1)
                      : null,
                  child: const Icon(
                    Icons.remove,
                    size: 16,
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(
                          horizontal: 6),
                  child: Text(
                    '$value',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () =>
                      onChanged(value + 1),
                  child: const Icon(
                    Icons.add,
                    size: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _destinationSelector(String summary) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Destination',
          style: TextStyle(
              fontSize: 13,
              color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Container(
          padding:
              const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(8),
            border: Border.all(
              color: Colors.grey.shade300,
            ),
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Text(
                summary,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF0D8AFF),
                ),
              ),
              const Icon(
                Icons.add_location_alt_outlined,
                size: 18,
                color: Color(0xFF0D8AFF),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
