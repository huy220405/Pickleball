import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'login_screen.dart'; // Để lấy globalBookings

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Vé của tôi"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: globalBookings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.receipt_long, size: 80, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("Bạn chưa đặt sân nào!", style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: globalBookings.length,
              itemBuilder: (context, index) {
                final ticket = globalBookings[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        // Ảnh sân nhỏ
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            ticket['image'] ?? "https://picsum.photos/200",
                            width: 80, height: 80, fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(width: 80, height: 80, color: Colors.grey[300], child: const Icon(Icons.broken_image)),
                          ),
                        ),
                        const SizedBox(width: 15),
                        // Thông tin vé
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ticket['courtName'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 5),
                              Text("Giờ đặt: ${ticket['bookDate']}", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(4)),
                                    child: Text(ticket['status'], style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                  const Spacer(),
                                  Text(currencyFormatter.format(ticket['price']), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                                ],
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}