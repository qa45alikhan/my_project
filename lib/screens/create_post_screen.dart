//creat_post_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/post_model.dart';
import '../services/local_auth_service.dart';
import '../services/local_data_service.dart';
import '../widgets/bottom_navigation_bar.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  File? _selectedMedia;
  bool _isLoading = false;
  String _selectedSkill = 'Flutter';

  final List<String> _skillOptions = [
    'Flutter', 'Python', 'JavaScript', 'React', 'Node.js', 'Data Science',
    'Machine Learning', 'UI/UX Design', 'Mobile Development', 'Web Development'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Post"),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _createPost,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("Post", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Media Selection
            GestureDetector(
              onTap: _pickMedia,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _selectedMedia != null
                    ? _buildMediaPreview()
                    : _buildEmptyPlaceholder(),
              ),
            ),
            const SizedBox(height: 20),

            // Description
            const Text("Description", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Share your knowledge...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 20),

            // Skill Tag
            const Text("Skill Category", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedSkill,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              items: _skillOptions.map((skill) {
                return DropdownMenuItem(value: skill, child: Text(skill));
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedSkill = value!);
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const SkillNetBottomNavigationBar(currentIndex: 2),
    );
  }

  Widget _buildEmptyPlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate,
          size: 50,
          color: Colors.grey,
        ),
        SizedBox(height: 8),
        Text(
          "Tap to add photo",
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildMediaPreview() {
    if (_selectedMedia == null) return _buildEmptyPlaceholder();

    // Image Preview
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(_selectedMedia!, fit: BoxFit.cover),
    );
  }

  Future<void> _pickMedia() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Choose Media",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMediaOption(
                  icon: Icons.photo_library,
                  label: "Gallery",
                  onTap: () => _pickFromGallery(context),
                ),
                _buildMediaOption(
                  icon: Icons.camera_alt,
                  label: "Camera",
                  onTap: () => _pickFromCamera(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 30, color: Colors.blue),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Future<void> _pickFromGallery(BuildContext context) async {
    Navigator.pop(context);
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (image != null) {
      setState(() {
        _selectedMedia = File(image.path);
      });
    }
  }

  Future<void> _pickFromCamera(BuildContext context) async {
    Navigator.pop(context);
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (image != null) {
      setState(() {
        _selectedMedia = File(image.path);
      });
    }
  }

  Future<String?> _uploadMedia(String filePath) async {
    try {
      // Get the app's documents directory
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = DateTime.now().millisecondsSinceEpoch.toString() + '.jpg';
      final String localPath = '${directory.path}/$fileName';

      // Read the file as bytes and write to local directory
      final xFile = XFile(filePath);
      final bytes = await xFile.readAsBytes();
      final localFile = File(localPath);
      await localFile.writeAsBytes(bytes);

      // Return the local file path
      return localPath;
    } catch (e) {
      print('Error saving media locally: $e');
      return null;
    }
  }

  Future<void> _createPost() async {
    if (_descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please add a description")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = LocalAuthService();
      final isLoggedIn = await authService.getCurrentUser() != null;
      if (!isLoggedIn) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please log in to create a post")),
        );
        return;
      }

      final currentUser = await authService.getCurrentUser();
      if (currentUser == null) return;

      String? mediaUrl;
      if (_selectedMedia != null) {
        mediaUrl = await _uploadMedia(_selectedMedia!.path);
      }

      final post = PostModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: currentUser.id,
        username: currentUser.username,
        imageUrl: mediaUrl,
        description: _descriptionController.text,
        skillTag: _selectedSkill,
        likes: [],
        reactions: [],
        comments: [],
        timestamp: DateTime.now(),
      );

      await LocalDataService().addPost(post);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Post created successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to create post. Please try again.")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}