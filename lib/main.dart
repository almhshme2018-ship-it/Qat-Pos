import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:intl/intl.dart';

void main() => runApp(const QatPosApp());

const forest = Color(0xFF064B2B);
const deepGreen = Color(0xFF03391F);
const leaf = Color(0xFF168B3D);
const gold = Color(0xFFD7B64A);
const pageBg = Color(0xFFF3F6F1);

class QatPosApp extends StatelessWidget {
  const QatPosApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'عبد الرحمن العديني',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: pageBg,
      colorScheme: ColorScheme.fromSeed(seedColor: forest),
      appBarTheme: const AppBarTheme(
        backgroundColor: forest,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    ),
    home: const ShopHome(),
  );
}

class Product {
  Product(this.name, this.price, this.stock);
  String name;
  double price, stock;
}

class Customer {
  Customer(this.name, this.phone);
  String name, phone;
  double balance = 0;
}

class Sale {
  Sale(this.product, this.qty, this.total, this.date, this.customer);
  String product, customer;
  double qty, total;
  DateTime date;
}

class ShopHome extends StatefulWidget {
  const ShopHome({super.key});

  @override
  State<ShopHome> createState() => _ShopHomeState();
}

class _ShopHomeState extends State<ShopHome> {
  int page = 0;

  final products = <Product>[
    Product('قات بازي', 12000, 20),
    Product('قات قطل', 10000, 15),
    Product('قات جمام', 8000, 12),
    Product('سمين ناشف', 6000, 10),
  ];

  final customers = <Customer>[];
  final sales = <Sale>[];
  final expenses = <Map<String, dynamic>>[];

  double cash = 0;
  double purchaseCosts = 0;
  double collections = 0;

  final fmt = NumberFormat('#,##0', 'en');

  String money(num value) => fmt.format(value);

  double get debts =>
      customers.fold(0, (sum, c) => sum + c.balance);

  double get todaySales => sales
      .where((s) => DateUtils.isSameDay(s.date, DateTime.now()))
      .fold(0, (sum, s) => sum + s.total);

  @override
  Widget build(BuildContext context) {
    final screens = [
      dashboard(),
      salesPage(),
      stockPage(),
      customersPage(),
      morePage(),
    ];

    return Directionality(textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 62,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco, color: Color(0xFFB8E7A6), size: 28),
              SizedBox(width: 8),
              Text(
                'عبد الرحمن العديني',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () => setState(() => page = 4),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        body: IndexedStack(
          index: page,
          children: screens,
        ),
        bottomNavigationBar: NavigationBar(
          height: 68,
          selectedIndex: page,
          onDestinationSelected: (v) => setState(() => page = v),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.point_of_sale_outlined),
              selectedIcon: Icon(Icons.point_of_sale),
              label: 'المبيعات',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'المخزون',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups),
              label: 'العملاء',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu),
              selectedIcon: Icon(Icons.menu_open),
              label: 'المزيد',
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboard() => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [forest, deepGreen],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 27,
              backgroundColor: Color(0x33FFFFFF),
              child: Icon(
                Icons.eco,
                color: Color(0xFFD9F4C8),
                size: 34,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'لوحة التحكم اليومية',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'اليوم: ${DateFormat('yyyy/MM/dd').format(DateTime.now())}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.calendar_month, color: gold),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          metric(
            'المبيعات',
            todaySales,
            Icons.shopping_cart,
            const Color(0xFFE4F3DF),
            const Color(0xFF17632E),
          ),
          metric(
            'الديون',
            debts,
            Icons.account_balance_wallet,
            const Color(0xFFF0E7FA),
            const Color(0xFF7543A5),
          ),
          metric(
            'المشتريات',
            purchaseCosts,
            Icons.local_shipping,
            const Color(0xFFE4EEFA),
            const Color(0xFF245D9A),
          ),
          metric(
            'التكاليف',
            expenses.fold<double>(
              0,
              (s, e) => s + (e['amount'] as double),
            ),
            Icons.settings,
            const Color(0xFFFFEFD9),
            const Color(0xFF9A5B16),
          ),
        ],
      ),
      const SizedBox(height: 18),
      const Text(
        'العمليات السريعة',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: deepGreen,
        ),
      ),
      const SizedBox(height: 10),
      actionButton(
        'إضافة شراء',
        Icons.shopping_cart,
        leaf,
        purchaseDialog,
      ),
      actionButton(
        'تسجيل بيع',
        Icons.sell,
        const Color(0xFF2367B5),
        () => setState(() => page = 1),
      ),
      actionButton(
        'إضافة دفعة / تحصيل',
        Icons.payments,
        const Color(0xFF74317F),
        collectionDialog,
      ),
      const SizedBox(height: 12),
      const Text(
        'ملخص المخزون',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: deepGreen,
        ),
      ),
      ...products.map(
        (p) => Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE5F2DF),
              child: Icon(Icons.eco, color: leaf),
            ),
            title: Text(
              p.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('المتوفر: ${money(p.stock)} حبة'),
            trailing: Text(
              '${money(p.price)} ريال',
              style: const TextStyle(
                color: forest,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget metric(
    String title,
    double value,
    IconData icon,
    Color bg,
    Color fg,
  ) => SizedBox(
    width: (MediaQuery.of(context).size.width - 38) / 2,
    child: Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 28),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  money(value),
                  style: TextStyle(
                    color: fg,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'ريال',
                  style: TextStyle(color: fg, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget actionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: SizedBox(
      height: 48,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
  );

  Widget heading(String title, IconData icon) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 8, 2, 12),
    child: Row(
      children: [
        Icon(icon, color: forest),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: deepGreen,
          ),
        ),
      ],
    ),
  );
    Widget salesPage() => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      heading('تسجيل بيع', Icons.point_of_sale),
      ...products.map((p) => Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE5F2DF),
            child: Icon(Icons.eco, color: leaf),
          ),
          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('السعر: ${money(p.price)} ريال • المتوفر: ${money(p.stock)}'),
          trailing: IconButton(
            icon: const Icon(Icons.add_circle, color: leaf, size: 32),
            onPressed: () => sellDialog(p),
          ),
        ),
      )),
      heading('آخر المبيعات', Icons.receipt_long),
      if (sales.isEmpty)
        const EmptyNote(text: 'لا توجد مبيعات مسجلة حتى الآن'),
      ...sales.reversed.map((s) => Card(
        child: ListTile(
          title: Text(s.product),
          subtitle: Text(
            '${DateFormat('yyyy/MM/dd hh:mm a').format(s.date)} • ${s.customer}',
          ),
          trailing: Text(
            '${money(s.total)} ريال',
            style: const TextStyle(
              color: forest,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      )),
    ],
  );

  Future<void> sellDialog(Product product) async {
    final qty = TextEditingController(text: '1');
    final paid = TextEditingController();
    Customer? selected;
    bool credit = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) {
          final count = double.tryParse(qty.text) ?? 0;
          final total = count * product.price;

          return AlertDialog(
            title: Text('بيع ${product.name}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('المتوفر: ${money(product.stock)} حبة'),
                  TextField(
                    controller: qty,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'عدد الحبات',
                    ),
                    onChanged: (_) => refresh(() {}),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'الإجمالي: ${money(total)} ريال',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: forest,
                    ),
                  ),
                  SwitchListTile(
                    value: credit,
                    title: const Text('بيع آجل'),
                    onChanged: (v) => refresh(() => credit = v),
                  ),
                  if (credit) ...[
                    DropdownButtonFormField<Customer>(
                      value: selected,
                      decoration: const InputDecoration(
                        labelText: 'اختر العميل',
                      ),
                      items: customers.map((c) =>
                        DropdownMenuItem(
                          value: c,
                          child: Text(c.name),
                        ),
                      ).toList(),
                      onChanged: (v) => refresh(() => selected = v),
                    ),
                    TextField(
                      controller: paid,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'المدفوع الآن',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  final q = double.tryParse(qty.text) ?? 0;
                  final received = credit
                      ? (double.tryParse(paid.text) ?? 0)
                      : q * product.price;

                  if (q <= 0 ||
                      q > product.stock ||
                      received < 0 ||
                      received > q * product.price ||
                      (credit && selected == null)) {
                    showMessage('تحقق من الكمية والعميل والمبلغ');
                    return;
                  }

                  final totalValue = q * product.price;
                  product.stock -= q;
                  cash += received;

                  if (credit) {
                    selected!.balance += totalValue - received;
                  }

                  sales.add(
                    Sale(
                      product.name,
                      q,
                      totalValue,
                      DateTime.now(),
                      credit ? selected!.name : 'نقدي',
                    ),
                  );

                  Navigator.pop(dialogContext);
                  setState(() {});
                  showMessage('تم تسجيل البيع بنجاح');
                },
                child: const Text('حفظ البيع'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget stockPage() => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          heading('المخزون الحالي', Icons.inventory_2),
          FilledButton.icon(
            onPressed: purchaseDialog,
            icon: const Icon(Icons.add),
            label: const Text('شراء'),
          ),
        ],
      ),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE2F3D8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'تتحدث الكميات عند تسجيل البيع والشراء.',
          style: TextStyle(
            color: deepGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(height: 10),
      ...products.map((p) => Card(
        child: ListTile(
          leading: const Icon(Icons.eco, color: leaf, size: 30),
          title: Text(
            p.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('الكمية الحالية: ${money(p.stock)} حبة'),
          trailing: Text(
            '${money(p.price)} ريال',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: forest,
            ),
          ),
        ),
      )),
    ],
  );

  Future<void> purchaseDialog() async {
    final qty = TextEditingController();
    final dealer = TextEditingController(text: '0');
    final labor = TextEditingController(text: '0');
    final bags = TextEditingController(text: '0');
    final transport = TextEditingController(text: '0');
    Product selected = products.first;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) {
          final extra =
              (double.tryParse(dealer.text) ?? 0) +
              (double.tryParse(labor.text) ?? 0) +
              (double.tryParse(bags.text) ?? 0) +
              (double.tryParse(transport.text) ?? 0);

          return AlertDialog(
            title: const Text('تسجيل شراء'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Product>(
                    value: selected,
                    decoration: const InputDecoration(
                      labelText: 'نوع القات',
                    ),
                    items: products.map((p) =>
                      DropdownMenuItem(
                        value: p,
                        child: Text(p.name),
                      ),
                    ).toList(),
                    onChanged: (v) =>
                      refresh(() => selected = v ?? selected),
                  ),
                  TextField(
                    controller: qty,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'الكمية / عدد الحبات',
                    ),
                  ),
                  TextField(
                    controller: dealer,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'أجر الوسيط / الدلال',
                    ),
                    onChanged: (_) => refresh(() {}),
                  ),
                  TextField(
                    controller: labor,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'أجور العمال',
                    ),
                    onChanged: (_) => refresh(() {}),
                  ),
                  TextField(
                    controller: bags,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'قيمة الأكياس',
                    ),
                    onChanged: (_) => refresh(() {}),
                  ),
                  TextField(
                    controller: transport,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'أجر التوصيل',
                    ),
                    onChanged: (_) => refresh(() {}),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'التكاليف الإضافية: ${money(extra)} ريال',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: forest,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  final q = double.tryParse(qty.text) ?? 0;

                  if (q <= 0) {
                    showMessage('أدخل كمية صحيحة');
                    return;
                  }

                  selected.stock += q;
                  purchaseCosts += extra;
                  cash -= extra;

                  Navigator.pop(dialogContext);
                  setState(() {});
                  showMessage('تمت إضافة الكمية للمخزون');
                },
                child: const Text('حفظ الشراء'),
              ),
            ],
          );
        },
      ),
    );
  }
    Widget customersPage() => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          heading('العملاء والديون', Icons.groups),
          FilledButton.icon(
            onPressed: addCustomerDialog,
            icon: const Icon(Icons.person_add),
            label: const Text('إضافة'),
          ),
        ],
      ),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFFF9DFDC),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          'إجمالي الديون: ${money(debts)} ريال',
          style: const TextStyle(
            color: Color(0xFFB3261E),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(height: 10),
      if (customers.isEmpty)
        const EmptyNote(
          text: 'أضف العملاء لمتابعة أرصدتهم ودفعاتهم',
        ),
      ...customers.map((c) => Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE1EDFA),
            child: Icon(Icons.person, color: Color(0xFF2867A8)),
          ),
          title: Text(
            c.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(c.phone),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'الرصيد: ${money(c.balance)}',
                style: TextStyle(
                  color: c.balance > 0 ? Colors.red : forest,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (c.balance > 0)
                GestureDetector(
                  onTap: () => collectionDialog(customer: c),
                  child: const Text(
                    'تسجيل دفعة',
                    style: TextStyle(color: leaf, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      )),
    ],
  );

  Future<void> addCustomerDialog() async {
    final name = TextEditingController();
    final phone = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة عميل'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'اسم العميل',
              ),
            ),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (name.text.trim().isEmpty) return;

              customers.add(
                Customer(name.text.trim(), phone.text.trim()),
              );

              Navigator.pop(dialogContext);
              setState(() {});
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> collectionDialog({Customer? customer}) async {
    final amount = TextEditingController();
    Customer? chosen = customer;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('تسجيل دفعة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (customer == null)
                DropdownButtonFormField<Customer>(
                  value: chosen,
                  decoration: const InputDecoration(
                    labelText: 'العميل',
                  ),
                  items: customers.map((c) =>
                    DropdownMenuItem(
                      value: c,
                      child: Text(c.name),
                    ),
                  ).toList(),
                  onChanged: (v) => refresh(() => chosen = v),
                ),
              if (chosen != null)
                Text(
                  'الرصيد الحالي: ${money(chosen!.balance)} ريال',
                ),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'المبلغ المستلم',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                final value = double.tryParse(amount.text) ?? 0;

                if (chosen == null ||
                    value <= 0 ||
                    value > chosen!.balance) {
                  showMessage(
                    'اختر العميل وأدخل مبلغًا لا يتجاوز رصيده',
                  );
                  return;
                }

                chosen!.balance -= value;
                cash += value;
                collections += value;

                Navigator.pop(dialogContext);
                setState(() {});
                showMessage('تم تسجيل التحصيل');
              },
              child: const Text('حفظ الدفعة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget morePage() => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      heading('المزيد والتقارير', Icons.analytics),

      Card(
        child: ListTile(
          leading: const Icon(Icons.receipt_long, color: forest),
          title: const Text('التقارير والسجلات'),
          subtitle: const Text('ملخص المبيعات والتحصيلات'),
          onTap: showReport,
        ),
      ),

      Card(
        child: ListTile(
          leading: const Icon(Icons.payments, color: forest),
          title: const Text('الديون والدفعات'),
          subtitle: Text(
            'إجمالي الديون: ${money(debts)} ريال',
          ),
          onTap: () => setState(() => page = 3),
        ),
      ),

      Card(
        child: ListTile(
          leading: const Icon(Icons.money_off, color: forest),
          title: const Text('المصروفات'),
          subtitle: const Text('إيجار وأجور ومصاريف المحل'),
          onTap: expenseDialog,
        ),
      ),

      Card(
        child: ListTile(
          leading: const Icon(Icons.account_balance, color: forest),
          title: const Text('الصندوق'),
          subtitle: Text(
            'الرصيد النقدي: ${money(cash)} ريال',
          ),
        ),
      ),

      const SizedBox(height: 14),

      const Center(
        child: Text(
          'عبد الرحمن العديني • نظام إدارة المحل',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    ],
  );

  Future<void> showReport() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('التقارير والسجلات'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'إجمالي المبيعات: ${money(sales.fold<double>(0, (s, x) => s + x.total))} ريال',
            ),
            Text('التحصيلات: ${money(collections)} ريال'),
            Text(
              'تكاليف المشتريات الإضافية: ${money(purchaseCosts)} ريال',
            ),
            Text(
              'المصروفات: ${money(expenses.fold<double>(0, (s, x) => s + (x['amount'] as double)))} ريال',
            ),
            Text('الديون الحالية: ${money(debts)} ريال'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Future<void> expenseDialog() async {
    final title = TextEditingController();
    final amount = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة مصروف'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(
                labelText: 'نوع المصروف',
              ),
            ),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'المبلغ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(amount.text) ?? 0;

              if (title.text.trim().isEmpty || value <= 0) return;

              expenses.add({
                'title': title.text.trim(),
                'amount': value,
              });

              cash -= value;

              Navigator.pop(dialogContext);
              setState(() {});
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }
}

class EmptyNote extends StatelessWidget {
  const EmptyNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Center(
      child: Text(
        text,
        style: const TextStyle(color: Colors.black54),
      ),
    ),
  );
}
