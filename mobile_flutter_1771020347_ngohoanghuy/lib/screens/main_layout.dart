import 'package:flutter/material.dart';
import '../configs/constants.dart';
import 'wallet_screen.dart';   
import 'booking_screen.dart'; 
import 'profile_screen.dart';
import 'notification_screen.dart'; // <--- Import file mới
import 'login_screen.dart'; // Để lấy globalNotifications

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const Center(child: Text("Màn hình TRANG CHỦ (Dashboard)", style: TextStyle(fontSize: 18))),
    const BookingScreen(),
    const WalletScreen(), 
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Đếm số thông báo chưa đọc để hiện chấm đỏ
    int unreadCount = globalNotifications.where((n) => n['isRead'] == false).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(Constants.appName),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        // --- THÊM ICON CHUÔNG ---
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () async {
                   // Chờ người dùng quay lại từ màn hình thông báo để cập nhật lại số đã đọc
                   await Navigator.push(context, MaterialPageRoute(builder: (c) => const NotificationScreen()));
                   setState(() {}); 
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 11,
                  top: 11,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                    constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                    child: Text('$unreadCount', style: const TextStyle(color: Colors.white, fontSize: 8), textAlign: TextAlign.center),
                  ),
                )
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: _screens[_currentIndex], 
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Trang chủ"),
          BottomNavigationBarItem(icon: Icon(Icons.sports_tennis), label: "Đặt sân"),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: "Ví tiền"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Cá nhân"),
        ],
      ),
    );
  }
}