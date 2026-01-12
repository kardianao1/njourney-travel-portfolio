import 'package:flutter/material.dart';

class SelectPaymentMethodPage extends StatefulWidget {
  const SelectPaymentMethodPage({super.key});

  @override
  State<SelectPaymentMethodPage> createState() => _SelectPaymentMethodPageState();
}

class _SelectPaymentMethodPageState extends State<SelectPaymentMethodPage> {
  String? selectedMethod;

  final List<_PaymentGroup> groups = [
    _PaymentGroup(
      title: 'E-Wallet',
      options: [
        'Go-Pay',
        'OVO',
      ],
    ),
    _PaymentGroup(
      title: 'Credit/Debit Card',
      options: [
        'VISA',
      ],
    ),
    _PaymentGroup(
      title: 'Transfer via Virtual Account',
      options: [
        'BCA',
        'BNI',
        'Mandiri',
        'Permata',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Select Payment Method',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F7FB),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x11000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: groups
                    .map((group) => _buildGroup(group))
                    .toList(growable: false),
              ),
            ),
          ),
          const Spacer(),
          _buildBottomButton(context),
        ],
      ),
    );
  }

  Widget _buildGroup(_PaymentGroup group) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(
          group.title,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF0D8AFF),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        ...group.options.map(
          (option) => _buildOption(option),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildOption(String label) {
    final bool isSelected = selectedMethod == label;

    return InkWell(
      onTap: () {
        setState(() {
          selectedMethod = label;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            // kotak abu-abu di kiri (icon placeholder)
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                ),
              ),
            ),
            // lingkaran radio di kanan
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF0D8AFF)
                      : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0D8AFF),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      width: double.infinity,
      child: SizedBox(
        height: 52,
        child: ElevatedButton(
          onPressed: () {
            if (selectedMethod == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please select a payment method first.'),
                ),
              );
              return;
            }

            // Sementara hanya konfirmasi; di real app lanjut ke halaman checkout.
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Checkout with $selectedMethod (dummy).'),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D8AFF),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Proceed to Checkout',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentGroup {
  final String title;
  final List<String> options;

  _PaymentGroup({
    required this.title,
    required this.options,
  });
}
