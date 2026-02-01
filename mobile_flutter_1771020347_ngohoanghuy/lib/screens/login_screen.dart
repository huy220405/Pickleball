import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'main_layout.dart';
import 'package:intl/intl.dart';

// Biến toàn cục để lưu thông tin User
Map<String, dynamic>? currentUser;

// Biến lưu lịch sử giao dịch
List<dynamic> globalHistory = []; 

// Biến lưu danh sách vé đã đặt
List<Map<String, dynamic>> globalBookings = []; 

// Biến lưu thông báo
List<Map<String, dynamic>> globalNotifications = [
  {
    "title": "Chào mừng hội viên mới!",
    "message": "Chào mừng bạn đến với CLB Vợt Thủ Phố Núi. Hãy nạp tiền để đặt sân ngay.",
    "time": "Hôm nay",
    "type": "info",
    "isRead": false
  }
];

// Biến lưu các slot đã bị đặt (Chặn trùng lịch)
List<String> globalBookedSlots = [
  "Sân Pickleball 01 (VIP) | ${DateFormat('dd/MM').format(DateTime.now())} | 09:00 - 10:00",
  "Sân Pickleball 01 (VIP) | ${DateFormat('dd/MM').format(DateTime.now())} | 17:00 - 18:00",
];

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _handleLogin() async {
    if (_usernameController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      // --- ĐÃ SỬA: Dùng link ngrok để kết nối qua Internet (Không lo lỗi mạng LAN nữa) ---
      final url = Uri.parse('https://nirvanic-homodyne-sherryl.ngrok-free.dev/api/Members/login');
      
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "username": _usernameController.text,
          "password": "123" 
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        currentUser = data; 
        
        // Reset dữ liệu session
        globalHistory = [];
        globalBookings = [];
        globalNotifications = [
          {
            "title": "Chào mừng hội viên mới!",
            "message": "Chào mừng bạn đến với CLB Vợt Thủ Phố Núi. Hãy nạp tiền để đặt sân ngay.",
            "time": "Hôm nay",
            "type": "info",
            "isRead": false
          }
        ];

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đăng nhập thành công!"), backgroundColor: Colors.green));
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainLayout()));
        }
      } else {
        throw Exception("Lỗi server: ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi kết nối: $e"), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(border: Border.all(color: Colors.blueAccent), borderRadius: BorderRadius.circular(10)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person, size: 60, color: Colors.blue),
              const SizedBox(height: 20),
              TextField(controller: _usernameController, decoration: const InputDecoration(labelText: "Tên đăng nhập", border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Mật khẩu", border: OutlineInputBorder())),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                child: _isLoading ? const CircularProgressIndicator() : const Text("ĐĂNG NHẬP"),
              )
            ],
          ),
        ),
      ),
    );
  }
}