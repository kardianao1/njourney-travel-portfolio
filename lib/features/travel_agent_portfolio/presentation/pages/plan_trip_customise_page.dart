import 'package:flutter/material.dart';
import 'add_destination_modal.dart'; // Pastikan file ini ada

class PlanTripCustomisePage extends StatefulWidget {
  const PlanTripCustomisePage({super.key});

  @override
  State<PlanTripCustomisePage> createState() => _PlanTripCustomisePageState();
}

class _PlanTripCustomisePageState extends State<PlanTripCustomisePage> {
  // --- STATE VARIABLES ---
  final Set<String> _selectedLanguages = {"English", "Indonesia"};
  
  bool _includeHotel = true;
  int _preferredStar = 5; // Bintang 5 sesuai gambar
  int _totalGuest = 5;
  
  String? _selectedTransport = "Basic Car B (2 - 6 People)";
  String? _selectedVehicle = "Toyota Kijang Innova";

  // Dummy List Destinasi (Untuk meniru tampilan gambar)
  // Item 1-4 Kosong, Item 5 Ada isinya (Jatiluwih)
  final List<Map<String, dynamic>> _destinations = [
    {"type": "empty"}, // 1
    {"type": "empty"}, // 2
    {"type": "empty"}, // 3
    {"type": "empty"}, // 4
    {
      "type": "filled", // 5
      "title": "Jatiluwih Rice Terrace",
      "image": "https://images.unsplash.com/photo-1571327073757-71d13c24de30?w=200"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Customise",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16),
        ),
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
                  Wrap(spacing: 10, runSpacing: 10, children: [
                    _chip("🇬🇧", "English"),
                    _chip("🇮🇩", "Indonesia"),
                    _chip("🇯🇵", "Japanese"),
                    _chip("🇨🇳", "Mandarin"),
                    _chip("🇫🇷", "French")
                  ]),

                  const SizedBox(height: 24),
                  _sectionLabel("Accomodation"),
                  const SizedBox(height: 16),
                  
                  _rowTitleControl("Include Hotel", _iosSwitch(_includeHotel, (v) => setState(() => _includeHotel = v))),
                  const SizedBox(height: 12),
                  
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text("Preferred Star", style: TextStyle(fontSize: 13, color: Colors.black87)),
                    Row(children: List.generate(5, (index) => Icon(index < _preferredStar ? Icons.star : Icons.star_border_rounded, color: Colors.blue, size: 22))),
                  ]),
                  
                  const SizedBox(height: 12),
                  _rowTitleControl("Total Guest", _counterPill(_totalGuest, (v) => setState(() => _totalGuest = v))),

                  const SizedBox(height: 24),
                  _sectionLabel("Transporation Type"),
                  const SizedBox(height: 8),
                  _dropdown(_selectedTransport, ["Basic Car B (2 - 6 People)", "Minibus"]),

                  const SizedBox(height: 24),
                  _sectionLabel("Vehicle"),
                  const SizedBox(height: 8),
                  
                  // Vehicle Card (Toyota Innova)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        ClipRRect(borderRadius: BorderRadius.circular(4), child: Image.network("https://img.freepik.com/premium-psd/silver-minivan-generic-silver-minivan-isolated-transparent-background_1054948-2624.jpg", width: 60, height: 40, fit: BoxFit.contain)),
                        const SizedBox(width: 16),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [Text("Toyota Kijang Inova", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), SizedBox(height: 2), Text("Basic Car (2 - 6 People)", style: TextStyle(color: Colors.grey, fontSize: 11))])),
                        const Icon(Icons.arrow_drop_down, color: Colors.black54)
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  _sectionLabel("Trip Details"),
                  const SizedBox(height: 12),
                  const Text("Destination", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 16),

                  // --- TIMELINE BUILDER ---
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _destinations.length,
                    itemBuilder: (context, index) {
                      final item = _destinations[index];
                      return _buildTimelineItem(
                        index + 1,
                        item,
                        isLast: index == _destinations.length - 1,
                      );
                    },
                  ),

                  // Add Destination Button (Connected to Timeline)
                  _buildAddButtonWithTimeline(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          // Save Changes Button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, border: const Border(top: BorderSide(color: Color(0xFFEEEEEE))), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))]),
            child: SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), elevation: 0),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: const [Text("Save Changes", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), SizedBox(width: 8), Icon(Icons.chevron_right, color: Colors.white, size: 20)]),
              ),
            ),
          )
        ],
      ),
    );
  }

  // =========================================
  // CUSTOM TIMELINE WIDGETS
  // =========================================

  Widget _buildTimelineItem(int number, Map<String, dynamic> item, {required bool isLast}) {
    bool isFilled = item['type'] == 'filled';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kiri: Nomor & Garis
          Column(
            children: [
              Container(
                width: 24, height: 24,
                decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text("$number", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  // Garis putus-putus
                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: const [Colors.grey, Colors.white], stops: const [0.5, 0.5], tileMode: TileMode.repeated)),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          
          // Tengah: Konten (Kosong atau Card)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: isFilled 
                ? _buildFilledCard(item) // Jika ada isinya (Jatiluwih)
                : const SizedBox(height: 24), // Jika kosong (cuma spasi)
            ),
          ),

          // Kanan: Tombol Hapus (Merah)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _destinations.removeAt(number - 1);
                });
              },
              child: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 24),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFilledCard(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(item['image'], width: 48, height: 48, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(item['title'], style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w500, fontSize: 13)),
          ),
          const Icon(Icons.edit, color: Colors.blue, size: 18),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

// Update fungsi ini di plan_trip_customise_page.dart
  Widget _buildAddButtonWithTimeline() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(width: 24, height: 24, decoration: const BoxDecoration(color: Color(0xFFE0E0E0), shape: BoxShape.circle)),
          ],
        ),
        const SizedBox(width: 16),
        
        Expanded(
          child: GestureDetector(
            onTap: () async {
              // 1. TUNGGU HASIL DARI MODAL (Await)
              final result = await showModalBottomSheet(
                context: context, 
                isScrollControlled: true, 
                backgroundColor: Colors.transparent,
                builder: (context) => const AddDestinationModal()
              );

              // 2. JIKA ADA DATA YANG DIPILIH
              if (result != null) {
                setState(() {
                  // Masukkan data baru ke dalam list timeline
                  _destinations.add(result);
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Padding(padding: EdgeInsets.only(left: 16), child: Text("Add Travel Destination", style: TextStyle(color: Colors.grey, fontSize: 13))),
                  Padding(padding: EdgeInsets.only(right: 16), child: Icon(Icons.add, color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- HELPER WIDGETS (Sama seperti sebelumnya) ---
  Widget _sectionLabel(String t) => Text(t, style: TextStyle(color: Colors.grey[400], fontSize: 12));
  Widget _chip(String e, String l) {
    bool sel = _selectedLanguages.contains(l);
    return GestureDetector(onTap: () => setState(() => sel ? _selectedLanguages.remove(l) : _selectedLanguages.add(l)), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: sel ? Colors.blue[50] : Colors.white, border: Border.all(color: sel ? Colors.blue : Colors.grey.shade200), borderRadius: BorderRadius.circular(20)), child: Row(mainAxisSize: MainAxisSize.min, children: [Text(e), const SizedBox(width: 6), Text(l, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: sel ? Colors.blue : Colors.black87))])));
  }
  Widget _rowTitleControl(String t, Widget control) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(t, style: const TextStyle(fontSize: 13, color: Colors.black87)), Row(children: [if(control is Switch) const Text("Yes ", style: TextStyle(fontSize: 12, color: Colors.black54)), control])]);
  Widget _iosSwitch(bool val, ValueChanged<bool> change) => Switch(value: val, onChanged: change, thumbColor: const MaterialStatePropertyAll(Colors.white), trackColor: MaterialStateProperty.resolveWith((states) => states.contains(MaterialState.selected) ? Colors.blue : const Color(0xFFE9E9EB)), trackOutlineColor: const MaterialStatePropertyAll(Colors.transparent), trackOutlineWidth: const MaterialStatePropertyAll(0), materialTapTargetSize: MaterialTapTargetSize.shrinkWrap);
  Widget _counterPill(int val, ValueChanged<int> change) => Container(decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(20)), child: Row(children: [_miniBtn("-", () => val > 0 ? change(val - 1) : null), SizedBox(width: 30, child: Center(child: Text("$val", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)))), _miniBtn("+", () => change(val + 1))]));
  Widget _miniBtn(String txt, VoidCallback tap) => InkWell(onTap: tap, borderRadius: BorderRadius.circular(20), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: Text(txt, style: TextStyle(fontSize: 16, color: Colors.grey[400]))));
  Widget _dropdown(String? val, List<String> items) => Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(12)), child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: val, isExpanded: true, items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setState(() => _selectedTransport = v))));
}