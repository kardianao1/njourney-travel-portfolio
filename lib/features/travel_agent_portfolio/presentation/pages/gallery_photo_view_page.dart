import 'package:flutter/material.dart';

class GalleryPhotoViewPage extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const GalleryPhotoViewPage({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  @override
  State<GalleryPhotoViewPage> createState() => _GalleryPhotoViewPageState();
}

class _GalleryPhotoViewPageState extends State<GalleryPhotoViewPage> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Background Hitam
      body: Stack(
        children: [
          // 1. Image Slider
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              return Center(
                child: Image.network(
                  widget.images[index],
                  fit: BoxFit.contain,
                  loadingBuilder: (c, child, p) => p == null ? child : const CircularProgressIndicator(color: Colors.white),
                ),
              );
            },
          ),

          // 2. Top Bar (Close Button)
          Positioned(
            top: 40,
            left: 10,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 20),
                  child: Text("Gallery View", style: TextStyle(color: Colors.grey, fontSize: 14)),
                )
              ],
            ),
          ),

          // 3. Bottom Controls (Arrows & Text)
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Panah Kiri
                IconButton(
                  icon: Icon(Icons.chevron_left, color: _currentIndex > 0 ? Colors.white : Colors.grey, size: 20),
                  onPressed: _currentIndex > 0 ? () {
                    _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                  } : null,
                ),

                // Teks Tengah
                Column(
                  children: [
                    Text(
                      "Photo ${_currentIndex + 1} of ${widget.images.length}",
                      style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Pine forest on Kebun Raya Bedugul", // Caption dummy sesuai gambar
                      style: TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ],
                ),

                // Panah Kanan
                IconButton(
                  icon: Icon(Icons.chevron_right, color: _currentIndex < widget.images.length - 1 ? Colors.white : Colors.grey, size: 20),
                  onPressed: _currentIndex < widget.images.length - 1 ? () {
                    _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                  } : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}