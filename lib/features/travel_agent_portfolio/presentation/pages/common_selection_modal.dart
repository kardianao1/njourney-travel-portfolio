import 'package:flutter/material.dart';

class CommonSelectionModal extends StatelessWidget {
  final String title;           // Contoh: "Select country"
  final List<String> items;     // Contoh: ["Indonesia", "Malaysia"]
  final String? selectedItem;   // Item yang sedang dipilih (untuk warna biru muda)
  final Function(String) onItemSelected; // Fungsi ketika item diklik

  const CommonSelectionModal({
    super.key,
    required this.title,
    required this.items,
    this.selectedItem,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Tinggi modal menyesuaikan isi, tapi maksimal 70% layar
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Agar tidak memanjang jika item sedikit
        children: [
          // --- HEADER ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.blue),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.blue,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                // Spacer kosong agar judul benar-benar di tengah
                const SizedBox(width: 24), 
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),

          // --- LIST ITEMS ---
          Flexible(
            child: ListView.builder(
              shrinkWrap: true, // Agar list tidak error di dalam Column
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = item == selectedItem;

                return GestureDetector(
                  onTap: () {
                    onItemSelected(item); // Kirim data balik
                    Navigator.pop(context); // Tutup modal
                  },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      // Warna background: Biru muda jika dipilih, Putih jika tidak
                      color: isSelected ? const Color(0xFFF0F9FF) : Colors.white, 
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16), // Bottom padding
        ],
      ),
    );
  }
}