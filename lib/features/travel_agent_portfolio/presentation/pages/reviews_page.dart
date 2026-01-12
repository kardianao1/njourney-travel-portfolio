import 'package:flutter/material.dart';
import 'package:onjourney_mobile/core/services/api_service.dart';
import 'package:onjourney_mobile/models/travel_package_model.dart'; // Pastikan model Review ada di sini atau di model package

// Model Review (Jika belum ada di file terpisah, taruh di sini sementara)
class ReviewModel {
  final String userName;
  final String userAvatar;
  final double rating;
  final String comment;
  final String date;

  ReviewModel({
    required this.userName,
    required this.userAvatar,
    required this.rating,
    required this.comment,
    required this.date,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      userName: json['user_display_name'] ?? "Anonymous",
      userAvatar: json['user_avatar'] ?? "",
      rating: (json['rating'] ?? 0.0).toDouble(),
      comment: json['review_text'] ?? "",
      date: json['created_at'] ?? "Recent",
    );
  }
}

class ReviewsPage extends StatelessWidget {
  final int packageId; // Tambahkan ini agar bisa menerima ID paket

  const ReviewsPage({super.key, required this.packageId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Reviews & Rating", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<ReviewModel>>(
        // Pastikan fungsi ini ada di ApiService Anda
        future: ApiService().getPackageReviews(packageId), 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          // Jika data dari API kosong (seperti JSON yang Anda kirim tadi)
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("No reviews yet for this package.", 
              style: TextStyle(color: Colors.grey)),
            );
          }

          final reviews = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: reviews.length,
            separatorBuilder: (context, index) => const Divider(height: 32),
            itemBuilder: (context, index) {
              final item = reviews[index];
              // Panggil helper widget yang sudah Anda buat dengan data dari API
              return _buildReviewItem(
                name: item.userName,
                date: item.date,
                rating: item.rating,
                review: item.comment,
                imgUrl: item.userAvatar,
              );
            },
          );
        },
      ),
    );
  }

  // HELPER WIDGET ANDA (Sudah diperbaiki agar dinamis)
  Widget _buildReviewItem({
    required String name,
    required String date,
    required double rating,
    String? review,
    String? imgUrl,
  }) {
    Color starColor = rating >= 4.0 ? Colors.green : Colors.orange;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: Colors.grey[200],
          backgroundImage: (imgUrl != null && imgUrl.isNotEmpty) ? NetworkImage(imgUrl) : null,
          child: (imgUrl == null || imgUrl.isEmpty) ? const Icon(Icons.person, color: Colors.grey) : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(name, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(date, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                ],
              ),
              const SizedBox(height: 4),
              if (review != null && review.isNotEmpty) ...[
                Text(
                  review,
                  style: const TextStyle(color: Colors.black87, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  const Text("Rating Given:", style: TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(width: 8),
                  Icon(Icons.star, size: 12, color: starColor),
                  const SizedBox(width: 4),
                  Text("$rating", style: TextStyle(color: starColor, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              )
            ],
          ),
        ),
      ],
    );
  }
}