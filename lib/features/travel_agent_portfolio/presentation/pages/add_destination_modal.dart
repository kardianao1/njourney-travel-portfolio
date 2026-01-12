import 'package:flutter/material.dart';
import 'package:onjourney_mobile/core/services/api_service.dart';
import 'package:onjourney_mobile/features/home/data/models/destination_model.dart';

class AddDestinationModal extends StatefulWidget {
  const AddDestinationModal({super.key});

  @override
  State<AddDestinationModal> createState() => _AddDestinationModalState();
}

class _AddDestinationModalState extends State<AddDestinationModal> {
  String _selectedLocation = "Bali"; // Filter lokasi default

  @override
  Widget build(BuildContext context) {
    return Container(
      // Modal mengambil 90% tinggi layar agar lega
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // --- HEADER MODAL ---
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.blue),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Center(
                    child: Text("Add Destination", 
                      style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 48), // Penyeimbang agar judul tetap di tengah
              ],
            ),
          ),
          const Divider(height: 1),

          // --- ISI MODAL ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Filter Lokasi (Dropdown)
                  const Text("Location", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  _buildDropdownLocation(),

                  const SizedBox(height: 24),
                  const Text("Destination", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 16),

                  // List Destinasi dari API
                  // --- DI DALAM FutureBuilder AddDestinationModal ---
                  FutureBuilder<List<DestinationModel>>(
                    future: ApiService().getAllDestinations(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      // 1. Ambil data asli dari API
                      List<DestinationModel> allDestinations = snapshot.data ?? [];

                      // 2. LOGIKA FILTER: Saring data berdasarkan '_selectedLocation'
                      // Jika user pilih 'Bali', maka tampilkan yang cityName mengandung 'Bali' atau 'Bangli' dst.
                      List<DestinationModel> filteredDestinations = allDestinations.where((dest) {
                        String selected = _selectedLocation.toLowerCase();
                        
                        // Ambil semua teks informasi dari destinasi untuk dicek
                        String cityName = dest.cityName.toLowerCase();
                        String address = (dest.description).toLowerCase(); // Kadang nama provinsi ada di deskripsi/alamat
                        String name = dest.name.toLowerCase();

                        if (selected == "all") return true;

                        // Jika pilih Bali, kita cek apakah ada kata "bangli", "denpasar", "bali", dll
                        // Kita buat pengecekan khusus untuk Bali agar semua kabupaten di Bali ikut muncul
                        if (selected == "bali") {
                          return cityName.contains("bali") || 
                                cityName.contains("bangli") || 
                                cityName.contains("denpasar") || 
                                cityName.contains("badung") || 
                                cityName.contains("gianyar") ||
                                cityName.contains("buleleng") ||
                                address.contains("bali");
                        }

                        // Untuk lokasi lain (Lombok/Jakarta), gunakan pencarian kata kunci standar
                        return cityName.contains(selected) || name.contains(selected) || address.contains(selected);
                      }).toList();

                      // 3. Tampilkan hasil filter
                      if (filteredDestinations.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Text("No destinations found in $_selectedLocation", 
                              style: const TextStyle(color: Colors.grey)),
                          ),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredDestinations.length,
                        itemBuilder: (context, index) {
                          return _buildDestinationCard(filteredDestinations[index]);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper: Dropdown Lokasi
  Widget _buildDropdownLocation() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedLocation,
          isExpanded: true,
          items: ["Bali", "Lombok", "Jakarta"].map((String val) {
            return DropdownMenuItem<String>(value: val, child: Text(val));
          }).toList(),
          onChanged: (v) => setState(() => _selectedLocation = v!),
        ),
      ),
    );
  }

  // Helper: Kartu Destinasi (SESUAI UI DESIGN ANDA)
  Widget _buildDestinationCard(DestinationModel dest) {
    return GestureDetector(
      onTap: () => Navigator.pop(context, dest), // Klik untuk memilih & kirim balik data
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
        ),
        child: Column(
          children: [
            // Galeri Foto (3 Kolom sesuai desain)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(child: _imgPlaceholder(dest.thumbnailUrl)),
                const SizedBox(width: 8),
                // Gambar 2 (Dari Gallery jika ada)
                Expanded(child: _imgPlaceholder(
                  dest.galleryImages.length > 1 ? dest.galleryImages[1] : dest.thumbnailUrl
                )),
                const SizedBox(width: 8),
                // Gambar 3 (Dari Gallery jika ada)
                Expanded(child: _imgPlaceholder(
                  dest.galleryImages.length > 2 ? dest.galleryImages[2] : dest.thumbnailUrl
              )
                )
              ],
              ),
            ),
            // Informasi Teks
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dest.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(
                        dest.cityName, // Ubah dari 'location' ke 'cityName'
                        style: const TextStyle(color: Colors.grey, fontSize: 11)
                      ),
                    ],
                  ),
                  // Rating di Kanan
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("Rating", style: TextStyle(color: Colors.grey, fontSize: 10)),
                      const SizedBox(height: 4),
                      Row(
                        children: const [
                          Icon(Icons.star, color: Colors.green, size: 14),
                          SizedBox(width: 4),
                          Text("4.5", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green)),
                        ],
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _imgPlaceholder(String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url, height: 80, fit: BoxFit.cover,
        errorBuilder: (c,e,s) => Container(height: 80, color: Colors.grey[100], child: const Icon(Icons.image, color: Colors.grey)),
      ),
    );
  }
}