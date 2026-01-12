import 'package:flutter/material.dart';
import 'package:onjourney_mobile/core/services/api_service.dart';
import 'package:onjourney_mobile/features/home/data/models/destination_model.dart';
import 'package:onjourney_mobile/features/home/data/models/vehicle_master_model.dart';
import 'package:onjourney_mobile/features/travel_agent_portfolio/presentation/pages/add_destination_modal.dart';

class PackageCustomisePage extends StatefulWidget {
  const PackageCustomisePage({super.key});

  @override
  State<PackageCustomisePage> createState() => _PackageCustomisePageState();
}

class _PackageCustomisePageState extends State<PackageCustomisePage> {
  // --- STATE DATA ---
  final Set<String> _selectedLanguages = {"English"};
  int _totalGuest = 1;
  bool _includeHotel = true;
  int _preferredStar = 3;
  int _suiteCount = 0;
  int _doubleBedCount = 1;
  int _singleBedCount = 0;
  bool _includeMeals = true;
  
  List<DestinationModel> _customItinerary = [];

  // --- API DATA (82 VEHICLES) ---
  List<VehicleMasterModel> _allVehicles = []; 
  List<String> _uniqueCarTypes = [];
  String? _selectedTransportType; // Contoh: "Basic car A"
  VehicleMasterModel? _selectedVehicleObj; // Contoh: "Avanza"

  @override
  void initState() {
    super.initState();
    _fetchVehicleData();
  }

  void _fetchVehicleData() async {
    final data = await ApiService().getVehicleMaster();
    if (mounted) {
      setState(() {
        _allVehicles = data;
        // Ambil kategori unik dari car_type (Basic car A, B, Mini Van, dst)
        _uniqueCarTypes = data.map((e) => e.carType).toSet().toList();
        
        _uniqueCarTypes = data.map((e) {
        String original = e.carType.trim();
        if (original.isEmpty) return "Other";
        // Ubah jadi huruf besar di awal kata (Contoh: basic car -> Basic Car)
        return original[0].toUpperCase() + original.substring(1);
      }).toSet().toList(); // toSet() otomatis hapus duplikat yang sudah seragam
      
      _uniqueCarTypes.sort(); // Urutkan biar rapi A-Z

      if (_uniqueCarTypes.isNotEmpty) {
        _selectedTransportType = _uniqueCarTypes.first;
        _selectedVehicleObj = _allVehicles.firstWhere(
          (v) => v.carType.toLowerCase() == _selectedTransportType!.toLowerCase()
        );
      }
      });
    }
  }

  // --- MODAL PICKERS ---

  void _showTransportTypePicker() {
      _showSelectionModal("Select transportation type", _uniqueCarTypes, _selectedTransportType, (val) {
      setState(() {
        _selectedTransportType = val;
        _selectedVehicleObj = _allVehicles.firstWhere((v) => v.carType == val);
      });
    });
  }

  void _showVehiclePicker() {
    List<String> models = _allVehicles
        .where((v) => v.carType == _selectedTransportType)
        .map((v) => v.model)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildListModal(
        "Select vehicle", 
        models, 
        _selectedVehicleObj?.model, 
        (val) {
          setState(() {
            _selectedVehicleObj = _allVehicles.firstWhere((v) => v.model == val);
          });
        }
      ),
    );
  }

  void _showSelectionModal(String title, List<String> items, String? currentValue, Function(String) onSelect) {
      showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Penting agar sudut atas melengkung
      builder: (context) => _buildListModal(title, items, currentValue, onSelect),
    );
  }

  void _onAddDestinationPressed() async {
  // 1. Munculkan modal yang baru kita buat tadi
  final result = await showModalBottomSheet(
    context: context,
    isScrollControlled: true, // Agar modal bisa tinggi (90% layar)
    backgroundColor: Colors.transparent,
    builder: (context) => const AddDestinationModal(),
  );

  // 2. Jika user memilih destinasi (result tidak null)
  if (result != null && result is DestinationModel) {
    setState(() {
      // Masukkan hasil pilihan ke list itinerary kita
      _customItinerary.add(result);
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.blue), onPressed: () => Navigator.pop(context)),
        title: const Text("Customise", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel("Travel Guide Language"),
                  const SizedBox(height: 12),
                  Wrap(spacing: 10, runSpacing: 10, children: [_chip("🇬🇧", "English"), _chip("🇮🇩", "Indonesia"), _chip("🇯🇵", "Japanese"), _chip("🇨🇳", "Mandarin"), _chip("🇫🇷", "French")]),
                  
                  const SizedBox(height: 24),
                  _sectionLabel("Accomodation"),
                  const SizedBox(height: 16),
                  
                  _rowTitleControl("Total Guest", _counterPill(_totalGuest, (v) => setState(() => _totalGuest = v))),
                  const SizedBox(height: 12),
                  _rowTitleControl("Include Hotel", _iosSwitch(_includeHotel, (v) => setState(() => _includeHotel = v))),
                  
                  const SizedBox(height: 12),
                  // HOTEL CONFIG BOX
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          const Text("Preferred Star", style: TextStyle(fontSize: 13)),
                          Row(children: List.generate(5, (i) => GestureDetector(onTap: () => setState(() => _preferredStar = i + 1), child: Icon(i < _preferredStar ? Icons.star : Icons.star_border, color: i < _preferredStar ? Colors.blue : Colors.grey[300], size: 22)))),
                        ]),
                        const SizedBox(height: 20),
                        const Text("No. of Room", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: _roomCard(label: "Suite", count: _suiteCount, onCountChanged: (v) => setState(() => _suiteCount = v), iconWidget: Icon(Icons.king_bed, color: _suiteCount > 0 ? Colors.white : Colors.blue))),
                          const SizedBox(width: 12),
                          Expanded(child: _roomCard(label: "Double", count: _doubleBedCount, onCountChanged: (v) => setState(() => _doubleBedCount = v), iconWidget: Icon(Icons.bed, color: _doubleBedCount > 0 ? Colors.white : Colors.blue))),
                          const SizedBox(width: 12),
                          Expanded(child: _roomCard(label: "Single", count: _singleBedCount, onCountChanged: (v) => setState(() => _singleBedCount = v), iconWidget: Icon(Icons.single_bed, color: _singleBedCount > 0 ? Colors.white : Colors.blue))),
                        ]),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  _rowTitleControl("Include Meals", _iosSwitch(_includeMeals, (v) => setState(() => _includeMeals = v))),

                  const SizedBox(height: 24),
                  _sectionLabel("Transportation Type"),
                  const SizedBox(height: 8),
                  _buildTriggerBox(_selectedTransportType ?? "Select type", _showTransportTypePicker),

                  const SizedBox(height: 24),
                  _sectionLabel("Vehicle"),
                  const SizedBox(height: 8),
                  _buildVehicleCard(),
                  _sectionLabel("Destination"),
                  const SizedBox(height: 16),


                  if (_customItinerary.isNotEmpty)
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _customItinerary.length,
                    itemBuilder: (context, index) {
                      final dest = _customItinerary[index];
                      // Gunakan helper widget timeline kita (Langkah 4 di bawah)
                      return _buildDestinationTimelineItem(index, dest);
                    },
                  ),

                      // 2. Tombol Add Destination (SESUAI UI DESIGN ANDA)
                      GestureDetector(
                        onTap: _onAddDestinationPressed, // Panggil fungsi di Langkah 2
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 12, 
                                backgroundColor: Color(0xFFE5E7EB), 
                                child: Icon(Icons.circle, size: 8, color: Colors.grey)
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text("Add Travel Destination", 
                                  style: TextStyle(color: Colors.grey, fontSize: 13))
                              ),
                              Icon(Icons.add, color: Colors.grey[400], size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                                        const SizedBox(height: 40),
                                      ],
                                    ),
                                  ),
                                ),
          
          // BOTTOM BAR
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFEEEEEE)))),
            child: SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, {
                    "selected_languages": _selectedLanguages.toList(),
                    "is_customized": true,
                    "custom_itinerary": _customItinerary,
                    "total_guest": _totalGuest,
                    "include_meals": _includeMeals,
                    "preferred_star": _preferredStar,
                    "transport": _selectedTransportType,
                    "vehicle": _selectedVehicleObj?.model,
                    "extra_cost": (_suiteCount * 500000) + (_doubleBedCount * 200000), // Simulasi biaya
                  });
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: const [Text("Save Changes", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), SizedBox(width: 8), Icon(Icons.chevron_right, color: Colors.white)]),
              ),
            ),
          )
        ],
      ),
    );
  }

  // --- UI HELPERS ---

  Widget _buildTriggerBox(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(fontSize: 13)), const Icon(Icons.arrow_drop_down, color: Colors.black54)]),
      ),
    );
  }

  Widget _buildVehicleCard() {
    return GestureDetector(
      onTap: _showVehiclePicker,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.blue.shade100), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          const Icon(Icons.directions_car, color: Colors.blue, size: 30),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_selectedVehicleObj?.model ?? "Select Vehicle", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text(_selectedVehicleObj?.carType ?? "No Type", style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ])),
          const Icon(Icons.arrow_drop_down, color: Colors.blue)
        ]),
      ),
    );
  }

  Widget _buildListModal(String title, List<String> items, String? currentValue, Function(String) onSelect) {
  return Container(
    // Membungkus agar memiliki rounded corner di atas
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min, // Agar tinggi modal mengikuti jumlah isi
      children: [
        // --- HEADER MODAL ---
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.blue, size: 24),
                onPressed: () => Navigator.pop(context),
              ),
              Text(
                title, // Akan tampil "Select transportation type" sesuai UI Anda
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        
        // --- LIST ITEM ---
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6, // Batas tinggi maksimal 60% layar
          ),
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              // Logika deteksi apakah item ini yang sedang dipilih
              bool isSelected = item == currentValue;

              return GestureDetector(
                onTap: () {
                  onSelect(item);
                  Navigator.pop(context);
                },
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  decoration: BoxDecoration(
                    // Warna background: Biru muda jika dipilih, transparan jika tidak
                    color: isSelected ? const Color(0xFFF0F9FA) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item,
                    style: TextStyle(
                      color: Colors.black87,
                      // Teks tebal jika dipilih
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

  Widget _roomCard({required String label, required int count, required ValueChanged<int> onCountChanged, required Widget iconWidget}) {
    bool active = count > 0;
    return GestureDetector(
      onTap: () => onCountChanged(active ? 0 : 1), // Toggle 0 atau 1
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12), height: 80, width: double.infinity,
            decoration: BoxDecoration(color: active ? Colors.blue : Colors.white, border: Border.all(color: active ? Colors.blue : Colors.grey.shade200), borderRadius: BorderRadius.circular(12)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [iconWidget, const SizedBox(height: 8), Text(label, style: TextStyle(color: active ? Colors.white : Colors.black, fontSize: 10, fontWeight: FontWeight.bold))]),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(20)),
            child: Text("$count", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _chip(String e, String l) {
    bool sel = _selectedLanguages.contains(l);
    return GestureDetector(
      onTap: () => setState(() => sel ? _selectedLanguages.remove(l) : _selectedLanguages.add(l)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: sel ? Colors.blue[50] : Colors.white, border: Border.all(color: sel ? Colors.blue : Colors.grey.shade200), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Text(e), const SizedBox(width: 6), Text(l, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: sel ? Colors.blue : Colors.black87))]),
      ),
    );
  }

  Widget _rowTitleControl(String t, Widget control) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(t, style: const TextStyle(fontSize: 13, color: Colors.black87)), control]);
  Widget _iosSwitch(bool val, ValueChanged<bool> change) => Switch(value: val, onChanged: change, activeColor: Colors.blue);
  Widget _counterPill(int val, ValueChanged<int> change) => Container(decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(20)), child: Row(children: [IconButton(icon: const Icon(Icons.remove, size: 16), onPressed: () => val > 1 ? change(val - 1) : null), Text("$val"), IconButton(icon: const Icon(Icons.add, size: 16), onPressed: () => change(val + 1))]));
  Widget _sectionLabel(String t) => Text(t, style: TextStyle(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.bold));
  Widget _buildDestinationTimelineItem(int index, DestinationModel dest) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kolom Angka & Garis
          Column(
            children: [
              Container(
                width: 24, height: 24,
                decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                child: Center(
                  child: Text("${index + 1}", 
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))
                ),
              ),
              // Garis vertikal ke bawah (kecuali item terakhir)
              Expanded(child: Container(width: 1, color: Colors.grey[200])), 
            ],
          ),
          const SizedBox(width: 12),
          // Kartu Destinasi (Sesuai UI Anda)
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.blue.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(dest.thumbnailUrl, 
                      width: 60, height: 45, fit: BoxFit.cover, 
                      errorBuilder: (c,e,s) => Container(width: 60, color: Colors.grey[100])),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(dest.name, 
                      style: const TextStyle(fontSize: 13, color: Colors.blue, fontWeight: FontWeight.w500))
                  ),
                  const Icon(Icons.edit, size: 16, color: Colors.blue),
                ],
              ),
            ),
          ),
          // Tombol Hapus (Merah)
          IconButton(
            icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 22),
            onPressed: () => setState(() => _customItinerary.removeAt(index)),
          ),
        ],
      ),
    );
  }
}