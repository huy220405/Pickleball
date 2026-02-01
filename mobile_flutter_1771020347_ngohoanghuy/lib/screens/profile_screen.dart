import 'package:flutter/material.dart';
import 'login_screen.dart'; // Import để đăng xuất
import 'booking_history_screen.dart'; // <--- MỚI: Import màn hình lịch sử

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Header: Avatar & Tên
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentUser?['fullName'] ?? "Ngô Hoàng Huy", // Lấy tên thật từ lúc đăng nhập
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      const Text("Hạng: Vàng (Gold)", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                      const Text("MSSV: 1771020347", style: TextStyle(color: Colors.grey)), // Mã sinh viên của Huy
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 2. Menu chức năng
            _buildMenuItem(context, Icons.edit, "Chỉnh sửa hồ sơ", () {
               // Chưa làm thì để trống hoặc hiện thông báo
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Tính năng đang phát triển...")));
            }),
            _buildMenuItem(context, Icons.lock, "Đổi mật khẩu", () {}),
            
            // --- NÚT QUAN TRỌNG: LỊCH SỬ ĐẶT SÂN ---
            _buildMenuItem(context, Icons.history, "Lịch sử đặt sân", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BookingHistoryScreen()),
              );
            }),
            
            _buildMenuItem(context, Icons.info, "Về ứng dụng", () {}),

            const SizedBox(height: 20),

            // 3. Nút Đăng xuất
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Reset dữ liệu khi đăng xuất cho an toàn
                    globalHistory = [];
                    globalBookings = [];
                    
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[50],
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text("ĐĂNG XUẤT", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // Widget con để vẽ dòng menu
  Widget _buildMenuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 1),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}