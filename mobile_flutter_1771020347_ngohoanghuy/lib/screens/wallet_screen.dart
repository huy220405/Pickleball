import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'login_screen.dart'; // Để lấy biến currentUser và globalHistory

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  // Lấy số dư từ lúc đăng nhập
  double balance = (currentUser?['balance'] ?? 0).toDouble();
  final _amountController = TextEditingController();
  bool _isDepositing = false;
  bool _isLoadingHistory = false; // Tắt loading mặc định vì dùng dữ liệu tạm

  @override
  void initState() {
    super.initState();
    // Nếu kho lịch sử trống thì mới gọi server thử (để lấy dữ liệu cũ nếu có)
    if (globalHistory.isEmpty) {
      _fetchHistory();
    }
  }

  // 1. HÀM TẢI LỊCH SỬ (Chỉ gọi lần đầu hoặc khi cần thiết)
  Future<void> _fetchHistory() async {
    if (currentUser == null) return;
    setState(() => _isLoadingHistory = true);
    
    try {
      final memberId = currentUser!['id'];
      final url = Uri.parse('http://localhost:5203/api/Members/$memberId/wallet');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Chỉ cập nhật nếu server có dữ liệu thật
        if (data is List && data.isNotEmpty) {
           setState(() {
             globalHistory = data; // Lưu vào kho chung
           });
        }
      } 
    } catch (e) {
      print("Lỗi tải lịch sử: $e");
    } finally {
      setState(() => _isLoadingHistory = false);
    }
  }

  // 2. HÀM NẠP TIỀN
  Future<void> _handleDeposit() async {
    final amountText = _amountController.text;
    if (amountText.isEmpty) return;
    
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) return;

    setState(() => _isDepositing = true);

    try {
      final url = Uri.parse('http://localhost:5203/api/Members/deposit');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "memberId": currentUser?['id'],
          "amount": amount
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          // 1. Cộng tiền
          balance += amount;
          if (currentUser != null) currentUser!['balance'] = balance;
          
          // 2. THÊM VÀO KHO TOÀN CỤC (Để chuyển màn hình không bị mất)
          globalHistory.insert(0, {
            "amount": amount,
            "createAt": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
            "type": "deposit"
          });
        });

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Nạp tiền thành công!"), backgroundColor: Colors.green),
          );
        }
      } else {
         throw Exception("Lỗi server: ${response.statusCode}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    } finally {
      setState(() => _isDepositing = false);
      _amountController.clear();
    }
  }

  void _showDepositForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20, right: 20, top: 20
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Nạp tiền vào ví", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(labelText: "Nhập số tiền", suffixText: "đ", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isDepositing ? null : _handleDeposit,
                  child: _isDepositing ? const CircularProgressIndicator() : const Text("XÁC NHẬN NẠP"),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.blue,
            width: double.infinity,
            child: Column(
              children: [
                Text("Xin chào, ${currentUser?['fullName'] ?? 'Vợt thủ'}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(currencyFormatter.format(balance), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _showDepositForm,
                  icon: const Icon(Icons.add_card),
                  label: const Text("NẠP TIỀN NGAY"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.blue),
                )
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(children: const [Icon(Icons.history, color: Colors.grey), SizedBox(width: 8), Text("Lịch sử giao dịch", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
          ),

          Expanded(
            // Dùng globalHistory để hiển thị
            child: globalHistory.isEmpty 
              ? Center(child: _isLoadingHistory ? const CircularProgressIndicator() : const Text("Chưa có giao dịch nào"))
              : ListView.builder(
                  itemCount: globalHistory.length,
                  itemBuilder: (context, index) {
                    final item = globalHistory[index];
                    final amount = double.tryParse(item['amount'].toString()) ?? 0;
                    final isDeposit = item['type'] == 'deposit' || amount > 0;
                    final dateString = item['createAt'] ?? item['date'] ?? "Vừa xong";

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isDeposit ? Colors.green[100] : Colors.orange[100],
                          child: Icon(isDeposit ? Icons.arrow_downward : Icons.arrow_upward, color: isDeposit ? Colors.green : Colors.orange),
                        ),
                        title: Text(isDeposit ? "Nạp tiền vào ví" : "Thanh toán", style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(dateString.toString()),
                        trailing: Text(
                          currencyFormatter.format(amount),
                          style: TextStyle(color: isDeposit ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}