import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'login_screen.dart'; // Lấy biến globalNotifications

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Thông báo"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: globalNotifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.notifications_off, size: 80, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("Chưa có thông báo nào", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: globalNotifications.length,
              itemBuilder: (context, index) {
                final noti = globalNotifications[index];
                final isSuccess = noti['type'] == 'success';
                
                return Container(
                  color: noti['isRead'] ? Colors.white : Colors.blue[50], // Chưa đọc thì màu xanh nhạt
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isSuccess ? Colors.green : Colors.orange,
                      child: Icon(
                        isSuccess ? Icons.check_circle : Icons.info, 
                        color: Colors.white
                      ),
                    ),
                    title: Text(noti['title'], style: TextStyle(fontWeight: noti['isRead'] ? FontWeight.normal : FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(noti['message']),
                        const SizedBox(height: 4),
                        Text(noti['time'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    onTap: () {
                      // Đánh dấu đã đọc (Logic giả lập)
                    },
                  ),
                );
              },
            ),
    );
  }
}