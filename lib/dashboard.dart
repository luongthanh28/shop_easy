import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DashboardScreen(),
  ));
}

// Model cho Ô số liệu
class StatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  StatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}

// Model cho Đơn hàng gần đây
class OrderItem {
  final String id;
  final String customerName;
  final String amount;
  final String status;
  final Color statusColor;

  OrderItem({
    required this.id,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.statusColor,
  });
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dữ liệu mẫu 4 ô số liệu (Yêu cầu 1)
    final List<StatItem> statItems = [
      StatItem(
        title: 'Đơn hàng',
        value: '128',
        icon: Icons.shopping_bag_outlined,
        color: Colors.blue,
      ),
      StatItem(
        title: 'Doanh thu',
        value: '45.2M',
        icon: Icons.attach_money,
        color: Colors.green,
      ),
      StatItem(
        title: 'Khách hàng',
        value: '1,240',
        icon: Icons.people_outline,
        color: Colors.orange,
      ),
      StatItem(
        title: 'Sản phẩm',
        value: '86',
        icon: Icons.inventory_2_outlined,
        color: Colors.purple,
      ),
    ];

    // Dữ liệu mẫu danh sách đơn hàng gần đây (Yêu cầu 4)
    final List<OrderItem> recentOrders = [
      OrderItem(
        id: '#DH-1024',
        customerName: 'Nguyễn Văn A',
        amount: '1.250.000 đ',
        status: 'Hoàn thành',
        statusColor: Colors.green,
      ),
      OrderItem(
        id: '#DH-1023',
        customerName: 'Trần Thị B',
        amount: '890.000 đ',
        status: 'Đang xử lý',
        statusColor: Colors.orange,
      ),
      OrderItem(
        id: '#DH-1022',
        customerName: 'Lê Văn C',
        amount: '2.450.000 đ',
        status: 'Đang giao',
        statusColor: Colors.blue,
      ),
      OrderItem(
        id: '#DH-1021',
        customerName: 'Phạm Thị D',
        amount: '450.000 đ',
        status: 'Đã hủy',
        statusColor: Colors.red,
      ),
      OrderItem(
        id: '#DH-1020',
        customerName: 'Hoàng Văn E',
        amount: '3.100.000 đ',
        status: 'Hoàn thành',
        statusColor: Colors.green,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tổng quan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        //Nút quay lại
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Quay lại',
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
      ),

      // WIDGET BẮT BUỘC: LayoutBuilder để linh hoạt đo kích thước màn hình
      body: LayoutBuilder(
        builder: (context, constraints) {
          // YÊU CẦU 2: Responsive - Rộng > 600dp dùng 4 cột, ngược lại dùng 2 cột
          final double screenWidth = MediaQuery.of(context).size.width;
          final int crossAxisCount = screenWidth > 600 ? 4 : 2;

          // YÊU CẦU 5: Toàn màn hình cuộn được bằng một CustomScrollView
          return CustomScrollView(
            slivers: [
              // 1. Khung 4 ô số liệu
              SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: SliverToBoxAdapter(
                  child: GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: screenWidth > 600 ? 1.5 : 1.3,
                    children: statItems.map((stat) {
                      return Card(
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Icon tròn
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: stat.color.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  stat.icon,
                                  color: stat.color,
                                  size: 22,
                                ),
                              ),
                              const Spacer(),

                              // Con số lớn
                              Text(
                                stat.value,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),

                              // Nhãn
                              Text(
                                stat.title,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // 2. YÊU CẦU 3: Tiêu đề mục có nút "Xem tất cả" căn phải
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Đơn hàng gần đây',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('Xem tất cả'),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. YÊU CẦU 4: Danh sách đơn hàng gần đây với nhãn trạng thái màu khác nhau
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final order = recentOrders[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              // Mã đơn hàng & Tên khách hàng
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.id,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      order.customerName,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Giá tiền & Nhãn trạng thái màu khác nhau
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    order.amount,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 6),

                                  // Nhãn trạng thái
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: order.statusColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      order.status,
                                      style: TextStyle(
                                        color: order.statusColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: recentOrders.length,
                  ),
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 24),
              ),
            ],
          );
        },
      ),
    );
  }
}