import 'package:flutter/material.dart';

void main() => runApp(const QatPosApp());

const green = Color(0xFF123D2A);
const gold = Color(0xFFD4AF37);

class QatPosApp extends StatelessWidget {
  const QatPosApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'عبد الرحمن العديني',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: green),
      scaffoldBackgroundColor: const Color(0xFFF4F6F3), appBarTheme: const AppBarTheme(backgroundColor: green, foregroundColor: Colors.white)),
    home: const Home(),
  );
}

class Product { Product(this.name,this.price,this.stock); String name; double price; double stock; }
class Customer { Customer(this.name,this.phone); String name,phone; double balance=0; }
class Sale { Sale(this.name,this.qty,this.total,this.date); String name; double qty,total; DateTime date; }

class Home extends StatefulWidget { const Home({super.key}); @override State<Home> createState()=>_HomeState(); }
class _HomeState extends State<Home> {
  int tab=0;
  final products=[Product('قات بازي',12000,20),Product('قات قطل',10000,15),Product('قات جمام',8000,12),Product('سمين ناشف',6000,10)];
  final customers=<Customer>[];
  final sales=<Sale>[];
  final expenses=<Map<String,Object>>[];
  double cash=0;
  final tabs=['الرئيسية','البيع','المخزون','العملاء','المصروفات'];
  @override Widget build(BuildContext context){
    return Directionality(textDirection: TextDirection.rtl,child: Scaffold(
      appBar: AppBar(title: const Text('عبد الرحمن العديني'),centerTitle:true),
      body: IndexedStack(index:tab,children:[dashboard(),salePage(),stockPage(),customerPage(),expensePage()]),
      bottomNavigationBar: NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),
        destinations: const [NavigationDestination(icon:Icon(Icons.home),label:'الرئيسية'),NavigationDestination(icon:Icon(Icons.point_of_sale),label:'البيع'),NavigationDestination(icon:Icon(Icons.inventory_2),label:'المخزون'),NavigationDestination(icon:Icon(Icons.people),label:'العملاء'),NavigationDestination(icon:Icon(Icons.money_off),label:'المصروفات')]),
    ));
  }
  Widget dashboard()=>ListView(padding:const EdgeInsets.all(16),children:[
    const Text('لوحة المحل',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
    const SizedBox(height:14), Wrap(spacing:12,runSpacing:12,children:[
      metric('مبيعات اليوم',sales.fold(0.0,(a,s)=>a+s.total),'ر.ي'),
      metric('الصندوق',cash,'ر.ي'),metric('عدد العملاء',customers.length.toDouble(),''),
      metric('عدد الأصناف',products.length.toDouble(),''),
    ]),
    const SizedBox(height:20),const Text('الأصناف',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    ...products.map((p)=>Card(child:ListTile(title:Text(p.name),subtitle:Text('المتوفر: ${p.stock}'),trailing:Text('${p.price.toStringAsFixed(0)} ر.ي')))),
    const SizedBox(height:12),const Text('ملاحظة: هذه النسخة الأولية تحفظ البيانات أثناء فتح التطبيق فقط.',style:TextStyle(color:Colors.redAccent))
  ]);
  Widget metric(String title,double value,String unit)=>SizedBox(width:160,child:Card(color:Colors.white,child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title),const SizedBox(height:8),Text('${value.toStringAsFixed(0)} $unit',style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:green))]))));
  Widget salePage()=>ListView(padding:const EdgeInsets.all(12),children:[
    const Text('بيع جديد',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
    ...products.map((p)=>Card(child:ListTile(title:Text(p.name),subtitle:Text('السعر ${p.price.toStringAsFixed(0)} ر.ي | المتوفر ${p.stock}'),trailing:IconButton(icon:const Icon(Icons.add_circle,color:green,size:32),onPressed:()=>sell(p))))),
    const Divider(),const Text('آخر المبيعات',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
    ...sales.reversed.map((s)=>ListTile(title:Text(s.name),subtitle:Text('${s.qty} جرْبة'),trailing:Text('${s.total.toStringAsFixed(0)} ر.ي')))
  ]);
  void sell(Product p){if(p.stock<=0){msg('المخزون غير كاف');return;}p.stock-=1;cash+=p.price;sales.add(Sale(p.name,1,p.price,DateTime.now()));setState((){});msg('تم تسجيل بيع نقدي واحد');}
  Widget stockPage()=>ListView(padding:const EdgeInsets.all(12),children:[Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('المخزون',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),ElevatedButton.icon(onPressed:addStock,icon:const Icon(Icons.add),label:const Text('إضافة'))]),...products.map((p)=>Card(child:ListTile(title:Text(p.name),subtitle:Text('الكمية ${p.stock}'),trailing:Text('${p.price.toStringAsFixed(0)} ر.ي'))))]);
  void addStock(){final q=TextEditingController();final price=TextEditingController();Product? chosen=products.first;showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('إضافة مخزون'),content:Column(mainAxisSize:MainAxisSize.min,children:[DropdownButtonFormField<Product>(value:chosen,items:products.map((p)=>DropdownMenuItem(value:p,child:Text(p.name))).toList(),onChanged:(v)=>chosen=v),TextField(controller:q,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'الكمية')),TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'سعر البيع'))]),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('إلغاء')),TextButton(onPressed:(){final qty=double.tryParse(q.text)??0;final pr=double.tryParse(price.text);if(qty>0&&chosen!=null){chosen!.stock+=qty;if(pr!=null&&pr>0)chosen!.price=pr;setState((){});}Navigator.pop(context);},child:const Text('حفظ'))]));}
  Widget customerPage()=>ListView(padding:const EdgeInsets.all(12),children:[Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('العملاء',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),ElevatedButton.icon(onPressed:addCustomer,icon:const Icon(Icons.person_add),label:const Text('عميل'))]),if(customers.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('لا يوجد عملاء بعد')), ...customers.map((c)=>Card(child:ListTile(title:Text(c.name),subtitle:Text(c.phone),trailing:Text('الرصيد ${c.balance.toStringAsFixed(0)}'))))]);
  void addCustomer(){final n=TextEditingController(),p=TextEditingController();showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('عميل جديد'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'الاسم')),TextField(controller:p,decoration:const InputDecoration(labelText:'الهاتف'),keyboardType:TextInputType.phone)]),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('إلغاء')),TextButton(onPressed:(){if(n.text.trim().isNotEmpty){customers.add(Customer(n.text.trim(),p.text.trim()));setState((){});}Navigator.pop(context);},child:const Text('حفظ'))]));}
  Widget expensePage()=>ListView(padding:const EdgeInsets.all(12),children:[Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('المصروفات',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),ElevatedButton.icon(onPressed:addExpense,icon:const Icon(Icons.add),label:const Text('مصروف'))]),...expenses.map((e)=>Card(child:ListTile(title:Text(e['title'] as String),trailing:Text('${e['amount']} ر.ي'))))]);
  void addExpense(){final n=TextEditingController(),a=TextEditingController();showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('مصروف جديد'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'نوع المصروف')),TextField(controller:a,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'المبلغ'))]),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('إلغاء')),TextButton(onPressed:(){final amount=double.tryParse(a.text)??0;if(n.text.trim().isNotEmpty&&amount>0){expenses.add({'title':n.text.trim(),'amount':amount});cash-=amount;setState((){});}Navigator.pop(context);},child:const Text('حفظ'))]));}
  void msg(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));
}
