import 'package:flutter/material.dart';
import 'package:onjourney_mobile/core/services/api_service.dart';
import 'package:onjourney_mobile/models/travel_agent_model.dart';
import 'travel_agent_filter_modal.dart';
import 'travel_agent_detail_page.dart';

class TravelAgentListPage extends StatefulWidget {
  const TravelAgentListPage({super.key});

  @override
  State<TravelAgentListPage> createState() => _TravelAgentListPageState();
}

class _TravelAgentListPageState extends State<TravelAgentListPage> {
  // --- STATE VARIABLES (Ganti FutureBuilder dengan ini) ---
  List<TravelAgentModel> _allAgents = [];       // Data Master (Semua)
  List<TravelAgentModel> _displayedAgents = []; // Data Tampil (Hasil Filter)
  bool _isLoading = true;                       // Status Loading
  String _errorMessage = '';                    // Pesan Error

  // Variabel untuk Chip Filter yang sedang aktif
  String? _activeCountryFilter;

  @override
  void initState() {
    super.initState();
    _fetchData(); // Ambil data saat aplikasi dibuka
  }

  // 1. Fungsi Ambil Data API
  Future<void> _fetchData() async {
    try {
      final agents = await ApiService().getTravelAgents();
      if (mounted) {
        setState(() {
          _allAgents = agents;
          _displayedAgents = agents; // Awalnya tampilkan semua
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  // 2. Fungsi Tampilkan Modal Filter
  void _showFilterModal() async {
    // Tunggu data balik dari Modal
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const TravelAgentFilterModal(),
    );

    // Jika user klik "Apply Filter", proses datanya
    if (result != null && result is Map<String, dynamic>) {
      _applyFilter(result);
    }
  }

  // 3. Logika Filter (Penyaringan Data)
  void _applyFilter(Map<String, dynamic> filters) {
  setState(() {
    _isLoading = true;
  });

  // Ambil kriteria dari Modal Filter
  String selectedCountry = filters['country'] ?? "All";
  String selectedLanguage = filters['language'] ?? "All";
  double minPrice = filters['min_price'] ?? 0.0;
  double maxPrice = filters['max_price'] ?? 50000000.0;
  String accType = filters['accommodation'] ?? "All";

  setState(() {
    // PROSES PENYARINGAN (100% Beroperasi secara lokal)
    _displayedAgents = _allAgents.where((agent) {
      
      // 1. Filter Negara
      bool matchCountry = (selectedCountry == "All") || 
                          (agent.country.toLowerCase() == selectedCountry.toLowerCase());

      // 2. Filter Bahasa
      bool matchLanguage = (selectedLanguage == "All") || 
                           (agent.languages.any((l) => l.contains(selectedLanguage)));

      // 3. Filter Harga (Berdasarkan Starting Price di Model)
      bool matchPrice = agent.startingPrice >= minPrice && agent.startingPrice <= maxPrice;

      // 4. Filter Akomodasi
      bool matchAcc = (accType == "All") || (agent.accommodationType == accType);

      return matchCountry && matchLanguage && matchPrice && matchAcc;
    }).toList();

    _isLoading = false;
    _activeCountryFilter = selectedCountry == "All" ? null : selectedCountry;
  });
}

  // Fungsi Reset Filter (Klik silang di Chip)
  void _resetFilter() {
    setState(() {
      _displayedAgents = List.from(_allAgents); // Reset ke data asli
      _activeCountryFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0.5,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.blue), onPressed: () {}),
        title: const Text("Travel Agent", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // --- BAGIAN FILTER & CHIPS ---
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Filter", style: TextStyle(color: Colors.grey[400])),
                    GestureDetector(
                      onTap: _showFilterModal, // Panggil Modal
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(20)),
                        child: const Row(children: [Icon(Icons.filter_list, color: Colors.white, size: 14), SizedBox(width: 6), Text("Filter", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))]),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 12),
                
                // Chips Horizontal
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Chip Statis
                      _buildChip(label: "Language: ", value: "English", count: 3),
                      const SizedBox(width: 10),
                      
                      // Chip Dinamis (Muncul jika ada filter aktif)
                      if (_activeCountryFilter != null)
                        _buildChip(label: "Country: ", value: _activeCountryFilter!, onTapClose: _resetFilter)
                      else
                        _buildChip(label: "Country: ", value: "Indonesia"), // Default
                    ],
                  ),
                )
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text("300+ Travel Agents Available", style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),

          // --- BAGIAN LIST (MENGGUNAKAN _displayedAgents) ---
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator()) 
              : _errorMessage.isNotEmpty 
                  ? Center(child: Text("Error: $_errorMessage"))
                  : _displayedAgents.isEmpty
                      ? const Center(child: Text("Tidak ada data."))
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _displayedAgents.length,
                          separatorBuilder: (c, i) => const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final agent = _displayedAgents[index];
                            List<String> apiImages = agent.activityFeeds.map((e) => e.image).toList();
                            // Dummy Images
                             final List<String> displayImages = [
                              apiImages.length > 0 ? apiImages[0] : "https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=200",
                              apiImages.length > 1 ? apiImages[1] : "https://images.unsplash.com/photo-1512100356356-de1b84283e18?w=200",
                              apiImages.length > 2 ? apiImages[2] : "https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?w=200",
                            ];

                            return TravelCard(
                              name: agent.name,
                              tierName: agent.tier,
                              isOnline: agent.isOnline,
                              logoUrl: agent.imageUrl,
                              imageUrls: displayImages,
                              ratingAgent: agent.rating, 
                              ratingGuide: agent.guideRating,    
                              ratingPackage: agent.packageRating,
                              onTap: () {
  Navigator.push(
    context, 
    MaterialPageRoute(builder: (context) => TravelAgentDetailPage(
      agentId: agent.id, // <--- KIRIM ID ASLI
      agentNamePreview: agent.name,
      isOnlinePreview: agent.isOnline,
    ))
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

  Widget _buildChip({required String label, required String value, int? count, VoidCallback? onTapClose}) {
    return GestureDetector(
      onTap: onTapClose,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFBAE6FD))),
        child: Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
            if (count != null) ...[const SizedBox(width: 6), Container(width: 20, height: 20, decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle), alignment: Alignment.center, child: Text("+$count", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)))],
            if (onTapClose != null) ...[const SizedBox(width: 8), const Icon(Icons.close, size: 14, color: Colors.grey)]
          ],
        ),
      ),
    );
  }
}

// --- WIDGET TRAVEL CARD (TETAP SAMA SEPERTI YANG TERAKHIR) ---
class TravelCard extends StatelessWidget {
  final String name;
  final String tierName;
  final bool isOnline;
  final List<String> imageUrls;
  final String? logoUrl;
  final VoidCallback? onTap;
  final double ratingAgent;
  final double ratingGuide;
  final double ratingPackage;

  const TravelCard({
    super.key, required this.name, required this.tierName, required this.isOnline, required this.imageUrls, 
    this.logoUrl, this.onTap, required this.ratingAgent, required this.ratingGuide, required this.ratingPackage,
  });

  @override
  Widget build(BuildContext context) {
    List<Color> tierColors = [const Color(0xFFB45309), const Color(0xFF92400E)];
    if (tierName.toLowerCase().contains("titanium")) tierColors = [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)];
    if (tierName.toLowerCase().contains("platinum")) tierColors = [const Color(0xFF22D3EE), const Color(0xFF0EA5E9)];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Column(
          children: [
            Row(children: [
              Container(width: 40, height: 40, decoration: const BoxDecoration(color: Color(0xFFE5E7EB), shape: BoxShape.circle), child: ClipOval(child: logoUrl != null ? Image.network(logoUrl!, fit: BoxFit.cover, errorBuilder: (c,e,s)=>const Icon(Icons.person, color: Colors.grey)) : const Icon(Icons.person, color: Colors.grey))),
              const SizedBox(width: 12),
              Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(gradient: LinearGradient(colors: tierColors), borderRadius: BorderRadius.circular(6)), child: Text(tierName, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500))),
              const SizedBox(width: 6),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: isOnline ? Colors.green : Colors.grey, borderRadius: BorderRadius.circular(6)), child: Text(isOnline ? "Online" : "Day Off", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500))),
            ]),
            const SizedBox(height: 16),
            Row(children: [Expanded(child: _img(imageUrls[0])), const SizedBox(width: 8), Expanded(child: _img(imageUrls[1])), const SizedBox(width: 8), Expanded(child: _img(imageUrls[2]))]),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_buildStat("Travel Agent", ratingAgent), _buildStat("Tour Guide", ratingGuide), _buildStat("Package", ratingPackage)])
          ],
        ),
      ),
    );
  }
  Widget _img(String url) => AspectRatio(aspectRatio: 1, child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(url, fit: BoxFit.cover, errorBuilder: (c,e,s)=>Container(color:Colors.grey[200]))));
  Widget _buildStat(String label, double rating) => Column(
  crossAxisAlignment: CrossAxisAlignment.start, 
  children: [
    Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)), 
    const SizedBox(height: 4), 
    Row(children: [
      Icon(Icons.star, size: 12, color: rating < 4.0 ? Colors.orange : Colors.green), 
      const SizedBox(width: 4), 
      // PERBAIKAN: Gunakan toStringAsFixed(1) untuk membulatkan desimal
      Text(
        rating.toStringAsFixed(1), 
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black54)
      )
    ])
  ]
);
}