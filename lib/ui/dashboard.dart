import 'package:flutter/material.dart';
import 'package:libary/ui/widgets/stat_card.dart';
import 'package:libary/services/api_service.dart';
import 'package:libary/models/buku.dart';
import 'package:libary/ui/buku_detail.dart';
import 'package:libary/ui/buku_form.dart';

class DashboardScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const DashboardScreen({super.key, required this.themeMode, required this.onToggleTheme});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  Future<List<Buku>>? _booksFuture;

  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _slide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _loadBooks();

    Future.delayed(const Duration(milliseconds: 150), () => _controller.forward());
  }

  void _loadBooks() {
    setState(() {
      _booksFuture = _apiService.getBooks();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _recentItem(String title, String subtitle, String time, {IconData? icon, VoidCallback? onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: Theme.of(context).colorScheme.primary.withAlpha((0.06 * 255).round()),
        child: Icon(icon ?? Icons.book, color: Theme.of(context).colorScheme.primary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: Text(time, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey, fontSize: 12)),
    );
  }

  Widget _buildRecentActivity(List<Buku> books) {
    final recentBooks = books.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Books', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            itemCount: recentBooks.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final book = recentBooks[index];
              return _recentItem(
                'Book: ${book.title}',
                'By ${book.author} • Rating: ${book.rating.toStringAsFixed(1)}',
                'ID: ${book.id}',
                icon: Icons.auto_stories,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BukuDetailScreen(buku: book),
                    ),
                  ).then((result) {
                    // If result is true, it means book was updated/deleted, so reload data
                    if (result == true) {
                      _loadBooks();
                    }
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgGradientLight = const LinearGradient(colors: [Color(0xFFFFF0F6), Color(0xFFFFD8EB)], begin: Alignment.topCenter, end: Alignment.bottomCenter);
    final cardGradientLight = const LinearGradient(colors: [Color(0xFFFFE6F2), Color(0xFFFFCFEA)]);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BukuFormScreen()),
          );
          if (result == true) {
            _loadBooks();
          }
        },
        backgroundColor: const Color(0xFFD81B60),
        foregroundColor: Colors.white,
        elevation: 8,
        child: const Icon(Icons.add),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: bgGradientLight),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: cardGradientLight,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.pink.shade100, blurRadius: 12, offset: const Offset(0, 6))],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.library_books, color: Color(0xFFD81B60)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Hello, Happy Reading!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Here is a summary of the library today', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(onPressed: _loadBooks, icon: const Icon(Icons.refresh_rounded, color: Color(0xFFD81B60)))
                ],
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: FutureBuilder<List<Buku>>(
                future: _booksFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Color(0xFFD81B60)),
                          SizedBox(height: 16),
                          Text('Loading library data...'),
                        ],
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 64, color: Colors.pink.shade300),
                          const SizedBox(height: 16),
                          Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loadBooks,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  final books = snapshot.data ?? [];

                  return Column(
                    children: [
                      const SizedBox(height: 18),

                      Expanded(
                        child: SlideTransition(
                          position: _slide,
                          child: FadeTransition(
                            opacity: _fade,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(color: Colors.pink.shade50, blurRadius: 12, offset: const Offset(0, 8))],
                              ),
                              child: books.isEmpty
                                  ? const Center(child: Text('No books found in the library.'))
                                  : _buildRecentActivity(books),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedCount extends StatelessWidget {
  final int value;
  final Duration duration;
  final TextStyle? style;

  const AnimatedCount({super.key, required this.value, required this.duration, this.style});

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, val, child) {
        return Text(val.toInt().toString(), style: textStyle);
      },
    );
  }
}