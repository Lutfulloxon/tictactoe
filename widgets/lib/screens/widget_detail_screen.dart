import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_syntax_view/flutter_syntax_view.dart';
import '../models/widget_info.dart';
import '../data/widgets_data.dart';

class WidgetDetailScreen extends StatefulWidget {
  final String widgetId;

  const WidgetDetailScreen({super.key, required this.widgetId});

  @override
  State<WidgetDetailScreen> createState() => _WidgetDetailScreenState();
}

class _WidgetDetailScreenState extends State<WidgetDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  WidgetInfo? _widget;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadWidget();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadWidget() {
    try {
      _widget = widgetsData.firstWhere((w) => w.id == widget.widgetId);
    } catch (e) {
      _widget = null;
    }
  }

  void _copyCode() {
    if (_widget != null) {
      Clipboard.setData(ClipboardData(text: _widget!.code));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kod nusxalandi!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_widget == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Widget topilmadi')),
        body: const Center(child: Text('Bunday widget mavjud emas')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_widget!.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: _copyCode,
            tooltip: 'Kodni nusxalash',
          ),
        ],
      ),
      body: Column(
        children: [
          // Widget Info Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outline,
                  width: 0.5,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _widget!.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _widget!.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: Text(_widget!.category.displayName),
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                    ),
                    ..._widget!.tags.map(
                      (tag) => Chip(
                        label: Text(tag),
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.secondaryContainer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tab Bar
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Demo', icon: Icon(Icons.visibility)),
              Tab(text: 'Kod', icon: Icon(Icons.code)),
            ],
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildDemoTab(), _buildCodeTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoTab() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            'Jonli ko\'rinish',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _widget!.demoBuilder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeTab() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kod namunasi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              ElevatedButton.icon(
                onPressed: _copyCode,
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Nusxalash'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: SyntaxView(
                  code: _widget!.code,
                  syntax: Syntax.DART,
                  syntaxTheme: Theme.of(context).brightness == Brightness.dark
                      ? SyntaxTheme.vscodeDark()
                      : SyntaxTheme.vscodeLight(),
                  fontSize: 14,
                  withZoom: true,
                  withLinesCount: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
