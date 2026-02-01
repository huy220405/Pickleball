import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'login_screen.dart'; // Để lấy globalBookedSlots và các biến khác

class CalendarScreen extends StatefulWidget {
  final Map<String, dynamic> court; 
  const CalendarScreen({super.key, required this.court});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedSlot;

  final List<String> _timeSlots = [
    "07:00 - 08:00", "08:00 - 09:00", "09:00 - 10:00", "15:00 - 16:00", 
    "16:00 - 17:00", "17:00 - 18:00", "18:00 - 19:00", "19:00 - 20:00"
  ];

  void _handleConfirmBooking() {
    double currentBalance = (currentUser?['balance'] ?? 0).toDouble();
    double price = (widget.court['price'] as int).toDouble();

    // Tạo mã định danh duy nhất cho slot này: "Tên Sân | Ngày | Giờ"
    String slotID = "${widget.court['name']} | ${DateFormat('dd/MM').format(_selectedDate)} | $_selectedSlot";

    // 1. Kiểm tra lại lần cuối xem có ai nhanh tay đặt trước không (Concurrency Check)
    if (globalBookedSlots.contains(slotID)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("❌ Chậm tay rồi! Giờ này vừa có người đặt."), backgroundColor: Colors.red));
      setState(() { _selectedSlot = null; }); // Reset
      return;
    }

    if (currentBalance < price) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("❌ Số dư không đủ!"), backgroundColor: Colors.red));
      return;
    }

    setState(() {
      // Trừ tiền
      currentUser!['balance'] = currentBalance - price;

      // Lưu lịch sử
      globalHistory.insert(0, {
        "amount": -price,
        "createAt": DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        "type": "payment",
        "description": "Đặt ${widget.court['name']}"
      });

      // Lưu vé
      globalBookings.insert(0, {
        "courtName": widget.court['name'],
        "image": widget.court['image'],
        "price": price,
        "status": "Đã thanh toán",
        "bookDate": "${DateFormat('dd/MM').format(_selectedDate)} | $_selectedSlot",
        "qrCode": "QR-${DateTime.now().millisecondsSinceEpoch}"
      });

      // --- QUAN TRỌNG: Đánh dấu slot này là ĐÃ KÍN ---
      globalBookedSlots.add(slotID); 

      // Bắn thông báo
      globalNotifications.insert(0, {
        "title": "Đặt sân thành công ✅",
        "message": "Bạn đã đặt ${widget.court['name']} khung $_selectedSlot ngày ${DateFormat('dd/MM').format(_selectedDate)}.",
        "time": DateFormat('HH:mm').format(DateTime.now()),
        "type": "success",
        "isRead": false
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Đặt sân thành công! Khung giờ đã được khóa."), backgroundColor: Colors.green));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.court['name']), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: Column(
        children: [
          // 1. Chọn ngày (Giữ nguyên)
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Ngày: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 70,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 7,
                    itemBuilder: (context, index) {
                      final date = DateTime.now().add(Duration(days: index));
                      final isSelected = date.day == _selectedDate.day;
                      return GestureDetector(
                        onTap: () => setState(() { _selectedDate = date; _selectedSlot = null; }),
                        child: Container(
                          width: 50,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.blue : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("T${date.weekday + 1}", style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 12)),
                              Text("${date.day}", style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // 2. Lưới chọn giờ THÔNG MINH (Smart Grid)
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 2.5, crossAxisSpacing: 12, mainAxisSpacing: 12),
              itemCount: _timeSlots.length,
              itemBuilder: (context, index) {
                final slot = _timeSlots[index];
                
                // --- LOGIC CHECK TRÙNG LỊCH ---
                // Tạo ID cho slot hiện tại để kiểm tra trong kho
                String currentSlotID = "${widget.court['name']} | ${DateFormat('dd/MM').format(_selectedDate)} | $slot";
                
                // Kiểm tra xem slot này có trong danh sách "Đã kín" chưa
                final isBooked = globalBookedSlots.contains(currentSlotID);
                
                final isSelected = _selectedSlot == slot;
                
                return GestureDetector(
                  // Nếu đã Booked thì không cho Tap
                  onTap: isBooked ? null : () => setState(() => _selectedSlot = slot),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isBooked ? Colors.red[50] : (isSelected ? Colors.blue : Colors.white),
                      border: Border.all(color: isBooked ? Colors.red[200]! : (isSelected ? Colors.blue : Colors.grey.shade300)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isBooked) const Icon(Icons.lock, size: 14, color: Colors.red),
                        if (isBooked) const SizedBox(width: 4),
                        Text(
                          isBooked ? "Đã kín" : slot, 
                          style: TextStyle(
                            color: isBooked ? Colors.red : (isSelected ? Colors.white : Colors.black), 
                            fontWeight: FontWeight.bold
                          )
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 3. Nút xác nhận
          if (_selectedSlot != null)
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _handleConfirmBooking,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                    child: const Text("XÁC NHẬN THANH TOÁN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            )
        ],
      ),
    );
  }
}