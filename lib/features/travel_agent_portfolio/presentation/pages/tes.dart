import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Travel Agent UI',
      theme: ThemeData(
        // Mengatur font default mirip dengan desain (Clean Sans Serif)
        fontFamily: 'Roboto', 
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Background abu sangat muda
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.blue, // Warna text & icon header
          elevation: 0.5,
        ),
      ),
      home: const TravelAgentPage(),
    );
  }
}

class TravelAgentPage extends StatelessWidget {
  const TravelAgentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {},
        ),
        title: const Text(
          "Travel Agent",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // --- Bagian Atas: Filter ---
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row Label Filter & Tombol Filter
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Filter", style: TextStyle(color: Colors.grey[400])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.filter_list, color: Colors.white, size: 14),
                          SizedBox(width: 6),
                          Text("Filter", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 12),
                
                // Horizontal Scroll Tags
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCustomTag(
                        label: "Language: ",
                        value: "English",
                        count: 3,
                        showClose: true,
                      ),
                      const SizedBox(width: 10),
                      _buildCustomTag(
                        label: "Country: ",
                        value: "Indonesia",
                        showClose: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // --- Subtext ---
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              "300+ Travel Agents Available",
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
          ),

          // --- List Content ---
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              children: [
                // Card 1
                TravelCard(
                  name: "Bali Aga Travel",
                  tierName: "Titanium",
                  tierColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)], // Ungu
                  isOnline: true,
                  images: const [
                    "https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&q=80&w=200", // Nusa Penida
                    "https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?auto=format&fit=crop&q=80&w=200",
                    "https://images.unsplash.com/photo-1552733407-5d5c46c3bb3b?auto=format&fit=crop&q=80&w=200",
                  ],
                  ratingAgent: 4.5,
                  ratingGuide: 2.5,
                  ratingPackage: 4.5,
                ),

                const SizedBox(height: 16),

                // Card 2
                TravelCard(
                  name: "Honey Bee Travel",
                  tierName: "Platinum",
                  tierColors: const [Color(0xFF22D3EE), Color(0xFF0EA5E9)], // Cyan/Biru Muda
                  isOnline: true,
                  images: const [
                    "https://images.unsplash.com/photo-1512100356356-de1b84283e18?auto=format&fit=crop&q=80&w=200", // Sawah
                    "https://images.unsplash.com/photo-1539367628448-4bc5c9d171c8?auto=format&fit=crop&q=80&w=200",
                    "https://images.unsplash.com/photo-1544644181-1484b3fdfc62?auto=format&fit=crop&q=80&w=200",
                  ],
                  ratingAgent: 4.5,
                  ratingGuide: 2.5,
                  ratingPackage: 4.5,
                ),

                const SizedBox(height: 16),

                // Card 3
                TravelCard(
                  name: "Andromeda Travel",
                  tierName: "Bronze",
                  tierColors: const [Color(0xFFB45309), Color(0xFF92400E)], // Coklat/Bronze
                  isOnline: false, // Day Off
                  images: const [
                    "https://images.unsplash.com/photo-1596395818837-14e4ae67f272?auto=format&fit=crop&q=80&w=200", // Pantai
                    "https://images.unsplash.com/photo-1590209689409-1a067885b57d?auto=format&fit=crop&q=80&w=200",
                    "https://images.unsplash.com/photo-1534948792823-3b10b7849c2a?auto=format&fit=crop&q=80&w=200",
                  ],
                  ratingAgent: 4.5,
                  ratingGuide: 2.5,
                  ratingPackage: 4.5,
                ),
                
                const SizedBox(height: 30), // Bottom padding
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget Helper untuk Filter Chips yang rumit
  Widget _buildCustomTag({required String label, required String value, int? count, bool showClose = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2FE), // Warna Cyan/Biru muda pudar
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
          if (count != null) ...[
            const SizedBox(width: 6),
            Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                "+$count",
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            )
          ],
          if (showClose) ...[
            const SizedBox(width: 8),
            const Icon(Icons.close, size: 14, color: Colors.grey)
          ]
        ],
      ),
    );
  }
}

// --- Reusable Component: Travel Card ---
class TravelCard extends StatelessWidget {
  final String name;
  final String tierName;
  final List<Color> tierColors;
  final bool isOnline;
  final List<String> images;
  final double ratingAgent;
  final double ratingGuide;
  final double ratingPackage;

  const TravelCard({
    super.key,
    required this.name,
    required this.tierName,
    required this.tierColors,
    required this.isOnline,
    required this.images,
    required this.ratingAgent,
    required this.ratingGuide,
    required this.ratingPackage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20), // Radius besar sesuai UI
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Card (Avatar + Name + Badges)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar Placeholder
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFE5E7EB),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              
              // Name
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),

              // Badges
              Row(
                children: [
                  // Tier Badge (Gradient)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: tierColors),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tierName,
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 6),
                  
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isOnline ? Colors.green : Colors.grey,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isOnline ? "Online" : "Day Off",
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              )
            ],
          ),

          const SizedBox(height: 16),

          // Images Row
          Row(
            children: [
              Expanded(child: _buildImage(images[0])),
              const SizedBox(width: 8),
              Expanded(child: _buildImage(images[1])),
              const SizedBox(width: 8),
              Expanded(child: _buildImage(images[2])),
            ],
          ),

          const SizedBox(height: 16),

          // Footer Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStat("Travel Agent", ratingAgent),
              _buildStat("Tour Guide", ratingGuide, center: true),
              _buildStat("Package", ratingPackage, right: true),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildImage(String url) {
    return AspectRatio(
      aspectRatio: 1, // Square images
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(color: Colors.grey[200]);
          },
          errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[300]),
        ),
      ),
    );
  }

  Widget _buildStat(String label, double rating, {bool center = false, bool right = false}) {
    // Logic warna bintang: < 4.0 jadi Oranye, >= 4.0 jadi Hijau
    Color starColor = rating >= 4.0 ? Colors.green : Colors.orange;

    return Column(
      crossAxisAlignment: right ? CrossAxisAlignment.end : (center ? CrossAxisAlignment.center : CrossAxisAlignment.start),
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 10),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, size: 12, color: starColor),
            const SizedBox(width: 4),
            Text(
              rating.toString(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black54),
            ),
          ],
        )
      ],
    );
  }
}