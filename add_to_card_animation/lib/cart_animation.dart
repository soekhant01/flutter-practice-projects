import 'package:flutter/material.dart';
import 'package:collection/collection.dart';

import 'product.dart';



class CartAnimation extends StatefulWidget {
  const CartAnimation({super.key});

  @override
  State<CartAnimation> createState() => _CartAnimationState();
}

class _CartAnimationState extends State<CartAnimation> with TickerProviderStateMixin {
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _cartKey = GlobalKey();

  late final AnimationController _flyCtrl;
  late final AnimationController _cartBounceCtrl;

  bool _isFlying = false;
  Offset _start = Offset.zero;
  Offset _end = Offset.zero;
  late Offset _ctrl;
  late final Animation<double> _t;
  late final Animation<double> _scaleTween;

  final List<Product> products = [
    Product(
      key: GlobalKey(),
      name: "Pepperoni Deluxe",
      price: "\$ 13.90",
      icon: Icons.local_pizza,
    ),
    Product(
      key: GlobalKey(),
      name: "Teriyaki Chicken",
      price: "\$ 18.99",
      icon: Icons.local_pizza,
    ),
    Product(
      key: GlobalKey(),
      name: "Chilli Chicken Pizza",
      price: "\$ 11.99",
      icon: Icons.local_pizza,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _flyCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _cartBounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));

    _t = CurvedAnimation(parent: _flyCtrl, curve: Curves.easeInOutCubic);
    _scaleTween = Tween<double>(begin: 1.0, end: 0.35)
        .animate(CurvedAnimation(parent: _flyCtrl, curve: Curves.easeIn));

    _flyCtrl.addStatusListener(
          (status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _isFlying = false;
          });
          _flyCtrl.reset();
          _cartBounceCtrl.forward(from: 0);
        }
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
    _flyCtrl.dispose();
    _cartBounceCtrl.dispose();
  }

  void _startAnimation({required GlobalKey productKey}) {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final productBox =
    productKey.currentContext?.findRenderObject() as RenderBox?;
    final cartBox = _cartKey.currentContext?.findRenderObject() as RenderBox?;

    if (stackBox == null || productBox == null || cartBox == null) return;

    final stackOrigin = stackBox.localToGlobal(Offset.zero);
    final startCenter =
        productBox.localToGlobal(productBox.size.center(Offset.zero)) -
            stackOrigin;
    final endCenter =
        cartBox.localToGlobal(cartBox.size.center(Offset.zero)) - stackOrigin;

    final midX = (startCenter.dx + endCenter.dx) / 2;
    final lift = (startCenter.dy - endCenter.dy).abs().clamp(120, 120);
    final control = Offset(midX,
        (startCenter.dy < endCenter.dy ? startCenter.dy : endCenter.dy) - lift);

    setState(() {
      _start = startCenter;
      _end = endCenter;
      _ctrl = control;
      _isFlying = true;
    });

    _flyCtrl.forward(from: 0);
  }

  Offset _bezier(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1 - t;
    return (p0 * (u * u)) + (p1 * (2 * u * t)) + (p2 * (t * t));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight)),
          child: Stack(
            key: _stackKey,
            children: [
              Positioned(
                  top: 48,
                  left: 24,
                  child: Text(
                    "Neo Pizza",
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.95)),
                  )),
              Positioned(
                  top: 44,
                  right: 24,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 1, end: 1.25)
                        .chain(CurveTween(curve: Curves.elasticOut))
                        .animate(_cartBounceCtrl),
                    child: Container(
                      key: _cartKey,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(blurRadius: 18, color: Color(0x66000000))
                          ]),
                      child: const Icon(
                        Icons.shopping_cart,
                        size: 28,
                        color: Colors.white,
                      ),
                    ),
                  )),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: products.mapIndexed(
                        (index, element) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 50),
                        child: productView(
                            productKey: element.key,
                            name: element.name,
                            price: element.price,
                            icon: element.icon),
                      );
                    },
                  ).toList(),
                ),
              ),
              if (_isFlying)
                AnimatedBuilder(
                  animation: _t,
                  builder: (context, child) {
                    final pos = _bezier(_start, _ctrl, _end, _t.value);
                    final scale = _scaleTween.value;
                    const size = 80.0;
                    return Positioned(
                        left: pos.dx - size / 2,
                        top: pos.dy - size / 2,
                        child: Transform.scale(
                          scale: scale,
                          child: child,
                        ));
                  },
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                            colors: [Color(0xFFFF9966), Color(0xFFFF5E62)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight),
                        boxShadow: [
                          BoxShadow(
                              color: const Color(0xFFFF6A88).withValues(alpha: 0.5),
                              blurRadius: 22)
                        ]),
                    child: const Icon(
                      Icons.local_pizza,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                )
            ],
          ),
        ));
  }

  Align productView(
      {required GlobalKey productKey,
        required String name,
        required String price,
        required IconData icon}) {
    return Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            key: productKey,
            width: 140,
            height: 140,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                    colors: [Color(0xFFFF9966), Color(0xFFFF5E62)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                boxShadow: [
                  BoxShadow(
                      color: const Color(0xFFFF6A88).withValues(alpha: 0.5),
                      blurRadius: 28,
                      spreadRadius: 2)
                ]),
            child: Icon(
              icon,
              color: Colors.white,
              size: 72,
            ),
          ),
          const SizedBox(
            height: 6,
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF),
                foregroundColor: Colors.black,
                padding:
                const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28)),
                elevation: 10),
            onPressed: () {
              _startAnimation(productKey: productKey);
            },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text(
              "Add to Cart",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          )
        ],
      ),
    );
  }
}