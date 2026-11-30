import 'package:flutter/material.dart';

import '../models/testimonial.dart';

class TestimonialDetailScreen extends StatelessWidget {
  final Testimonial testimonial;

  const TestimonialDetailScreen({super.key, required this.testimonial});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Testimonial',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (testimonial.testimonialImageUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  testimonial.testimonialImageUrl,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const SizedBox(
                      height: 220,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 220,
                      width: double.infinity,
                      color: Colors.grey.shade200,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image,
                        size: 48,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],


            Text(
              'Message',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              testimonial.message,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Sent by ${testimonial.sender} on ${testimonial.sent}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Color(0xFF574C45),
                fontWeight: FontWeight.w600,
              ),
            ),

            if (testimonial.testimonialImageUrl.isNotEmpty) ...[
              const SizedBox(height: 4),
              SelectableText(
                testimonial.testimonialImageUrl,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
