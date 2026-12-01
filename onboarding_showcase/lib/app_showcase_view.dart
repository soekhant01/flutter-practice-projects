import 'package:flutter/material.dart';
import 'package:onboarding_showcase/customer_view.dart';
import 'package:showcaseview/showcaseview.dart';

class AppShowcaseView extends StatefulWidget {
  const AppShowcaseView({super.key});

  @override
  State<AppShowcaseView> createState() => _AppShowcaseViewState();
}

class _AppShowcaseViewState extends State<AppShowcaseView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey _one = GlobalKey();
  final GlobalKey _two = GlobalKey();
  final GlobalKey _three = GlobalKey();
  final GlobalKey _four = GlobalKey();
  final GlobalKey _five = GlobalKey();
  final GlobalKey _six = GlobalKey();
  final GlobalKey _seven = GlobalKey();

  bool _isCustomerExpanded = false;

  @override
  void initState() {
    super.initState();

    ShowcaseView.register();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ShowcaseView.get().startShowCase([_one, _two]),
    );
  }

  void _onDrawerChanged(bool isOpened) {
    if (isOpened) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        // Start the second showcase after drawer opens.
        ShowcaseView.get().startShowCase([_two]);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      onDrawerChanged: _onDrawerChanged,
      appBar: AppBar(
        title: Text('ShowCase Example'),
        leading: Showcase(
          key: _one,
          title: 'Menu',
          description: 'Click here to see menu options',
          disposeOnTap: true,
          onTargetClick: () {
            _scaffoldKey.currentState?.openDrawer();
          },
          child: IconButton(
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
            icon: Icon(Icons.menu),
          ),
        ),
      ),
      drawer: demoDrawer(_four, _five, _six, _seven),
    );
  }

  Widget demoDrawer(
    GlobalKey four,
    GlobalKey five,
    GlobalKey six,
    GlobalKey seven,
  ) {
    return Drawer(
      child: ListView(
        // Important: Remove any padding from the ListView.
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text('Drawer Header'),
          ),
          Showcase(
            key: _two,
            title: 'Customers',
            description: 'Tap here to explore customer options.',
            disposeOnTap: true,
            onTargetClick: () {
              setState(() {
                _isCustomerExpanded = true;
              });

              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                ShowcaseView.get().startShowCase([_three]);
              });
            },

            child: ListTile(
              title: const Text('ဖောက်သည်'),
              trailing: Icon(
                _isCustomerExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
              ),
              onTap: () {
                setState(() {
                  _isCustomerExpanded = !_isCustomerExpanded;
                });
              },
            ),
          ),

          // Normal subcategory: No Showcase
          if (_isCustomerExpanded)
            ListTile(
              contentPadding: const EdgeInsets.only(left: 40),
              title: const Text('ဖောက်သည်မြို့နယ်များ'),
            ),

          if (_isCustomerExpanded)
            Showcase(
              key: _three,
              title: 'Customer List',
              description: 'View and manage your customers here.',
              disposeOnTap: true,
              onTargetClick: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CustomerView(
                      four: four,
                      five: five,
                      six: six,
                      seven: seven,
                    ),
                  ),
                );
              },
              child: ListTile(
                contentPadding: const EdgeInsets.only(left: 40),
                title: const Text('ဖောက်သည်'),
                onTap: () {},
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    ShowcaseView.get().unregister();
    super.dispose();
  }
}
