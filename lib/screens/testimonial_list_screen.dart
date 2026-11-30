import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/testimonial.dart';
import 'package:myportofolio_mobile/screens/testimonial_detail_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class TestimonialListScreen extends StatefulWidget {
  const TestimonialListScreen({super.key});

  @override
  State<TestimonialListScreen> createState() => _TestimonialListScreenState();
}

class _TestimonialListScreenState extends State<TestimonialListScreen> {
  late Future<List<Testimonial>> _testimonialsFuture;

  @override
  void initState() {
    super.initState();
    _testimonialsFuture = context.read<ApiClient>().getTestimonials();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getTestimonials();
    setState(() {
      _testimonialsFuture = future;
    });
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Testimonials',
          style: TextStyle(
            color: Color(0xFF574C45),
            fontWeight: FontWeight.w900,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        shape: Border(bottom: BorderSide(color: Color(0xFFC89595), width: 1)),
        elevation: 2,
        shadowColor: Color(0xFFC89595),
      ),
      drawer: const LeftDrawer(),
      body: FutureBuilder<List<Testimonial>>(
        future: _testimonialsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Failed to load Testimonials: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final testimonials = snapshot.data ?? const <Testimonial>[];
          if (testimonials.isEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: constraints.maxHeight,
                      child: const Center(
                        child: Text("No Testimonials found."),
                      ),
                    ),
                  );
                },
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              itemCount: testimonials.length,
              itemBuilder: (context, index) {
                final testimonial = testimonials[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  color: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    side: BorderSide(color: Color(0xFF574C45), width: 1.0),
                  ),
                  child: ListTile(
                    title: Text(testimonial.message),
                    subtitle: Text(
                      '${testimonial.sender}\n${testimonial.relatedExperience}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              TestimonialDetailScreen(testimonial: testimonial),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
