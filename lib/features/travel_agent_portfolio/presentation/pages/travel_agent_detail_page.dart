import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:onjourney_mobile/core/services/api_service.dart';
import 'package:onjourney_mobile/features/home/data/models/destination_model.dart';
import 'package:onjourney_mobile/models/travel_agent_model.dart';
import 'package:onjourney_mobile/models/travel_package_model.dart';
import 'agent_package_detail_page.dart';
import 'reviews_page.dart';
import 'gallery_photo_view_page.dart';

class TravelAgentDetailPage extends StatefulWidget {
  final int agentId;
  final String agentNamePreview;
  final bool isOnlinePreview;

  const TravelAgentDetailPage({
    super.key,
    required this.agentId,
    this.agentNamePreview = "Loading...",
    this.isOnlinePreview = false,
  });

  @override
  State<TravelAgentDetailPage> createState() => _TravelAgentDetailPageState();
}

class _TravelAgentDetailPageState extends State<TravelAgentDetailPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // -- State Variables --
  List<DestinationModel> _selectedDestinations = [];
  List<String> _vehicleList = ["Standard Car"];
  String? _selectedTransport;
  String? _selectedVehicle;
  bool _includeHotel = false;
  bool _includeMeals = false;
  int _preferredStar = 0;
  int _totalGuest = 0;
  bool _isSaving = false;

  late Future<TravelAgentModel> _agentDetailFuture;
  late Future<List<TravelPackageModel>> _agentPackagesFuture;

  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'IDR ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _agentDetailFuture = ApiService().getAgentDetail(widget.agentId);
    _agentPackagesFuture = ApiService().getPackagesByAgentId(widget.agentId);
    _loadInitialData();
  }

  void _loadInitialData() async {
    final vehicles = await ApiService().getVehicles();
    if (mounted) {
      setState(() {
        _vehicleList = vehicles.isNotEmpty ? vehicles : ["Standard Car"];
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- LOGIC FUNCTIONS ---

  void _handleSavePlan() async {
    if (_selectedDestinations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pilih minimal 1 destinasi")));
      return;
    }
    setState(() => _isSaving = true);
    final int? planId = await ApiService().createCustomPlan(
      name: "Plan with ${widget.agentNamePreview}",
      guests: _totalGuest,
      stars: _preferredStar,
      includeMeals: _includeMeals,
      includeHotel: _includeHotel,
    );
    if (planId != null) {
      for (var dest in _selectedDestinations) {
        await ApiService().addDestinationToPlan(planId, dest.id);
      }
      setState(() {
        _isSaving = false;
        _selectedDestinations.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rencana berhasil disimpan!")));
    } else {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal menyimpan ke server.")));
    }
  }

  void _showPickDestination() async {
    final all = await ApiService().getAllDestinations();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Pilih Destinasi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: all.length,
                itemBuilder: (context, index) {
                  final d = all[index];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: d.thumbnailUrl.isNotEmpty 
                        ? Image.network(d.thumbnailUrl, width: 45, height: 45, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.map))
                        : const Icon(Icons.map),
                    ),
                    title: Text(d.name),
                    subtitle: Text(d.cityName),
                    trailing: const Icon(Icons.add_circle_outline, color: Colors.blue),
                    onTap: () {
                      setState(() => _selectedDestinations.add(d));
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TravelAgentModel>(
      future: _agentDetailFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final agent = snapshot.data;
        final name = agent?.name ?? widget.agentNamePreview;
        final isOnline = agent?.isOnline ?? widget.isOnlinePreview;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white, elevation: 0,
            leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.blue), onPressed: () => Navigator.pop(context)),
            title: Text(name, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          body: Column(
            children: [
              TabBar(
                controller: _tabController,
                labelColor: Colors.blue, unselectedLabelColor: Colors.grey, indicatorColor: Colors.blue,
                tabs: const [Tab(text: "Info"), Tab(text: "Plan Your Trip")],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildInfoTab(agent),
                    _buildPlanTab(agent?.languages ?? []),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- UI COMPONENTS ---

  // ================= TAB INFO (VERSI FINAL SESUAI UI) =================
Widget _buildInfoTab(TravelAgentModel? agent) {
  if (agent == null) return const Center(child: CircularProgressIndicator());

  return SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. OUR REPUTATION
        _subLabel("Our Reputation"),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ratingRow("Travel Agent", agent.rating, 150), // 150 & 100 bisa di-hardcode jika tdk ada di API
                const SizedBox(height: 8),
                _ratingRow("Tour Guide", agent.guideRating, 10),
                const SizedBox(height: 8),
                _ratingRow("Package", agent.packageRating, 100),
              ],
            ),
            const Spacer(),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => ReviewsPage(packageId: widget.agentId))),
              child: Row(children: const [
                Text("See Reviews  ", style: TextStyle(fontSize: 12, color: Colors.blue, fontWeight: FontWeight.w600)),
                Icon(Icons.chevron_right, size: 16, color: Colors.blue)
              ]),
            )
          ],
        ),

        const SizedBox(height: 24),

        // 2. PROFILE SECTION
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFFE5E7EB),
                  backgroundImage: agent.imageUrl.isNotEmpty ? NetworkImage(agent.imageUrl) : null,
                  child: agent.imageUrl.isEmpty ? const Icon(Icons.person, color: Colors.grey) : null,
                ),
                const SizedBox(height: 8),
                // Badge Dinamis
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(agent.tier, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                )
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(agent.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 6),
                  Text(
                    agent.description.isNotEmpty ? agent.description : "No description available for this agent.",
                    style: const TextStyle(color: Colors.grey, fontSize: 12, height: 1.5),
                  ),
                ],
              ),
            )
          ],
        ),

        const SizedBox(height: 24),
        const Divider(thickness: 1, color: Color(0xFFF3F4F6)),
        const SizedBox(height: 16),

        // 3. ACTION BUTTONS
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _actionButton(Icons.qr_code_scanner, "Agent ID"),
            _actionButton(Icons.share_outlined, "Share"),
            _actionButton(Icons.bookmark_border, "Save"),
          ],
        ),

        const SizedBox(height: 16),
        const Divider(thickness: 1, color: Color(0xFFF3F4F6)),
        const SizedBox(height: 24),

        // 4. LANGUAGES (BERJEJER KE SAMPING)
        _subLabel("Travel Guide Language"),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: agent.languages.map((l) => _flagChip(l)).toList(),
        ),

        const SizedBox(height: 30),

        // 5. TRAVEL PACKAGES
        _subLabel("Travel Package (${agent.packageRating > 0 ? 'Dinamis' : '2'})"),
        const SizedBox(height: 16),
        FutureBuilder<List<TravelPackageModel>>(
          future: _agentPackagesFuture,
          builder: (context, snapshot) {
            final pkgs = snapshot.data ?? [];
            if (pkgs.isEmpty) return const Text("No packages available.", style: TextStyle(color: Colors.grey, fontSize: 12));
            return SizedBox(
              height: 270,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: pkgs.length,
                itemBuilder: (c, i) => _packageCard(pkgs[i]),
              ),
            );
          },
        ),

        const SizedBox(height: 30),

        // 6. TRAVEL ACTIVITIES (FOTO ASLI DARI API)
        _subLabel("Travel Activities"),
        const SizedBox(height: 12),
        agent.activityFeeds.isEmpty
            ? const Text("No activities documented", style: TextStyle(color: Colors.grey, fontSize: 12))
            : SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: agent.activityFeeds.length,
                  itemBuilder: (context, index) {
                    return _activityImage(agent.activityFeeds[index].image, agent.activityFeeds);
                  },
                ),
              ),
        const SizedBox(height: 40),
      ],
    ),
  );
}

// --- HELPER UNTUK BENDERA OTOMATIS ---
String _getEmoji(String lang) {
  String l = lang.toLowerCase();
  if (l.contains("eng")) return "🇬🇧";
  if (l.contains("ind")) return "🇮🇩";
  if (l.contains("jap")) return "🇯🇵";
  if (l.contains("chi") || l.contains("man")) return "🇨🇳";
  if (l.contains("rus")) return "🇷🇺";
  if (l.contains("fre")) return "🇫🇷";
  return "🏳️";
}

Widget _flagChip(String lang) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Colors.grey.shade200),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_getEmoji(lang), style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text(lang, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    ),
  );
}

// --- HELPER UNTUK RATING DINAMIS ---
Widget _ratingRow(String label, double rating, int count) {
  // Jika rating 0, beri warna orange, jika bagus beri warna hijau
  Color color = (rating <= 0.0) ? Colors.orange : Colors.green;
  return Row(children: [
    Icon(Icons.star, size: 14, color: color),
    const SizedBox(width: 4),
    Text(
      rating.toStringAsFixed(1), 
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)
    ),
    const SizedBox(width: 8),
    Text(label, style: const TextStyle(fontSize: 13, color: Colors.black87)),
    Text(" ($count)", style: const TextStyle(fontSize: 12, color: Colors.grey)),
  ]);
}

  Widget _buildPlanTab(List<String> languages) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _subLabel("Travel Guide Language"),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: languages.map((l) => _flagChip(l)).toList()),
          const SizedBox(height: 24),
          _subLabel("Accomodation"),
          _buildSwitchTile("Include Hotel", _includeHotel, (v) => setState(() => _includeHotel = v)),
          _buildStarPicker(),
          _buildSwitchTile("Include Meals", _includeMeals, (v) => setState(() => _includeMeals = v)),
          _buildGuestCounter(),
          const SizedBox(height: 24),
          _subLabel("Transporation Type"),
          const SizedBox(height: 8),
          _buildDropdown("Select type", ["Standard", "Luxury"], _selectedTransport, (v) => setState(() => _selectedTransport = v)),
          const SizedBox(height: 16),
          _subLabel("Vehicle"),
          const SizedBox(height: 8),
          _buildDropdown("Select vehicle", _vehicleList, _selectedVehicle, (v) => setState(() => _selectedVehicle = v)),
          const SizedBox(height: 24),
          _subLabel("Destination"),
          ..._selectedDestinations.map((d) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.location_on, color: Colors.blue, size: 20),
            title: Text(d.name, style: const TextStyle(fontSize: 14)),
            trailing: IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() => _selectedDestinations.remove(d))),
          )),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _showPickDestination,
            child: Container(
              width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
              child: Center(child: Text("+ Add Travel Destination", style: TextStyle(color: Colors.grey[600], fontSize: 13))),
            ),
          ),
          const SizedBox(height: 30),
          if (_selectedDestinations.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _handleSavePlan,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: _isSaving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text("Simpan Rencana", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  // --- HELPERS ---

  Widget _buildDropdown(String hint, List<String> items, String? value, void Function(String?)? onChanged) {
    List<String> cleanItems = items.toSet().toList();
    String? safeValue = cleanItems.contains(value) ? value : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey[200]!), borderRadius: BorderRadius.circular(12)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true, hint: Text(hint, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
          value: safeValue,
          items: cleanItems.map((i) => DropdownMenuItem(value: i, child: Text(i, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  

  
  Widget _buildStarPicker() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Text("Preferred Star", style: TextStyle(fontSize: 14)),
      Row(children: List.generate(5, (i) => GestureDetector(onTap: () => setState(() => _preferredStar = i + 1), child: Padding(padding: const EdgeInsets.all(4.0), child: Icon(i < _preferredStar ? Icons.star : Icons.star_border, color: i < _preferredStar ? Colors.orange : Colors.grey[300], size: 20))))),
    ]);
  }

  Widget _buildGuestCounter() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Text("Total Guest", style: TextStyle(fontSize: 14)),
      Row(children: [
        _counterBtn(Icons.remove, () => setState(() => _totalGuest > 0 ? _totalGuest-- : null)),
        Container(width: 40, alignment: Alignment.center, child: Text("$_totalGuest", style: const TextStyle(fontWeight: FontWeight.bold))),
        _counterBtn(Icons.add, () => setState(() => _totalGuest++)),
      ]),
    ]);
  }

  Widget _packageCard(TravelPackageModel pkg) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => AgentPackageDetailPage(package: pkg))),
      child: Container(
        width: 220, margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey[100]!)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(16)), child: Image.network(pkg.thumbnailUrl, height: 120, width: double.infinity, fit: BoxFit.cover)),
          Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(pkg.name, maxLines: 2, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            Text(_currencyFormat.format(pkg.price), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 13)),
          ]))
        ]),
      ),
    );
  }

  Widget _subLabel(String text) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(text, style: TextStyle(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.bold)));
  Widget _counterBtn(IconData icon, VoidCallback onTap) => IconButton(icon: Icon(icon, size: 18), onPressed: onTap);
  Widget _buildSwitchTile(String t, bool v, Function(bool) c) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(t), Switch(value: v, onChanged: c, activeColor: Colors.blue)]);
  Widget _actionButton(IconData icon, String label) {
  return Column(
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.05),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.blue, size: 22),
      ),
      const SizedBox(height: 8),
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
    ],
  );
}
Widget _activityImage(String url, List<ActivityFeed> allActivities) {
  return GestureDetector(
    onTap: () {
      // Navigasi ke halaman Gallery View (Pastikan file gallery_photo_view_page.dart ada)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (c) => GalleryPhotoViewPage(
            images: allActivities.map((e) => e.image).toList(),
          ),
        ),
      );
    },
    child: Container(
      margin: const EdgeInsets.only(right: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder: (c, e, s) => Container(
            width: 100,
            height: 100,
            color: Colors.grey[200],
            child: const Icon(Icons.broken_image, color: Colors.grey),
          ),
        ),
      ),
    ),
  );
}
}