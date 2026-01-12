import 'package:flutter/material.dart';

class FullyBookedDialog extends StatelessWidget {
  const FullyBookedDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(20),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Penting agar dialog tidak full screen
          children: [
            // Close Icon di Kiri Atas
            Align(
              alignment: Alignment.topLeft,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.blue),
              ),
            ),
            
            const SizedBox(height: 10),

            // Title
            const Text(
              "Selected date is fully booked",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blue,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),

            // Description
            const Text(
              "We recommend you to select another date, or keep continue select this date and join the wait list, and wait maximum 1x24 hours confirmation from the travel agent.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
                height: 1.5, // Jarak antar baris teks
              ),
            ),
            
            const SizedBox(height: 30),

            // Buttons Row
            Row(
              children: [
                // Button 1: Join Wait List
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      // Logika Join Waitlist
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                    child: const Text("Join Wait List", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
                
                const SizedBox(width: 12),

                // Button 2: Change Date
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      // Logika Buka Calendar lagi
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue, // Di gambar warnanya sama biru solid
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                    child: const Text("Change date", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}