import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Pastikan package intl sudah diinstall

class TripDateModal extends StatefulWidget {
  const TripDateModal({super.key});

  @override
  State<TripDateModal> createState() => _TripDateModalState();
}

class _TripDateModalState extends State<TripDateModal> {
  // --- LOGIKA KALENDER ASLI ---
  DateTime _focusedMonth = DateTime.now(); // Bulan yang sedang dilihat
  DateTime? _startDate; // Tanggal check-in
  DateTime? _endDate;   // Tanggal check-out

  @override
  Widget build(BuildContext context) {
    // Menghitung data bulan ini secara real-time
    final int daysInMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final int firstWeekdayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday; 
    // Catatan: DateTime weekday: 1=Senin, 7=Minggu.
    // Kita butuh offset. Jika Senin(1) offset 0. Jika Selasa(2) offset 1.
    final int startOffset = firstWeekdayOfMonth - 1; 

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // --- HEADER ---
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.blue),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 8),
                const Text("Trip Length", style: TextStyle(color: Colors.blue, fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 20),

          // --- MONTH SELECTOR (BISA DIGANTI) ---
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Tombol Mundur Bulan
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.grey),
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
                  });
                },
              ),
              
              // Nama Bulan & Tahun Real-time
              _dropdownLikeButton(DateFormat('MMMM').format(_focusedMonth)), // Nama Bulan
              const SizedBox(width: 8),
              _dropdownLikeButton(DateFormat('yyyy').format(_focusedMonth)), // Tahun
              
              // Tombol Maju Bulan
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.grey),
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // --- GRID KALENDER ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Header Nama Hari (Mo, Tu, We...)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                      .map((e) => SizedBox(width: 40, child: Center(child: Text(e, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)))))
                      .toList(),
                ),
                const SizedBox(height: 12),
                
                // Grid Tanggal Dinamis
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: daysInMonth + startOffset, // Total kotak = hari kosong + hari isi
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7, mainAxisSpacing: 8, crossAxisSpacing: 0,
                  ),
                  itemBuilder: (context, index) {
                    // Jika index kurang dari offset, berarti kotak kosong (sebelum tanggal 1)
                    if (index < startOffset) return const SizedBox();

                    // Hitung tanggal asli
                    final int day = index - startOffset + 1;
                    final DateTime currentDate = DateTime(_focusedMonth.year, _focusedMonth.month, day);

                    return _buildDayItem(currentDate, day);
                  },
                ),
              ],
            ),
          ),

          const Spacer(),

          // --- TOMBOL SET DATE ---
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Kirim data range tanggal yang dipilih balik ke halaman sebelumnya
                  if (_startDate != null && _endDate != null) {
                    Navigator.pop(context, DateTimeRange(start: _startDate!, end: _endDate!));
                  } else {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)), elevation: 0),
                child: const Text("Set Date", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Helper: Tampilan Dropdown (Hanya visual)
  Widget _dropdownLikeButton(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
    );
  }

  // Widget Helper: Item Tanggal
  Widget _buildDayItem(DateTime date, int dayNumber) {
    // Logika Seleksi Range
    bool isSelected = false;
    bool isStart = false;
    bool isEnd = false;
    bool isMiddle = false;

    if (_startDate != null) {
      if (_endDate == null) {
        // Baru pilih 1 tanggal
        isStart = isSameDay(date, _startDate!); 
        isSelected = isStart;
      } else {
        // Sudah pilih range (Start & End)
        isStart = isSameDay(date, _startDate!);
        isEnd = isSameDay(date, _endDate!);
        isMiddle = date.isAfter(_startDate!) && date.isBefore(_endDate!);
        isSelected = isStart || isEnd || isMiddle;
      }
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_startDate == null || (_startDate != null && _endDate != null)) {
            // Reset atau pilih tanggal pertama
            _startDate = date;
            _endDate = null;
          } else if (date.isBefore(_startDate!)) {
            // Kalau pilih tanggal mundur, jadikan start baru
            _startDate = date;
          } else {
            // Pilih tanggal kedua (End)
            _endDate = date;
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.transparent,
          // Radius logika: Kotak penuh di tengah, bulat di ujung kiri/kanan
          borderRadius: BorderRadius.horizontal(
            left: isStart ? const Radius.circular(20) : (isMiddle ? Radius.zero : const Radius.circular(20)),
            right: isEnd ? const Radius.circular(20) : (isMiddle ? Radius.zero : const Radius.circular(20)),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          "$dayNumber",
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // Helper cek tanggal sama (abaikan jam)
  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}