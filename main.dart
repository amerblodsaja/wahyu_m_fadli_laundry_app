import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math';

void main() {
  runApp(const WashInLaundryPremiumApp());
}

// =========================================================================
// 🌟 STATE MANAGEMENT (DATABASE SEMENTARA)
// =========================================================================
class CartItem {
  final String title;
  final int basePrice;
  final int qty;
  final String unit;
  final IconData icon;

  CartItem({required this.title, required this.basePrice, required this.qty, required this.unit, required this.icon});
}

class OrderData {
  final String orderId;
  final List<CartItem> items;
  final int grandTotal;
  final String status;
  final String date;

  OrderData({required this.orderId, required this.items, required this.grandTotal, required this.status, required this.date});
}

// Variabel Global
final ValueNotifier<List<CartItem>> globalCart = ValueNotifier([]);
final ValueNotifier<List<OrderData>> globalHistory = ValueNotifier([]);

String _formatRupiah(int number) {
  return number.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
}

class WashInLaundryPremiumApp extends StatelessWidget {
  const WashInLaundryPremiumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wash In Laundry',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFF7FAFC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6EC6FF),
          primary: const Color(0xFF6EC6FF),
          secondary: const Color(0xFF4DD0C8),
          tertiary: const Color(0xFF00B8A9),
        ),
      ),
      home: const PremiumSplashScreen(),
    );
  }
}

// =========================================================================
// 1. SPLASH SCREEN (Animasi Memantul + Custom Logo)
// =========================================================================
class PremiumSplashScreen extends StatefulWidget {
  const PremiumSplashScreen({super.key});
  @override
  State<PremiumSplashScreen> createState() => _PremiumSplashScreenState();
}

class _PremiumSplashScreenState extends State<PremiumSplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _anim, curve: const Interval(0.0, 0.6, curve: Curves.easeIn)));
    _scale = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _anim, curve: const Interval(0.2, 1.0, curve: Curves.elasticOut)));
    _anim.forward();

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PremiumLoginScreen()));
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(top: 80, left: -40, child: _buildSplashBubble(160, 0.05)),
          Positioned(top: 240, right: 30, child: _buildSplashBubble(50, 0.04)),
          Positioned(bottom: 180, left: 40, child: _buildSplashBubble(70, 0.03)),
          Positioned(bottom: -50, right: -30, child: _buildSplashBubble(200, 0.06)),
          Positioned(top: 450, left: 120, child: _buildSplashBubble(30, 0.04)),
          
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 200, height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle, color: Colors.white, 
                        boxShadow: [BoxShadow(color: const Color(0xFF6EC6FF).withOpacity(0.3), blurRadius: 40, spreadRadius: 10, offset: const Offset(0, 15))]
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.local_laundry_service_rounded, size: 80, color: Color(0xFF6EC6FF)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                    const SizedBox(width: 50, child: LinearProgressIndicator(color: Color(0xFF4DD0C8), backgroundColor: Color(0xFFF7FAFC), borderRadius: BorderRadius.all(Radius.circular(10)))),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSplashBubble(double size, double opacity, {Color? color}) {
    return Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: (color ?? const Color(0xFF6EC6FF)).withOpacity(opacity)));
  }
}

// =========================================================================
// 2. LOGIN SCREEN
// =========================================================================
class PremiumLoginScreen extends StatelessWidget {
  const PremiumLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Hero(
                  tag: 'brand_logo',
                  child: Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 10))]),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.local_laundry_service_rounded, size: 50, color: Color(0xFF6EC6FF)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 35),
              const Text('Welcome Back', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFF1A1A1A))),
              const Text('Silakan masuk untuk mengelola laundry Anda', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
              const SizedBox(height: 40),
              
              const Text('Alamat Email', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextField(decoration: InputDecoration(hintText: 'name@domain.com', prefixIcon: const Icon(Icons.email_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none), filled: true, fillColor: Colors.white)),
              const SizedBox(height: 24),
              
              const Text('Kata Sandi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextField(obscureText: true, decoration: InputDecoration(hintText: '••••••••', prefixIcon: const Icon(Icons.lock_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none), filled: true, fillColor: Colors.white)),
              const SizedBox(height: 40),
              
              GestureDetector(
                onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PremiumMainNavigation())),
                child: Container(
                  width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6EC6FF), Color(0xFF4DD0C8)]), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: const Color(0xFF4DD0C8).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))]),
                  child: const Center(child: Text('Masuk Aplikasi', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// NAVIGATOR UTAMA (BOTTOM BAR)
// =========================================================================
class PremiumMainNavigation extends StatefulWidget {
  const PremiumMainNavigation({super.key});
  @override
  State<PremiumMainNavigation> createState() => _PremiumMainNavigationState();
}

class _PremiumMainNavigationState extends State<PremiumMainNavigation> {
  int _tabIndex = 0;
  final List<Widget> _fragments = [const HomeScreen(), const PremiumCartScreen(), const PremiumHistoryScreen(), const PremiumProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _tabIndex, children: _fragments),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: 80,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 25, offset: const Offset(0, 10))]),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTab(Icons.grid_view_rounded, 'Beranda', 0),
                  _buildTab(Icons.shopping_bag_outlined, 'Keranjang', 1),
                  _buildTab(Icons.bubble_chart_outlined, 'Status', 2),
                  _buildTab(Icons.person_rounded, 'Profil', 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(IconData icon, String title, int idx) {
    bool active = _tabIndex == idx;
    return GestureDetector(
      onTap: () => setState(() => _tabIndex = idx),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(duration: const Duration(milliseconds: 250), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: active ? const Color(0xFF6EC6FF).withOpacity(0.15) : Colors.transparent, borderRadius: BorderRadius.circular(20)), child: Icon(icon, color: active ? const Color(0xFF00B8A9) : const Color(0xFF6B7280), size: 24)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 10, fontWeight: active ? FontWeight.bold : FontWeight.w500, color: active ? const Color(0xFF1A1A1A) : const Color(0xFF6B7280))),
        ],
      ),
    );
  }
}

// =========================================================================
// 3. HOME SCREEN
// =========================================================================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(padding: const EdgeInsets.all(3), decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF6EC6FF), Color(0xFF4DD0C8)])), child: const CircleAvatar(radius: 24, backgroundColor: Colors.white, child: Icon(Icons.face_retouching_natural_rounded, color: Color(0xFF1A1A1A), size: 26))),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Premium Member ✨', style: TextStyle(color: Color(0xFF00B8A9), fontSize: 11, fontWeight: FontWeight.bold)),
                              Text('Budi Utomo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF1A1A1A)), overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]), child: const Icon(Icons.notifications_none_rounded, color: Color(0xFF1A1A1A), size: 24))
                ],
              ),
              const SizedBox(height: 35),
              const Text('Kategori Layanan Premium', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF1A1A1A))),
              const SizedBox(height: 18),
              GridView.count(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.65,
                children: const [
                  PremiumServiceItemCard(iconData: Icons.water_drop_outlined, serviceName: 'Cuci Kering', basePrice: 7000, unit: 'Kg', estimateTime: '2 Hari', textDesc: 'Proses pencucian mendalam menggunakan detergen organik premium.'),
                  PremiumServiceItemCard(iconData: Icons.iron_rounded, serviceName: 'Cuci Setrika', basePrice: 10000, unit: 'Kg', estimateTime: '2 Hari', textDesc: 'Paket lengkap eksklusif dengan setrika uap otomatis anti kusut.'),
                  PremiumServiceItemCard(iconData: Icons.offline_bolt_rounded, serviceName: 'Express', basePrice: 15000, unit: 'Kg', estimateTime: '6 Jam', textDesc: 'Solusi pengerjaan super cepat sekelas hotel bintang lima.'),
                  PremiumServiceItemCard(iconData: Icons.bed_rounded, serviceName: 'Bed Cover', basePrice: 25000, unit: 'Pcs', estimateTime: '3 Hari', textDesc: 'Sterilisasi intensif selimut dan bed cover ukuran besar.'),
                  PremiumServiceItemCard(iconData: Icons.ice_skating_outlined, serviceName: 'Cuci Sepatu', basePrice: 30000, unit: 'Pasang', estimateTime: '3 Hari', textDesc: 'Deep cleaning khusus material sepatu demi menjaga warna cerah.'),
                  PremiumServiceItemCard(iconData: Icons.layers_rounded, serviceName: 'Cuci Karpet', basePrice: 15000, unit: 'm²', estimateTime: '4 Hari', textDesc: 'Pembersihan karpet rumah berskala luas memakai jet washer.'),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

class PremiumServiceItemCard extends StatelessWidget {
  final IconData iconData;
  final String serviceName;
  final int basePrice; 
  final String unit;   
  final String estimateTime;
  final String textDesc;

  const PremiumServiceItemCard({super.key, required this.iconData, required this.serviceName, required this.basePrice, required this.unit, required this.estimateTime, required this.textDesc});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.015), blurRadius: 15, offset: const Offset(0, 6))]),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF6EC6FF).withOpacity(0.12), borderRadius: BorderRadius.circular(16)), child: Icon(iconData, color: const Color(0xFF6EC6FF), size: 22)),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF00B8A9).withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Text(estimateTime, style: const TextStyle(fontSize: 9, color: Color(0xFF00B8A9), fontWeight: FontWeight.bold)))
            ],
          ),
          const SizedBox(height: 8),
          Text(serviceName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF1A1A1A)), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text('Rp ${_formatRupiah(basePrice)} / $unit', style: const TextStyle(color: Color(0xFF00B8A9), fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 6),
          Expanded(child: Text(textDesc, style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)), maxLines: 3, overflow: TextOverflow.ellipsis)),
          
          GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => PremiumDetailScreen(name: serviceName, basePrice: basePrice, unit: unit, desc: textDesc, icon: iconData, time: estimateTime)));
            },
            child: Container(
              width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6EC6FF), Color(0xFF4DD0C8)]), borderRadius: BorderRadius.circular(14)),
              child: const Center(child: Text('Pesan', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
            ),
          )
        ],
      ),
    );
  }
}

// =========================================================================
// 4. DETAIL LAYANAN SCREEN (Aman dari Blank/Overflow)
// =========================================================================
class PremiumDetailScreen extends StatefulWidget {
  final String name;
  final int basePrice;
  final String unit;
  final String desc;
  final IconData icon;
  final String time;

  const PremiumDetailScreen({super.key, required this.name, required this.basePrice, required this.unit, required this.desc, required this.icon, required this.time});
  @override
  State<PremiumDetailScreen> createState() => _PremiumDetailScreenState();
}

class _PremiumDetailScreenState extends State<PremiumDetailScreen> {
  int _weightQty = 1; 

  @override
  Widget build(BuildContext context) {
    int totalTagihan = widget.basePrice * _weightQty;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6EC6FF), elevation: 0,
        title: const Text('Detail Pesanan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20), onPressed: () => Navigator.pop(context)),
      ),
      
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity, height: 160,
                    decoration: const BoxDecoration(color: Color(0xFF6EC6FF), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40))),
                    child: Center(child: Opacity(opacity: 0.3, child: Icon(widget.icon, size: 100, color: Colors.white))),
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1A1A1A))),
                        const SizedBox(height: 8),
                        Row(children: [const Icon(Icons.timer_outlined, size: 16, color: Color(0xFF6B7280)), const SizedBox(width: 4), Text('Estimasi Selesai: ${widget.time}', style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontWeight: FontWeight.w500))]),
                        const SizedBox(height: 20),
                        Text(widget.desc, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, height: 1.5)),
                        
                        const SizedBox(height: 35),
                        const Divider(color: Colors.black12),
                        const SizedBox(height: 20),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tentukan Jumlah', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF1A1A1A))),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () { if (_weightQty > 1) setState(() => _weightQty--); },
                                  child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF6B7280).withOpacity(0.1))), child: const Icon(Icons.remove_rounded, color: Color(0xFF1A1A1A), size: 20)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text('$_weightQty ${widget.unit}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1A1A1A))),
                                ),
                                GestureDetector(
                                  onTap: () => setState(() => _weightQty++),
                                  child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF6EC6FF), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.add_rounded, color: Colors.white, size: 20)),
                                ),
                              ],
                            )
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, -5))]),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Harga', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.bold)),
                    Text('Rp ${_formatRupiah(totalTagihan)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF00B8A9))),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    final newItem = CartItem(title: widget.name, basePrice: widget.basePrice, qty: _weightQty, unit: widget.unit, icon: widget.icon);
                    globalCart.value = [...globalCart.value, newItem]; 
                    
                    Navigator.pop(context); 
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berhasil masuk ke keranjang!'), backgroundColor: Color(0xFF00B8A9)));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6EC6FF), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: const Text('Tambah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

// =========================================================================
// 5. KERANJANG SCREEN
// =========================================================================
class PremiumCartScreen extends StatelessWidget {
  const PremiumCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ValueListenableBuilder<List<CartItem>>(
          valueListenable: globalCart,
          builder: (context, cart, child) {
            
            int subtotal = cart.fold(0, (sum, item) => sum + (item.basePrice * item.qty));
            int diskon = cart.isNotEmpty && subtotal > 20000 ? 15000 : 0; 
            int total = subtotal - diskon;

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Keranjang Belanja', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1A1A1A))),
                  const Text('Periksa rincian pesanan Anda.', style: TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
                  const SizedBox(height: 20),
                  
                  Expanded(
                    child: cart.isEmpty 
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.black12),
                              SizedBox(height: 16),
                              Text('Keranjang Masih Kosong', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black45)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: cart.length,
                          itemBuilder: (context, index) {
                            final item = cart[index];
                            final totalHargaItem = item.basePrice * item.qty;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                              child: Row(
                                children: [
                                  Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF6EC6FF).withOpacity(0.1), borderRadius: BorderRadius.circular(14)), child: Icon(item.icon, color: const Color(0xFF6EC6FF), size: 24)),
                                  const SizedBox(width: 14),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)), Text('Kuantitas: ${item.qty} ${item.unit}', style: const TextStyle(color: Colors.grey, fontSize: 11))])),
                                  Text('Rp ${_formatRupiah(totalHargaItem)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF00B8A9), fontSize: 14)),
                                ],
                              ),
                            );
                          },
                        ),
                  ),
                  
                  if (cart.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
                      child: Column(
                        children: [
                          _buildAccountRow('Subtotal', 'Rp ${_formatRupiah(subtotal)}', false),
                          const SizedBox(height: 8),
                          _buildAccountRow('Diskon Kupon', '-Rp ${_formatRupiah(diskon)}', false, textCol: Colors.green),
                          const SizedBox(height: 8),
                          _buildAccountRow('Biaya Jemput', 'Gratis', false, textCol: const Color(0xFF00B8A9)),
                          const Divider(color: Color(0xFFF7FAFC), thickness: 2, height: 24),
                          _buildAccountRow('Total Bayar', 'Rp ${_formatRupiah(total)}', true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    GestureDetector(
                      onTap: () {
                        final newOrder = OrderData(
                          orderId: 'WASHIN-${Random().nextInt(999999)}',
                          items: List.from(cart), 
                          grandTotal: total,
                          status: 'Menunggu Penjemputan',
                          date: 'Hari ini',
                        );
                        globalHistory.value = [...globalHistory.value, newOrder];
                        globalCart.value = [];
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pembayaran Sukses! Cek tab Status.'), backgroundColor: Color(0xFF00B8A9)));
                      },
                      child: Container(
                        width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6EC6FF), Color(0xFF4DD0C8)]), borderRadius: BorderRadius.circular(22)),
                        child: const Center(child: Text('Konfirmasi Pembayaran', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))),
                      ),
                    ),
                  ]
                ],
              ),
            );
          }
        ),
      ),
    );
  }

  Widget _buildAccountRow(String keyLabel, String valText, bool highlight, {Color? textCol}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(keyLabel, style: TextStyle(fontSize: highlight ? 14 : 12, fontWeight: highlight ? FontWeight.w900 : FontWeight.w500, color: const Color(0xFF1A1A1A))),
        Text(valText, style: TextStyle(fontSize: highlight ? 16 : 13, fontWeight: FontWeight.w900, color: textCol ?? const Color(0xFF1A1A1A))),
      ],
    );
  }
}

// =========================================================================
// 6. RIWAYAT PESANAN SCREEN
// =========================================================================
class PremiumHistoryScreen extends StatelessWidget {
  const PremiumHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ValueListenableBuilder<List<OrderData>>(
          valueListenable: globalHistory,
          builder: (context, history, child) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Status Pesanan Aktif', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1A1A1A))),
                  const SizedBox(height: 25),
                  
                  Expanded(
                    child: history.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history_rounded, size: 80, color: Colors.black12),
                            SizedBox(height: 16),
                            Text('Belum ada pesanan yang diproses', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black45)),
                          ],
                        )
                      )
                    : ListView.builder(
                        itemCount: history.length,
                        itemBuilder: (context, index) {
                          final reversedOrder = history[history.length - 1 - index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 20), padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0,4))]),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('ID Transaksi', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                                        Text(reversedOrder.orderId, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                                      ],
                                    ),
                                    Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: const Color(0xFF6EC6FF).withOpacity(0.15), borderRadius: BorderRadius.circular(12)), child: Text(reversedOrder.status, style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w900, fontSize: 10)))
                                  ],
                                ),
                                const Divider(height: 30, color: Colors.black12),
                                ...reversedOrder.items.map((item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('- ${item.title} (${item.qty} ${item.unit})', style: const TextStyle(fontSize: 12)),
                                      Text('Rp ${_formatRupiah(item.basePrice * item.qty)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    ],
                                  ),
                                )).toList(),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    Text('Rp ${_formatRupiah(reversedOrder.grandTotal)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF00B8A9), fontSize: 16)),
                                  ],
                                )
                              ],
                            ),
                          );
                        }
                      )
                  )
                ],
              ),
            );
          }
        )
      ),
    );
  }
}

// =========================================================================
// 7. PROFIL SCREEN 
// =========================================================================
class PremiumProfileScreen extends StatelessWidget {
  const PremiumProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 130),
          child: Column(
            children: [
              const Text('Profil Pengguna', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 30),
              Center(
                child: Column(
                  children: [
                    Container(padding: const EdgeInsets.all(5), decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF6EC6FF), Color(0xFF4DD0C8)])), child: const CircleAvatar(radius: 50, backgroundColor: Colors.white, child: Icon(Icons.person_pin_rounded, size: 60, color: Color(0xFF1A1A1A)))),
                    const SizedBox(height: 18),
                    const Text('Budi Utomo', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    const Text('budi.utomo@student.id', style: TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _buildControlRow(Icons.badge_outlined, 'Edit Profil'),
              _buildControlRow(Icons.wallet_giftcard_rounded, 'Metode Pembayaran'),
              const SizedBox(height: 10), const Divider(color: Colors.black12, thickness: 1), const SizedBox(height: 20),
              GestureDetector(
                onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PremiumLoginScreen())),
                child: Container(
                  width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.08), borderRadius: BorderRadius.circular(20)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: const [Icon(Icons.power_settings_new_rounded, color: Colors.redAccent, size: 22), SizedBox(width: 10), Text('Keluar Sesi', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w900, fontSize: 14))]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlRow(IconData iconRef, String textLabel) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Row(children: [Icon(iconRef, color: const Color(0xFF6EC6FF), size: 24), const SizedBox(width: 16), Expanded(child: Text(textLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis))])),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF6B7280)),
        ],
      ),
    );
  }
}