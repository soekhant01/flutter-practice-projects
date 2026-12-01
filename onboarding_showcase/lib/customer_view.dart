import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';

class CustomerView extends StatefulWidget {
  const CustomerView({
    super.key,
    required this.four,
    required this.five,
    required this.six,
    required this.seven,
  });

  final GlobalKey four;
  final GlobalKey five;
  final GlobalKey six;
  final GlobalKey seven;

  @override
  State<CustomerView> createState() => _CustomerViewState();
}

class _CustomerViewState extends State<CustomerView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  String _credit = 'No';
  final List<Customer> _customers = [];

  @override
  void initState() {
    ShowcaseView.register();
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ShowcaseView.get().startShowCase([widget.four]);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    ShowcaseView.get().unregister();
    super.dispose();
  }

  void _showAddCustomerSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          ShowcaseView.get().startShowCase([
            widget.five,
            widget.six,
            widget.seven,
          ]);
        });
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 8,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'New Customer',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Showcase(
                    key: widget.five,
                    title: 'Name',
                    description: 'Enter your Full Name',
                    child: TextFormField(
                      controller: _nameController,
                      onChanged: (value) {
                        if (value.trim().isNotEmpty) {
                          ShowcaseView.get().next();
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Name*',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Please enter a name'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Showcase(
                    key: widget.six,
                    title: 'Phone Number*',
                    description: 'Enter your Correct Phone Number',
                    child: TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      onChanged: (value) {
                        if (value.trim().isNotEmpty) {
                          ShowcaseView.get().next();
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Please enter a phone number'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Showcase(
                    key: widget.seven,
                    title: 'Address*',
                    description: 'Enter your Correct Address',
                    child: TextFormField(
                      controller: _addressController,
                      onChanged: (value) {
                        if (value.trim().isNotEmpty) {
                          ShowcaseView.get().next();
                          ShowcaseView.get().unregister();
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Address',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Please enter an address'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _credit,
                    decoration: const InputDecoration(
                      labelText: 'Credit',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Yes', child: Text('Yes')),
                      DropdownMenuItem(value: 'No', child: Text('No')),
                    ],
                    onChanged: (value) {
                      if (value != null) _credit = value;
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;

                      setState(() {
                        _customers.add(
                          Customer(
                            name: _nameController.text.trim(),
                            phone: _phoneController.text.trim(),
                            address: _addressController.text.trim(),
                            credit: _credit,
                          ),
                        );
                      });

                      _nameController.clear();
                      _phoneController.clear();
                      _addressController.clear();
                      _credit = 'No';
                      Navigator.of(context).pop();
                      ShowcaseView.get().unregister();
                    },
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          Showcase(
            key: widget.four,
            title: 'Add Customer',
            description: 'Tap here to add a new customer.',
            disposeOnTap: true,
            onTargetClick: () {
              _showAddCustomerSheet();
            },
            child: TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('အသစ်'),
            ),
          ),
        ],
      ),
      body: _customers.isEmpty
          ? const Center(child: Text('No customers yet. Tap + New to add one.'))
          : ListView.builder(
              itemCount: _customers.length,
              itemBuilder: (context, index) {
                final customer = _customers[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(customer.name),
                  subtitle: Text('${customer.phone} · ${customer.address}'),
                  trailing: Text('Credit: ${customer.credit}'),
                );
              },
            ),
    );
  }
}

class Customer {
  const Customer({
    required this.name,
    required this.phone,
    required this.address,
    required this.credit,
  });

  final String name;
  final String phone;
  final String address;
  final String credit;
}
