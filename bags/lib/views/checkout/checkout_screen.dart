import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/checkout_viewmodel.dart';
import '../../models/address_model.dart';
import '../../config/routes.dart';
import '../../utils/validators.dart';
import '../../utils/formatters.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final authVM = context.read<AuthViewModel>();
    final cartVM = context.read<CartViewModel>();
    final checkoutVM = context.read<CheckoutViewModel>();

    final address = AddressModel(
      name: _nameController.text.trim(),
      street: _streetController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      zipCode: _zipController.text.trim(),
      phone: _phoneController.text.trim(),
    );

    final success = await checkoutVM.placeOrder(
      userId: authVM.user!.uid,
      cartItems: cartVM.cartItems,
      address: address,
      subtotal: cartVM.subtotal,
      shippingCost: cartVM.shippingCost,
    );

    if (success && mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.orderConfirmation,
        ModalRoute.withName(AppRoutes.main),
        arguments: checkoutVM.orderId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CHECKOUT')),
      body: Consumer<CartViewModel>(
        builder: (context, cartVM, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SHIPPING ADDRESS',
                      style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'FULL NAME'),
                    validator: Validators.validateName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _streetController,
                    decoration:
                        const InputDecoration(labelText: 'STREET ADDRESS'),
                    validator: (v) =>
                        Validators.validateRequired(v, 'Street address'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cityController,
                          decoration: const InputDecoration(labelText: 'CITY'),
                          validator: (v) =>
                              Validators.validateRequired(v, 'City'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _stateController,
                          decoration: const InputDecoration(labelText: 'STATE'),
                          validator: (v) =>
                              Validators.validateRequired(v, 'State'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _zipController,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'ZIP CODE'),
                          validator: (v) =>
                              Validators.validateRequired(v, 'ZIP code'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(labelText: 'PHONE'),
                          validator: Validators.validatePhone,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Order summary
                  Text('ORDER SUMMARY',
                      style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 12),
                  ...cartVM.cartItems.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item.productName} x${item.quantity}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            Text(Formatters.currency(item.totalPrice)),
                          ],
                        ),
                      )),
                  const SizedBox(height: 8),
                  const Divider(),
                  _summaryRow(context, 'Subtotal',
                      Formatters.currency(cartVM.subtotal)),
                  _summaryRow(
                      context,
                      'Shipping',
                      cartVM.shippingCost == 0
                          ? 'FREE'
                          : Formatters.currency(cartVM.shippingCost)),
                  const Divider(),
                  _summaryRow(
                      context, 'Total', Formatters.currency(cartVM.total),
                      isBold: true),
                  const SizedBox(height: 24),

                  // Place order button
                  Consumer<CheckoutViewModel>(
                    builder: (context, checkoutVM, _) {
                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              checkoutVM.isLoading ? null : _placeOrder,
                          child: checkoutVM.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('PLACE ORDER'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value,
              style: isBold
                  ? Theme.of(context).textTheme.titleLarge
                  : Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
