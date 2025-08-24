import 'package:flutter/material.dart';
import '../models/widget_info.dart';

final List<WidgetInfo> widgetsData = [
  // Layout Widgets
  WidgetInfo(
    id: 'container',
    name: 'Container',
    description:
        'Eng ko\'p ishlatiladigan widget. Boshqa widgetlarni o\'rab, padding, margin, decoration va boshqa xususiyatlar beradi.',
    category: WidgetCategory.layout,
    code: '''Container(
  width: 200,
  height: 100,
  padding: EdgeInsets.all(16),
  margin: EdgeInsets.all(8),
  decoration: BoxDecoration(
    color: Colors.blue,
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text(
    'Container Widget',
    style: TextStyle(color: Colors.white),
  ),
)''',
    demoBuilder: () => Container(
      width: 200,
      height: 100,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Container Widget',
        style: TextStyle(color: Colors.white),
      ),
    ),
    tags: ['layout', 'decoration', 'padding', 'margin'],
  ),

  WidgetInfo(
    id: 'column',
    name: 'Column',
    description:
        'Widgetlarni vertikal yo\'nalishda (yuqoridan pastga) joylashtiradi.',
    category: WidgetCategory.layout,
    code: '''Column(
  mainAxisAlignment: MainAxisAlignment.center,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text('Birinchi element'),
    Text('Ikkinchi element'),
    Icon(Icons.star),
  ],
)''',
    demoBuilder: () => const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Birinchi element'),
        Text('Ikkinchi element'),
        Icon(Icons.star),
      ],
    ),
    tags: ['layout', 'vertical', 'children'],
  ),

  WidgetInfo(
    id: 'row',
    name: 'Row',
    description:
        'Widgetlarni gorizontal yo\'nalishda (chapdan o\'ngga) joylashtiradi.',
    category: WidgetCategory.layout,
    code: '''Row(
  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  children: [
    Icon(Icons.home),
    Text('Uy'),
    Icon(Icons.favorite),
  ],
)''',
    demoBuilder: () => const Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [Icon(Icons.home), Text('Uy'), Icon(Icons.favorite)],
    ),
    tags: ['layout', 'horizontal', 'children'],
  ),

  WidgetInfo(
    id: 'stack',
    name: 'Stack',
    description: 'Widgetlarni bir-birining ustiga qo\'yish uchun ishlatiladi.',
    category: WidgetCategory.layout,
    code: '''Stack(
  children: [
    Container(
      width: 100,
      height: 100,
      color: Colors.red,
    ),
    Positioned(
      top: 20,
      left: 20,
      child: Container(
        width: 50,
        height: 50,
        color: Colors.blue,
      ),
    ),
  ],
)''',
    demoBuilder: () => Stack(
      children: [
        Container(width: 100, height: 100, color: Colors.red),
        Positioned(
          top: 20,
          left: 20,
          child: Container(width: 50, height: 50, color: Colors.blue),
        ),
      ],
    ),
    tags: ['layout', 'overlay', 'positioned'],
  ),

  WidgetInfo(
    id: 'center',
    name: 'Center',
    description: 'Child widgetni markazga joylashtiradi.',
    category: WidgetCategory.layout,
    code: '''Center(
  child: Text(
    'Markazda joylashgan matn',
    style: TextStyle(fontSize: 18),
  ),
)''',
    demoBuilder: () => const Center(
      child: Text('Markazda joylashgan matn', style: TextStyle(fontSize: 18)),
    ),
    tags: ['layout', 'center', 'alignment'],
  ),

  // Material Components
  WidgetInfo(
    id: 'elevated_button',
    name: 'ElevatedButton',
    description:
        'Material Design ko\'rinishidagi tugma. Bosilganda action bajaradi.',
    category: WidgetCategory.material,
    code: '''ElevatedButton(
  onPressed: () {
    print('Tugma bosildi!');
  },
  child: Text('Bosing'),
)''',
    demoBuilder: () => ElevatedButton(
      onPressed: () {
        print('Tugma bosildi!');
      },
      child: const Text('Bosing'),
    ),
    tags: ['button', 'material', 'action'],
  ),

  WidgetInfo(
    id: 'text_field',
    name: 'TextField',
    description: 'Foydalanuvchi matn kiritishi uchun input maydoni.',
    category: WidgetCategory.input,
    code: '''TextField(
  decoration: InputDecoration(
    labelText: 'Ismingizni kiriting',
    border: OutlineInputBorder(),
    prefixIcon: Icon(Icons.person),
  ),
)''',
    demoBuilder: () => const TextField(
      decoration: InputDecoration(
        labelText: 'Ismingizni kiriting',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person),
      ),
    ),
    tags: ['input', 'text', 'form'],
  ),

  WidgetInfo(
    id: 'card',
    name: 'Card',
    description: 'Material Design card ko\'rinishida kontent ko\'rsatadi.',
    category: WidgetCategory.material,
    code: '''Card(
  elevation: 4,
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Text('Card ichidagi matn'),
  ),
)''',
    demoBuilder: () => const Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Text('Card ichidagi matn'),
      ),
    ),
    tags: ['material', 'card', 'elevation'],
  ),

  WidgetInfo(
    id: 'list_tile',
    name: 'ListTile',
    description:
        'Ro\'yxat elementlari uchun tayyor shablon. Icon, title, subtitle va trailing elementlar bilan.',
    category: WidgetCategory.material,
    code: '''ListTile(
  leading: Icon(Icons.person),
  title: Text('Foydalanuvchi'),
  subtitle: Text('Qo\'shimcha ma\'lumot'),
  trailing: Icon(Icons.arrow_forward),
  onTap: () {
    print('ListTile bosildi');
  },
)''',
    demoBuilder: () => ListTile(
      leading: const Icon(Icons.person),
      title: const Text('Foydalanuvchi'),
      subtitle: const Text('Qo\'shimcha ma\'lumot'),
      trailing: const Icon(Icons.arrow_forward),
      onTap: () {
        print('ListTile bosildi');
      },
    ),
    tags: ['material', 'list', 'tile'],
  ),

  WidgetInfo(
    id: 'app_bar',
    name: 'AppBar',
    description: 'Ilovaning yuqori qismidagi navigation bar.',
    category: WidgetCategory.material,
    code: '''AppBar(
  title: Text('Sarlavha'),
  backgroundColor: Colors.blue,
  actions: [
    IconButton(
      icon: Icon(Icons.search),
      onPressed: () {},
    ),
    IconButton(
      icon: Icon(Icons.more_vert),
      onPressed: () {},
    ),
  ],
)''',
    demoBuilder: () => AppBar(
      title: const Text('Sarlavha'),
      backgroundColor: Colors.blue,
      actions: [
        IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
      ],
    ),
    tags: ['material', 'appbar', 'navigation'],
  ),

  // Input Widgets
  WidgetInfo(
    id: 'checkbox',
    name: 'Checkbox',
    description: 'Foydalanuvchi tanlash/tanlamaslik uchun checkbox.',
    category: WidgetCategory.input,
    code: '''bool isChecked = false;

Checkbox(
  value: isChecked,
  onChanged: (bool? value) {
    setState(() {
      isChecked = value ?? false;
    });
  },
)''',
    demoBuilder: () => StatefulBuilder(
      builder: (context, setState) {
        bool isChecked = false;
        return Checkbox(
          value: isChecked,
          onChanged: (bool? value) {
            setState(() {
              isChecked = value ?? false;
            });
          },
        );
      },
    ),
    tags: ['input', 'checkbox', 'selection'],
  ),

  WidgetInfo(
    id: 'switch',
    name: 'Switch',
    description: 'On/Off holatini boshqarish uchun switch.',
    category: WidgetCategory.input,
    code: '''bool isSwitched = false;

Switch(
  value: isSwitched,
  onChanged: (bool value) {
    setState(() {
      isSwitched = value;
    });
  },
)''',
    demoBuilder: () => StatefulBuilder(
      builder: (context, setState) {
        bool isSwitched = false;
        return Switch(
          value: isSwitched,
          onChanged: (bool value) {
            setState(() {
              isSwitched = value;
            });
          },
        );
      },
    ),
    tags: ['input', 'switch', 'toggle'],
  ),

  WidgetInfo(
    id: 'slider',
    name: 'Slider',
    description: 'Qiymatni tanlash uchun slider.',
    category: WidgetCategory.input,
    code: '''double sliderValue = 50.0;

Slider(
  value: sliderValue,
  min: 0.0,
  max: 100.0,
  divisions: 10,
  label: sliderValue.round().toString(),
  onChanged: (double value) {
    setState(() {
      sliderValue = value;
    });
  },
)''',
    demoBuilder: () => StatefulBuilder(
      builder: (context, setState) {
        double sliderValue = 50.0;
        return Slider(
          value: sliderValue,
          min: 0.0,
          max: 100.0,
          divisions: 10,
          label: sliderValue.round().toString(),
          onChanged: (double value) {
            setState(() {
              sliderValue = value;
            });
          },
        );
      },
    ),
    tags: ['input', 'slider', 'range'],
  ),

  // Scrolling Widgets
  WidgetInfo(
    id: 'list_view',
    name: 'ListView',
    description: 'Scroll qilinadigan ro\'yxat yaratish uchun.',
    category: WidgetCategory.scrolling,
    code: '''ListView(
  children: [
    ListTile(title: Text('Element 1')),
    ListTile(title: Text('Element 2')),
    ListTile(title: Text('Element 3')),
    ListTile(title: Text('Element 4')),
  ],
)''',
    demoBuilder: () => SizedBox(
      height: 200,
      child: ListView(
        children: const [
          ListTile(title: Text('Element 1')),
          ListTile(title: Text('Element 2')),
          ListTile(title: Text('Element 3')),
          ListTile(title: Text('Element 4')),
        ],
      ),
    ),
    tags: ['scrolling', 'list', 'vertical'],
  ),

  WidgetInfo(
    id: 'grid_view',
    name: 'GridView',
    description: 'Grid (katakcha) ko\'rinishida elementlarni joylashtiradi.',
    category: WidgetCategory.scrolling,
    code: '''GridView.count(
  crossAxisCount: 2,
  children: [
    Container(color: Colors.red),
    Container(color: Colors.green),
    Container(color: Colors.blue),
    Container(color: Colors.yellow),
  ],
)''',
    demoBuilder: () => SizedBox(
      height: 200,
      child: GridView.count(
        crossAxisCount: 2,
        children: [
          Container(color: Colors.red),
          Container(color: Colors.green),
          Container(color: Colors.blue),
          Container(color: Colors.yellow),
        ],
      ),
    ),
    tags: ['scrolling', 'grid', 'layout'],
  ),

  // Styling Widgets
  WidgetInfo(
    id: 'text',
    name: 'Text',
    description: 'Matn ko\'rsatish uchun asosiy widget.',
    category: WidgetCategory.styling,
    code: '''Text(
  'Bu matn widget',
  style: TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.blue,
  ),
)''',
    demoBuilder: () => const Text(
      'Bu matn widget',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.blue,
      ),
    ),
    tags: ['text', 'styling', 'typography'],
  ),

  WidgetInfo(
    id: 'icon',
    name: 'Icon',
    description: 'Material Design iconlarini ko\'rsatadi.',
    category: WidgetCategory.styling,
    code: '''Icon(
  Icons.favorite,
  size: 48,
  color: Colors.red,
)''',
    demoBuilder: () => const Icon(Icons.favorite, size: 48, color: Colors.red),
    tags: ['icon', 'material', 'graphics'],
  ),
];
