import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'calendar_screen.dart'; // <--- Import màn hình chọn giờ

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Danh sách sân giả lập
    final List<Map<String, dynamic>> courts = [
      {
        "name": "Sân Pickleball 01 (VIP)",
        "price": 150000,
        "image": "https://picsum.photos/500/300?random=1",
        "type": "Sân Thảm Cao Su"
      },
      {
        "name": "Sân Pickleball 02 (Thường)",
        "price": 100000,
        "image": "https://picsum.photos/500/300?random=2",
        "type": "Sân Bê Tông"
      },
      {
        "name": "Sân Pickleball 03 (Thường)",
        "price": 100000,
        "image": "https://picsum.photos/500/300?random=3",
        "type": "Sân Bê Tông"
      },
    ];

    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Đặt sân trực tuyến"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      backgroundColor: Colors.grey[100],
      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: courts.length,
        itemBuilder: (context, index) {
          final court = courts[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 20),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ảnh sân
                Image.network(
                  court['image'],
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    height: 180, 
                    color: Colors.grey[300], 
                    child: const Icon(Icons.broken_image, size: 50)
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(court['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Text("Giá: ${currencyFormatter.format(court['price'])} / giờ", 
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)
                      ),
                      const SizedBox(height: 15),
                      
                      // NÚT BẤM (Đã sửa lại)
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: () {
                            // --- CODE MỚI: Chuyển sang CalendarScreen ---
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CalendarScreen(court: court), // Truyền sân sang
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text("CHỌN GIỜ & ĐẶT SÂN", style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}