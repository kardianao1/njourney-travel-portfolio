import 'package:flutter/material.dart';
import 'package:onjourney_mobile/core/services/api_service.dart'; // Pastikan path import benar
import 'common_selection_modal.dart'; 

class TravelAgentFilterModal extends StatefulWidget {
  const TravelAgentFilterModal({super.key});

  @override
  State<TravelAgentFilterModal> createState() => _TravelAgentFilterModalState();
}

class _TravelAgentFilterModalState extends State<TravelAgentFilterModal> {
  // --- VARIABEL UNTUK MENAMPUNG DATA DARI API ---
  List<String> _apiCountries = [];
  List<String> _apiDestinations = [];
  List<String> _apiCurrencies = [];
  List<Map<String, String>> _apiLanguages = [];
  bool _isSyncing = true; // Status loading data master

  // --- VARIABEL STATE PILIHAN USER ---
  String _selectedCountry = "Indonesia"; 
  String _selectedLanguage = "English";
  String _selectedDestination = "Bali";
  String _selectedCurrency = "IDR (Indonesian Rupiah)";
  String _selectedAccomodation = "Hotel"; 
  RangeValues _rangeValues = const RangeValues(0, 50000000);

  // Data List Statis untuk Akomodasi (Karena tidak ada di API prioritized)
  final List<String> _accomodations = ["Hotel", "Villa", "Resort", "Apartment"];

  @override
  void initState() {
    super.initState();
    _loadFilterData(); // Panggil API saat modal dibuka
  }

  // FUNGSI MENGAMBIL DATA DARI API COMMON_DATA
  void _loadFilterData() async {
  setState(() => _isSyncing = true);
  
  try {
    // Jalankan 3 API utama dulu
    final results = await Future.wait([
      ApiService().getMasterCountries(),
      ApiService().getMasterCurrencies(),
      ApiService().getMasterLanguages(),
    ]);

    if (mounted) {
      setState(() {
        _apiCountries = results[0] as List<String>;
        _apiCurrencies = results[1] as List<String>;
        _apiLanguages = results[2] as List<Map<String, String>>;
        
        // Update default jika data ada
        if (_apiCountries.isNotEmpty) _selectedCountry = _apiCountries.first;
        if (_apiCurrencies.isNotEmpty) _selectedCurrency = _apiCurrencies.first;
        
        _isSyncing = false;
      });
    }
  } catch (e) {
    if (mounted) setState(() => _isSyncing = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // HEADER
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.blue),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Center(
                    child: Text("All Filter", style: TextStyle(color: Colors.blue, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),

          // CONTENT
          Expanded(
            child: _isSyncing 
            ? const Center(child: CircularProgressIndicator()) // Loading saat ambil data master
            : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // 1. LANGUAGE (Dinamis dari API)
                _sectionTitle("Travel Guide Language"),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10, runSpacing: 10,
                  children: _apiLanguages.isEmpty 
                  ? [const Text("No languages available", style: TextStyle(fontSize: 12, color: Colors.grey))]
                  : _apiLanguages.map((lang) {
                      return _buildSelectableChip(_getEmoji(lang['name']!), lang['name']!);
                    }).toList(),
                ),

                const SizedBox(height: 24),

                // 2. COUNTRY (Dinamis dari API)
                _sectionTitle("Country"),
                const SizedBox(height: 8),
                _buildModalTrigger(
                  title: "Select country",
                  value: _selectedCountry,
                  items: _apiCountries,
                  onChanged: (val) => setState(() => _selectedCountry = val),
                ),

                const SizedBox(height: 24),

                // 3. DESTINATION (Dinamis dari API)
                _sectionTitle("Destination"),
                const SizedBox(height: 8),
                _buildModalTrigger(
                  title: "Select destination",
                  value: _selectedDestination,
                  items: _apiDestinations.isEmpty ? ["Bali"] : _apiDestinations,
                  onChanged: (val) => setState(() => _selectedDestination = val),
                ),

                const SizedBox(height: 24),

                // 4. CURRENCY (Dinamis dari API)
                _sectionTitle("Currency"),
                const SizedBox(height: 8),
                _buildModalTrigger(
                  title: "Select currency",
                  value: _selectedCurrency,
                  items: _apiCurrencies.isEmpty ? ["IDR (Indonesian Rupiah)"] : _apiCurrencies,
                  onChanged: (val) => setState(() => _selectedCurrency = val),
                ),

                const SizedBox(height: 24),

                // 5. PRICE RANGE
                _sectionTitle("Price Range"),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("IDR ${_formatCurrency(_rangeValues.start)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Text("IDR ${_formatCurrency(_rangeValues.end)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                SliderTheme(
                  data: SliderThemeData(activeTrackColor: Colors.blue, inactiveTrackColor: Colors.blue[100], thumbColor: Colors.blue, trackHeight: 2.0),
                  child: RangeSlider(
                    values: _rangeValues,
                    min: 0,
                    max: 50000000,
                    divisions: 100,
                    onChanged: (values) => setState(() => _rangeValues = values),
                  ),
                ),

                const SizedBox(height: 24),

                // 6. ACCOMODATION
                _sectionTitle("Accomodation Type"),
                const SizedBox(height: 8),
                _buildModalTrigger(
                  title: "Select accomodation type",
                  value: _selectedAccomodation,
                  items: _accomodations,
                  onChanged: (val) => setState(() => _selectedAccomodation = val),
                ),

                const SizedBox(height: 40),
                
                // BUTTON APPLY
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                    ),
                    onPressed: () {
                      // MENGIRIM DATA KEMBALI KE HALAMAN LIST
                      Navigator.pop(context, {
                        'country': _selectedCountry,
                        'language': _selectedLanguage,
                        'min_price': _rangeValues.start,
                        'max_price': _rangeValues.end,
                        'accommodation': _selectedAccomodation,
                      });
                    },
                    child: const Text("Apply Filter", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildModalTrigger({
    required String title,
    required String value,
    required List<String> items,
    required Function(String) onChanged,
  }) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (context) => CommonSelectionModal(
            title: title,
            items: items,
            selectedItem: value,
            onItemSelected: onChanged,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87), overflow: TextOverflow.ellipsis)),
            const Icon(Icons.arrow_drop_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.w500));

  Widget _buildSelectableChip(String emoji, String label) {
    bool isSelected = _selectedLanguage == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedLanguage = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.05) : Colors.white,
          border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min, 
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)), 
            const SizedBox(width: 8), 
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isSelected ? Colors.blue : Colors.black87))
          ]
        ),
      ),
    );
  }

  // Fungsi Pembantu Emoji Bendera
  String _getEmoji(String lang) {
    String l = lang.toLowerCase();
    if (l.contains("eng")) return "🇬🇧";
    if (l.contains("ind")) return "🇮🇩";
    if (l.contains("jap")) return "🇯🇵";
    if (l.contains("chi") || l.contains("man")) return "🇨🇳";
    if (l.contains("fre")) return "🇫🇷";
    if (l.contains("rus")) return "🇷🇺";
    return "🏳️";
  }

  String _formatCurrency(double value) {
    if (value == 0) return "0";
    if (value >= 1000000) return "${(value / 1000000).toStringAsFixed(0)}jt";
    return value.toStringAsFixed(0);
  }
}