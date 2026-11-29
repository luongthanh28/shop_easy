import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false, // ẩn chữ debug ở góc màn hình
    home: CartScreen(),
  ));
}

// Model sản phẩm trong giỏ hàng
class CartItem {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  int quantity;  // ko có final: vì sl sẽ thay đổi

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.quantity = 1,
  });
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState(); // dấu _ chỉ có thể được truy cập trong phạm vi thư viện dart hien tai
}

class _CartScreenState extends State<CartScreen> {
  // Danh sách sản phẩm mẫu trong giỏ
  final List<CartItem> _cartItems = [
    CartItem(
      id: '1',
      name: 'iPhone 15 Pro Max 256GB Chính hãng VN/A',
      price: 28990000,
      imageUrl: 'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=300',
      quantity: 1,
    ),
    CartItem(
      id: '2',
      name: 'Tai nghe Bluetooth Apple AirPods Pro 2',
      price: 599000,
      imageUrl: 'https://images.unsplash.com/photo-1600294037681-c80b4cb5b434?w=300',
      quantity: 2,
    ),
    CartItem(
      id: '3',
      name: 'Củ sạc nhanh Anker GaN 65W 3 cổng',
      price: 890000,
      imageUrl: 'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=300',
      quantity: 1,
    ),
  ];

  // YÊU CẦU 4: Tính toán tổng tiền & phí vận chuyển
  // fold: duyệt qua từng phần tử và gộp lại thành 1 giá trị duy nhất
  double get _subtotal {
    return _cartItems.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }

  // Đơn từ 500.000 đ thì Miễn phí vận chuyển (nếu ít hơn thì tính 30.000 đ)
  double get _shippingFee {
    if (_subtotal == 0 || _subtotal >= 500000) {
      return 0;
    }
    return 30000;
  }

  double get _total => _subtotal + _shippingFee;

  // YÊU CẦU 2 & ĐẠT YÊU CẦU: Tăng/giảm số lượng và xóa kèm Hoàn tác (SnackBar)
  void _updateQuantity(int index, int delta) {
    //index: vị trí; delta: số lượng
    setState(() {
      _cartItems[index].quantity += delta;
      if (_cartItems[index].quantity <= 0) {
        _removeItem(index);
      }
    });
  }

  // YÊU CẦU 3 & ĐẠT YÊU CẦU: Xóa sản phẩm + hiển thị SnackBar Hoàn tác
  void _removeItem(int index) {
    final removedItem = _cartItems[index]; // lưu san pham truoc khi xoa (để cs thể nhấn hoàn tác)
    final removedIndex = index;

    // phải gọi setstate để giao diện được cập nhật ngay
    setState(() {
      _cartItems.removeAt(index);
    });

    ScaffoldMessenger.of(context).clearSnackBars(); // xóa tbao cũ
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${removedItem.name}"'),
        behavior: SnackBarBehavior.floating, // hiển thị tbao dạng nổi
        action: SnackBarAction(  // action: khai bao hanh dong cho snack bar
          label: 'HOÀN TÁC',
          textColor: Colors.amber,
          onPressed: () {
            setState(() {
              _cartItems.insert(removedIndex, removedItem);
            });
          },
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Giỏ hàng (${_cartItems.length})'),
        centerTitle: true,
      ),

      // YÊU CẦU 5: Giỏ rỗng thì hiện màn hình trống có nút "Tiếp tục mua sắm"
      body: _cartItems.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 90,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Giỏ hàng của bạn đang trống',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hãy chọn sản phẩm bạn yêu thích và thêm vào giỏ nhé!',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.arrow_back),
              label: const Text(
                'Tiếp tục mua sắm',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      )
          : Column(
        children: [
          // YÊU CẦU 1 & 3: Danh sách sản phẩm dùng ListView.builder + Dismissible
          Expanded(   //expanded: giup widget con chiem phan khong gian con lại trong column
            child: ListView.builder(  // danh sach cuon
              itemCount: _cartItems.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index) { // ham xdung tung phan tu trong danh sach
                final item = _cartItems[index];

                // YÊU CẦU 3: Vuốt sang trái để xóa nhanh, kèm nền đỏ và icon thùng rác
                return Dismissible(
                  key: Key(item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  onDismissed: (direction) { // xử lý sau khi vuốt xóa
                    _removeItem(index);
                  },

                // thiet ke the card spham (ảnh + ten/giá + số lượng)
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          // Ảnh nhỏ
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              item.imageUrl,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>  // xu ly khi ảnh lỗi
                                  Container(
                                    width: 70,
                                    height: 70,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.image,
                                        color: Colors.grey),
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Tên 2 dòng & Đơn giá
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  maxLines: 2, // tên sp tối đa 2 dòng
                                  overflow: TextOverflow.ellipsis, // tên dài thì hiển thị dấu ...
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${item.price.toStringAsFixed(0)} đ',
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // YÊU CẦU 2: Bộ chọn số lượng (+ / -)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, size: 16),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  onPressed: () =>
                                      _updateQuantity(index, -1),  // giảm số lượng
                                ),
                                Text(  // hiển thị số lượng ở giữa
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add, size: 16),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  onPressed: () =>
                                      _updateQuantity(index, 1),  // tăng số lượng
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // YÊU CẦU 4: Bảng tính tiền và thanh toán
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea( //safeare: giúp nd tránh khu vực đặc biệt của màn hình
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tạm tính
                  Row(
                    children: [
                      const Text('Tạm tính',
                          style: TextStyle(color: Colors.grey)),
                      const Spacer(),
                      Text(
                        '${_subtotal.toStringAsFixed(0)} đ',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Phí vận chuyển
                  Row(
                    children: [
                      const Text('Phí vận chuyển',
                          style: TextStyle(color: Colors.grey)),
                      const Spacer(),
                      Text(
                        _shippingFee == 0
                            ? 'Miễn phí'
                            : '${_shippingFee.toStringAsFixed(0)} đ',
                        style: TextStyle(
                          color: _shippingFee == 0
                              ? Colors.green
                              : Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Tổng cộng
                  Row(
                    children: [
                      const Text(
                        'Tổng cộng',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_total.toStringAsFixed(0)} đ',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Nút Thanh toán
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đang chuyển sang thanh toán...'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: const Text(
                        'Thanh toán',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}