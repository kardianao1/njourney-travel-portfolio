import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:onjourney_mobile/core/services/api_service.dart';
import 'package:onjourney_mobile/features/home/data/models/destination_model.dart';
import 'package:onjourney_mobile/features/travel_agent_portfolio/presentation/package_customise_page.dart';
import 'package:onjourney_mobile/models/travel_package_model.dart';
import 'trip_date_modal.dart';

class AgentPackageDetailPage extends StatefulWidget {
  final TravelPackageModel package;
  const AgentPackageDetailPage({super.key, required this.package});

  @override
  State<AgentPackageDetailPage> createState() => _AgentPackageDetailPageState();
}

class _AgentPackageDetailPageState extends State<AgentPackageDetailPage> {
  DateTimeRange? _selectedDateRange;
  bool _isCustomized = false;
  bool _isBooking = false;
  
  // Data dari Customise
  Map<String, dynamic>? _customData;
  double _extraPrice = 0;

  final _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'IDR ', decimalDigits: 0);

  String get _dateText {
    if (_selectedDateRange == null) return "Pick date(s)";
    int days = widget.package.durationDays;
    DateTime end = _selectedDateRange!.start.add(Duration(days: days - 1));
    return "$days Days (${DateFormat('MMM dd').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd').format(end)})";
  }

  @override
  Widget build(BuildContext context) {
    bool isDateSelected = _selectedDateRange != null;
    final pkg = widget.package;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.blue), onPressed: () => Navigator.pop(context)),
        title: Text(pkg.name, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16), overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel("Provided by"),
                    const SizedBox(height: 12),
                    _buildMiniAgentCard(pkg),
                    const SizedBox(height: 24),

                    _sectionLabel("Trip Date (${pkg.durationDays} Days Trip)"),
                    const SizedBox(height: 8),
                    _buildDateSelector(isDateSelected),

                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(pkg.thumbnailUrl, height: 200, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(height: 200, color: Colors.grey[300])),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.green),
                        const SizedBox(width: 4),
                        Text(pkg.packageRating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green)),
                        const SizedBox(width: 4),
                        const Text("(100 Reviews)", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(pkg.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 16),

                    _sectionLabel("Travel Guide Language"),
                    const SizedBox(height: 4),
                   Text(
                        _isCustomized && _customData?['selected_languages'] != null
                            ? (_customData?['selected_languages'] as List).join(", ")
                            : pkg.languages.join(", "),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                   ),

                    const SizedBox(height: 16),
                    _sectionLabel("Accomodation & Inclusion"),
                    const SizedBox(height: 8),
                    
                    // --- INKLUSI DINAMIS (Berdasarkan Customise) ---
                    _buildInfoItem(Icons.hotel, _isCustomized 
                        ? "Hotel (${_customData?['preferred_star']}-Star Preferred)" 
                        : "Hotel (3-Star Preferred)"),
                    _buildInfoItem(Icons.people, _isCustomized 
                        ? "${_customData?['total_guest']} Total Guest(s)" 
                        : "${pkg.durationDays + 1} Total Guest(s)"),
                    
                    _buildInfoItem(
                      Icons.directions_car, _isCustomized 
                          ? (_customData?['transport']?.toString() ?? pkg.transportType)
                          : pkg.transportType
                    ),

                    _buildInfoItem(
                      Icons.car_rental, // Gunakan ikon car_rental agar beda
                      _isCustomized 
                          ? (_customData?['vehicle']?.toString() ?? "Mitsubishi X-Pander")
                          : "Mitsubishi X-Pander", // Default
                    ),

                    const SizedBox(height: 24),
                    _buildCarbonInfoBox(pkg.carbonFootprint),
                    const SizedBox(height: 24),

                    _sectionLabel("Travel Activities"),
                    const SizedBox(height: 12),
                    pkg.activityFeeds.isEmpty
                        ? const Text("No activities documented", style: TextStyle(color: Colors.grey, fontSize: 12))
                        : SizedBox(
                            height: 120,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: pkg.activityFeeds.length,
                              itemBuilder: (context, index) {
                                final activity = pkg.activityFeeds[index];
                                return Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  width: 150,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    image: DecorationImage(image: NetworkImage(activity.image), fit: BoxFit.cover),
                                  ),
                                  alignment: Alignment.bottomLeft,
                                  padding: const EdgeInsets.all(8),
                                  child: Text(activity.title, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 4, color: Colors.black)])),
                                );
                              },
                            ),
                          ),
                    const SizedBox(height: 24),

                    _sectionLabel("Destination"),
                    const SizedBox(height: 12),
                    _isCustomized && _customData?['custom_itinerary'] != null
                      ? ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: (_customData!['custom_itinerary'] as List).length,
                          itemBuilder: (context, index) {
                            // Ambil data dari hasil kustomisasi
                            final DestinationModel dest = (_customData!['custom_itinerary'] as List)[index];
                            
                            return _buildTimelineItem(
                              index + 1,
                              "${dest.name} (${dest.cityName})",
                              isLast: index == (_customData!['custom_itinerary'] as List).length - 1,
                            );
                          },
                        )
                      : FutureBuilder<List<DestinationModel>>(
                          future: ApiService().getAllDestinations(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }

                            List<DestinationModel> allDests = snapshot.data ?? [];
                            if (allDests.isEmpty) return const Text("No destinations info");

                            // Logika shuffle default (sebelum dikustom)
                            var randomSeed = Random(widget.package.id);
                            List<DestinationModel> shuffled = List.from(allDests)..shuffle(randomSeed);
                            int countToDisplay = widget.package.durationDays > 0 ? widget.package.durationDays : 3;
                            final displayList = shuffled.take(countToDisplay).toList();

                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: displayList.length,
                              itemBuilder: (context, index) {
                                final dest = displayList[index];
                                String cleanCity = (dest.cityName == null || dest.cityName.toLowerCase() == "null") ? "Bali" : dest.cityName;
                                return _buildTimelineItem(
                                  index + 1,
                                  "${dest.name} ($cleanCity)",
                                  isLast: index == displayList.length - 1,
                                );
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 30),

                        if (_isCustomized)
                          Row(
                            children: [
                              Expanded(child: _buildCustomButton("Revert", Icons.undo, () => setState(() { _isCustomized = false; _extraPrice = 0; }))),
                              const SizedBox(width: 12),
                              Expanded(child: _buildCustomButton("Customise", Icons.edit, _goToCustomisePage)),
                            ],
                          )
                        else
                          SizedBox(width: double.infinity, child: _buildCustomButton("Customise", Icons.edit, _goToCustomisePage)),
                      ],
                    ),
                  ),
                ),
              ),

          // FOOTER DENGAN HARGA DINAMIS
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total", style: TextStyle(fontSize: 12, color: Colors.black87)),
                    Text(_currencyFormat.format(pkg.price + _extraPrice), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
                const SizedBox(height: 12),
                if (isDateSelected)
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isBooking ? null : _handleBooking,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: _isBooking 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("Continue to Payment", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- LOGIC FUNCTIONS ---

  void _goToCustomisePage() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (c) => const PackageCustomisePage()));
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _isCustomized = true;
        _customData = result;
        _extraPrice = (result['extra_cost'] ?? 0).toDouble();
      });
    }
  }

  void _handleBooking() async {
    setState(() => _isBooking = true);
    bool success = await ApiService().bookPackage(
      packageId: widget.package.id,
     totalGuest: _isCustomized ? (_customData?['total_guest'] as int? ?? 1) : 1,
      startDate: DateFormat('yyyy-MM-dd').format(_selectedDateRange!.start),
    );
    setState(() => _isBooking = false);
    if (success) _showSuccessDialog();
    else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Booking Failed. Try again.")));
  }

  // --- HELPERS ---

  Widget _buildMiniAgentCard(TravelPackageModel pkg) {
    String rankLabel = pkg.agentRank >= 3 ? "Titanium" : (pkg.agentRank >= 2 ? "Gold" : "Bronze");
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(radius: 20, backgroundImage: (pkg.agentLogo != null && pkg.agentLogo!.isNotEmpty) ? NetworkImage(pkg.agentLogo!) : null),
              const SizedBox(width: 12),
              Expanded(child: Text(pkg.agentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]), borderRadius: BorderRadius.circular(8)),
                child: Text(rankLabel, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem("Travel Agent", pkg.agentRating),
              _buildStatItem("Tour Guide", pkg.agentGuideRating),
              _buildStatItem("Package", pkg.packageRating),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, double rating) {
    Color color = (rating <= 0.0) ? Colors.orange : Colors.green;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 4),
        Row(children: [Icon(Icons.star, size: 12, color: color), const SizedBox(width: 4), Text(rating.toStringAsFixed(1), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color))]),
      ],
    );
  }

  Widget _buildTimelineItem(int number, String text, {required bool isLast}) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(width: 24, height: 24, decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle), alignment: Alignment.center, child: Text("$number", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
            if (!isLast) Expanded(child: Container(width: 1, margin: const EdgeInsets.symmetric(vertical: 4), decoration: const BoxDecoration(color: Colors.grey))),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(child: Padding(padding: const EdgeInsets.only(top: 4, bottom: 24), child: Text(text, style: const TextStyle(color: Colors.blue, fontSize: 13)))),
      ],
    ),
  );

  Widget _buildInfoItem(IconData i, String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Icon(i, size: 16, color: Colors.black54), const SizedBox(width: 10), Text(t, style: const TextStyle(fontSize: 13))]));
  Widget _sectionLabel(String t) => Text(t, style: TextStyle(color: Colors.grey[400], fontSize: 12));
  Widget _buildCarbonInfoBox(String val) => Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(12)), child: Row(children: [const Icon(Icons.info_outline, size: 20, color: Colors.blue), const SizedBox(width: 12), Expanded(child: Text("This trip offsets $val automatically.", style: const TextStyle(color: Color(0xFF0C4A6E), fontSize: 13)))]));
  Widget _buildCustomButton(String l, IconData i, VoidCallback o) => ElevatedButton.icon(onPressed: o, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), padding: const EdgeInsets.symmetric(vertical: 12)), icon: Icon(i, size: 16, color: Colors.white), label: Text(l, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)));
  
  Widget _buildDateSelector(bool isDateSelected) => GestureDetector(
  onTap: () async {
    // 1. Tampilkan modal dan TUNGGU (await) hasilnya
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Agar tidak overflow
      backgroundColor: Colors.transparent,
      builder: (context) => const TripDateModal(),
    );

    // 2. Jika user memilih tanggal (result tidak null)
    if (result != null && result is DateTimeRange) {
      setState(() {
        _selectedDateRange = result; // Simpan ke variabel utama
      });
      
      // Print untuk memastikan data masuk di console
      print("Tanggal Terpilih: ${_selectedDateRange!.start}");
    }
  },
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Text ini akan otomatis berubah karena memanggil getter _dateText
        Text(
          _dateText, 
          style: TextStyle(
            color: isDateSelected ? Colors.black87 : Colors.grey[400],
            fontWeight: FontWeight.w500
          )
        ),
        const Icon(Icons.arrow_drop_down, color: Colors.black54),
      ],
    ),
  ),
);

  void _showSuccessDialog() {
    showDialog(
      context: context, barrierDismissible: false,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.check_circle, color: Colors.green, size: 80), const SizedBox(height: 16), const Text("Berhasil!", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), const SizedBox(height: 8), const Text("Pesanan paket Anda telah berhasil dikirim ke agen.", textAlign: TextAlign.center)]),
        actions: [TextButton(onPressed: () { Navigator.pop(c); Navigator.pop(context); }, child: const Text("OK"))],
      ),
    );
  }
}