import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/testimonial.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class TestimonialFormPage extends StatefulWidget {
  const TestimonialFormPage({super.key});

  @override
  State<TestimonialFormPage> createState() => _TestimonialFormPageState();
}

class _TestimonialFormPageState extends State<TestimonialFormPage> {
  final _formKey = GlobalKey<FormState>();
  final RegExp format = RegExp(
    r'^https:\/\/drive\.google\.com\/thumbnail\?id=[a-zA-Z0-9_-]+(&sz=[a-zA-Z0-9]+)?$',
  );

  String _testimonialMessage = "";
  String _senderName = "Anonymous"; // default
  String _testimonialLink = "";
  String? _relatedExperience;

  List<String> _relatedExperiences = [];
  bool _isLoadingOptions = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadRelatedExperiences();
  }

  Future<void> _loadRelatedExperiences() async {
    try {
      final apiClient = context.read<ApiClient>();

      final (projects, experiences, educations) = await (
        apiClient.getProjects(),
        apiClient.getExperiences(),
        apiClient.getEducations(),
      ).wait;

      final options = <String>{
        ...projects.map((p) => p.title),
        ...experiences.map((e) => e.title),
        ...educations.map((ed) => ed.institution),
      }.toList();

      if (!mounted) return;
      setState(() {
        _relatedExperiences = options;
        if (options.isNotEmpty) {
          _relatedExperience = options.first;
        }
        _isLoadingOptions = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingOptions = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat daftar pengalaman terkait')),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final loggedIn = await ensureLoggedIn(context);
    if (!mounted || !loggedIn) return;

    final token = context.read<AuthState>().token;
    if (token == null || token.isEmpty) return;

    setState(() {
      _isSubmitting = true;
    });

    final newTestimonial = Testimonial(
      relatedExperience: _relatedExperience ?? '',
      message: _testimonialMessage.trim(),
      sender: _senderName.trim(),
      testimonialImageUrl: _testimonialLink.trim(),
    );

    try {
      final created = await context.read<ApiClient>().createTestimonial(
        newTestimonial,
        token: token,
      );
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Testimonial berhasil ditambahkan!'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pengalaman Terkait: ${created.relatedExperience}'),
                  Text('Pesan Testimonial: ${created.message}'),
                  Text('Pengirim: ${created.sender}'),
                  if (created.testimonialImageUrl.isNotEmpty)
                    Text('Tautan Gambar: ${created.testimonialImageUrl}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _formKey.currentState!.reset();
                  setState(() {
                    _relatedExperience = _relatedExperiences.isNotEmpty
                        ? _relatedExperiences.first
                        : null;
                    _senderName = "Anonymous";
                  });
                },
              ),
            ],
          );
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      if (e.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Harap login untuk menambah testimonial"),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menambah testimonial")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Testimonial',
          style: TextStyle(
            color: Color(0xFF574C45),
            fontWeight: FontWeight.w900,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFFC89595), width: 1),
        ),
        elevation: 2,
        shadowColor: const Color(0xFFC89595),
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Related Experience ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: _isLoadingOptions
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : DropdownButtonFormField<String>(
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: "Pengalaman Terkait",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                        ),
                        initialValue: _relatedExperience,
                        items: _relatedExperiences
                            .map(
                              (experience) => DropdownMenuItem<String>(
                                value: experience,
                                child: Text(
                                  experience,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _relatedExperience = newValue;
                          });
                        },
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Pilih salah satu pengalaman terkait!";
                          }
                          return null;
                        },
                      ),
              ),

              // === Testimonial Message ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "Pesan Testimonial",
                    labelText: "Pesan Testimonial",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _testimonialMessage = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Pesan testimonial tidak boleh kosong!";
                    }
                    return null;
                  },
                ),
              ),

              // === Sender Name ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "Nama Pengirim",
                    labelText: "Nama Pengirim",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  initialValue: _senderName,
                  onChanged: (String? value) {
                    setState(() {
                      _senderName = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Nama pengirim tidak boleh kosong!";
                    }
                    if (value.length > 30) {
                      return "Nama pengirim maksimal 30 karakter!";
                    }
                    return null;
                  },
                ),
              ),

              // === Testimonial Link ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "URL Gambar Testimonial (opsional)",
                    labelText: "Tautan Gambar",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  validator: (String? value) {
                    if (value != null &&
                        value.trim().isNotEmpty &&
                        !format.hasMatch(value.trim())) {
                      return "Format link harus berupa https://drive.google.com/thumbnail?id=FILE_ID";
                    }
                    return null;
                  },
                  onChanged: (String? value) {
                    setState(() {
                      _testimonialLink = value!;
                    });
                  },
                ),
              ),

              // === Tombol Simpan ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "Save",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
